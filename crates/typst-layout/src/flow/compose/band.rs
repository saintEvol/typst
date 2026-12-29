//! Elements that span the columns at their position in the flow.
//!
//! A page normally consists of a single group of columns with insertions at the
//! top and bottom. When a [spanning element](PlacedChild::spanning) is reached,
//! the content before it is laid out as a _band_ of balanced columns. The
//! element goes below the band and further columns start below the element. A
//! page can host any number of bands.
//!
//! An element that doesn't fit into the page is queued like any other float and
//! ends up at the top of the next page, while the flow continues to fill the
//! current one.

use typst_library::diag::SourceResult;
use typst_library::foundations::Packed;
use typst_library::introspection::{Location, Locator, Tag};
use typst_library::layout::{
    Abs, Axes, FixedAlignment, Frame, PlacementScope, Point, Region, Regions, Rel, Size,
};
use typst_library::model::FootnoteElem;
use typst_utils::Numeric;

use super::{
    Composer, FloatStop, ParentScope, RelayoutStop, find_in_frame, layout_footnote,
    layout_footnote_separator,
};
use crate::flow::{Child, FlowMode, PlacedChild};

/// The bands and spanning elements that were already laid out in a page.
#[derive(Default)]
pub(super) struct Bands<'a, 'b> {
    /// The finished parts with their vertical positions. For a spanning
    /// element, this also holds the child it stems from.
    parts: Vec<(Abs, Option<&'b PlacedChild<'a>>, Frame)>,
    /// The height that is occupied by the finished parts.
    pub height: Abs,
    /// The spanning element that prompted the current page relayout.
    pub reached: Option<&'b PlacedChild<'a>>,
    /// Spanning elements that do not fit into this page.
    deferred: Vec<Location>,
    /// Whether a spanning element was moved to the bottom of the page. Further
    /// ones can then only go to the next page.
    closed: bool,
    /// Whether the columns above a spanning element are being laid out.
    active: bool,
}

impl<'a, 'b> Bands<'a, 'b> {
    /// Whether the columns that are being laid out are the first ones in the
    /// page.
    pub fn is_empty(&self) -> bool {
        self.parts.is_empty()
    }

    /// Whether the columns above a spanning element are being laid out.
    pub fn active(&self) -> bool {
        self.active
    }

    /// Whether the element at the location was left to the next page.
    pub fn deferred(&self, loc: Location) -> bool {
        self.deferred.contains(&loc)
    }

    /// The locator for the next group of columns.
    pub fn locator<'l>(&self, locator: &Locator<'l>) -> Locator<'l> {
        let relayout = locator.relayout();
        if self.is_empty() && !self.active {
            relayout
        } else {
            relayout.split().next(&(self.parts.len(), self.active))
        }
    }

    /// Add a finished part.
    fn push(
        &mut self,
        placed: Option<&'b PlacedChild<'a>>,
        frame: Frame,
        clearance: Abs,
    ) {
        let height = frame.height() + clearance;
        self.parts.push((self.height, placed, frame));
        self.height += height;
    }

    /// Combine the finished parts with the columns that end the page.
    pub fn finalize(self, rest: Frame) -> Frame {
        if self.is_empty() {
            return rest;
        }

        let size = rest.size() + Size::with_y(self.height);
        let mut output = Frame::soft(size);
        if let Some((_, _, first)) = self.parts.first()
            && first.has_baseline()
        {
            output.set_baseline(first.baseline());
        }

        for (y, placed, frame) in self.parts {
            let mut pos = Point::with_y(y);
            if let Some(placed) = placed {
                pos.x = placed.align_x.position(size.x - frame.width());
                pos += placed.delta.zip_map(size, Rel::relative_to).to_point();
            }
            output.push_frame(pos, frame);
        }

        output.push_frame(Point::with_y(self.height), rest);
        output
    }
}

impl<'a, 'b> Composer<'a, 'b, '_, '_> {
    /// Handles a spanning element that was reached during distribution.
    ///
    /// Requests a page relayout, upon which [`Self::band`] is called.
    pub fn span(
        &mut self,
        placed: &'b PlacedChild<'a>,
        regions: &Regions,
    ) -> Result<(), FloatStop> {
        let loc = placed.location();
        if self.skipped(loc) {
            return self.page_float_footnotes(loc, regions);
        }

        // If there is already a queued float, leave this one to the next page.
        // We don't want to disrupt the order.
        let queued = !self.work.floats.is_empty();
        if queued && self.page_breakable && !self.bands.deferred(loc) {
            self.bands.deferred.push(loc);
        }

        if queued || self.bands.deferred(loc) {
            self.work.floats.push(placed);
            return Ok(());
        }

        self.bands.reached = Some(placed);
        Err(FloatStop::Relayout(PlacementScope::Parent))
    }

    /// Whether there is nothing left to do for the columns that are being laid
    /// out. Insertions that are queued by a band, like footnotes and floats for
    /// the bottom of a column, are handled further below in the page.
    pub fn done(&self) -> bool {
        if self.bands.active { self.work.flow_done() } else { self.work.done() }
    }

    /// Finds a place for a spanning element. Expects that `self.work` is at the
    /// start of the content that isn't part of a finished band and leaves it
    /// where the page should continue.
    ///
    /// The `regions` are those available to the content and the element.
    pub(super) fn band(
        &mut self,
        placed: &'b PlacedChild<'a>,
        locator: &Locator,
        regions: Regions,
    ) -> SourceResult<()> {
        let frame = placed.layout(self.engine, self.page_base)?;
        if self.bands.closed {
            self.defer(placed, frame, regions, FixedAlignment::End);
            return Ok(());
        }

        let start = self.work.clone();
        let children = start.children;
        let at = children
            .iter()
            .position(|child| match child {
                Child::Placed(other) => other.location() == placed.location(),
                _ => false,
            })
            .expect("spanning element to be part of the remaining work");

        // Lay out the content before the element.
        let split = before_sticky(children, at);
        let room = regions.size.y - frame.height() - placed.clearance;
        let columns = if split == 0 && start.spill.is_none() {
            Some(Frame::soft(Size::zero()))
        } else if room > Abs::zero() {
            self.work.children = &children[..split];
            let size = Size::new(regions.size.x, room);
            self.band_columns(locator, Regions { size, ..regions })?
        } else {
            None
        };

        // Determine how much space would remain below the element. The clearance
        // only separates it from content that actually exists.
        let above = columns.as_ref().map_or(Abs::zero(), Frame::height);
        let gap = if above.is_zero() { Abs::zero() } else { placed.clearance };
        let bottom = above + gap + frame.height();
        let below = (regions.size.y - bottom - placed.clearance).max(Abs::zero());

        // If the content, the element, and what belongs at the bottom of the
        // columns don't fit together, leave the element to the next page.
        let queued = self.queued_height(&frame, regions)?;
        let Some(columns) =
            columns.filter(|_| regions.size.y.fits(bottom) && below.fits(queued))
        else {
            *self.work = start;
            self.defer(placed, frame, regions, FixedAlignment::Start);
            return Ok(());
        };

        // Avoid that just a single line is stranded above or below the element.
        let min = placed.min_band_height();
        let continues = children[split..].iter().any(|child| {
            matches!(child, Child::Line(_) | Child::Single(_) | Child::Multi(_))
        });

        if continues && below < min && queued.is_zero() {
            // Move the element to the bottom, so that the content can fill the
            // page above it.
            *self.work = start;
            self.push_page_float(placed, frame, FixedAlignment::End);
            self.bands.closed = true;
            return Ok(());
        }

        if continues && above < min {
            // Let the content start below the element.
            *self.work = start;
        } else {
            // Even if they have no height, the columns can contain tags.
            self.work.children = &children[split..];
            self.bands.push(None, columns, gap);
        }

        // The footnotes end up below the columns that follow the element.
        let notes = self.footnotes_in(&frame);
        self.work.footnotes.extend(notes);
        self.work.extend_skips(&[placed.location()]);
        self.page_insertions.width.set_max(frame.width());
        let clearance = placed.clearance.min(regions.size.y - bottom);
        self.bands.push(Some(placed), frame, clearance);

        Ok(())
    }

    /// Lay out the current work as a group of balanced columns. Returns `None`
    /// if it doesn't fit into the `regions`.
    fn band_columns(
        &mut self,
        locator: &Locator,
        regions: Regions,
    ) -> SourceResult<Option<Frame>> {
        let pod = Regions {
            expand: Axes::new(regions.expand.x, false),
            backlog: &[],
            // By making the following region look different, we ensure that
            // content that doesn't fit is kept instead of overflowing.
            last: Some(regions.full + Abs::pt(1.0)),
            ..regions
        };

        // The rest of a footnote from the previous page belongs to the bottom
        // of the page.
        let spill = self.work.footnote_spill.take();
        let start = self.work.clone();

        self.bands.active = true;
        self.column_balancing_height = None;
        let result = loop {
            let locator = self.bands.locator(locator);
            match self.page_contents(locator, pod) {
                Ok(frame) => break Ok(frame),
                Err(RelayoutStop::Relayout(ParentScope)) => *self.work = start.clone(),
                Err(RelayoutStop::Error(err)) => break Err(err),
            }
        };
        self.bands.active = false;
        self.column_balancing_height = None;
        self.work.footnote_spill = spill;

        let frame = result?;
        Ok(self.work.flow_done().then_some(frame))
    }

    /// Leave a spanning element to the next page. If there is none, put it at
    /// the top or bottom of this one.
    fn defer(
        &mut self,
        placed: &'b PlacedChild<'a>,
        frame: Frame,
        regions: Regions,
        align_y: FixedAlignment,
    ) {
        if regions.may_break() {
            self.bands.deferred.push(placed.location());
        } else {
            self.push_page_float(placed, frame, align_y);
        }
    }

    /// Put a spanning element at the top or bottom of the page.
    fn push_page_float(
        &mut self,
        placed: &'b PlacedChild<'a>,
        frame: Frame,
        align_y: FixedAlignment,
    ) {
        self.page_insertions.push_float(placed, frame, align_y);
        self.page_insertions.skips.push(placed.location());
    }

    /// The footnotes in a spanning element.
    fn footnotes_in(&self, frame: &Frame) -> Vec<Packed<FootnoteElem>> {
        // Footnotes are only supported at the root level.
        if self.config.mode != FlowMode::Root {
            return vec![];
        }
        find_in_frame(frame).into_iter().map(|(_, note)| note).collect()
    }

    /// The height needed to display all queued floats and footnotes and the
    /// footnotes in the `frame` in a single column.
    fn queued_height(&mut self, frame: &Frame, regions: Regions) -> SourceResult<Abs> {
        let spill = self.work.footnote_spill.as_ref();
        let mut height = spill
            .and_then(|spill| spill.as_slice().first())
            .map_or(Abs::zero(), Frame::height);

        let mut notes: Vec<_> = self.work.footnotes.iter().cloned().collect();
        notes.extend(self.footnotes_in(frame));

        let mut floats = Abs::zero();
        let base = Size::new(self.config.columns.width, regions.base().y);
        for placed in &self.work.floats {
            if placed.scope == PlacementScope::Column {
                let frame = placed.layout(self.engine, base)?;
                floats += frame.height() + placed.clearance;
                notes.extend(self.footnotes_in(&frame));
            }
        }

        let size = Size::new(self.config.columns.width, Abs::inf());
        for note in notes {
            if note.is_ref() || self.skipped(note.location().unwrap()) {
                continue;
            }
            let pod = Region::new(size, Axes::new(true, false)).into();
            let fragment = layout_footnote(self.engine, self.config, &note, pod)?;
            height += self.config.footnote.gap
                + fragment.iter().map(|frame| frame.height()).sum::<Abs>();
        }

        if !height.is_zero() {
            let separator = layout_footnote_separator(self.engine, self.config, size)?;
            height += self.config.footnote.clearance + separator.height();
        }

        Ok(floats + height)
    }
}

/// The index before which to split the children to have the element at the given
/// index span the columns. Normally, that's just the index of the element, but
/// sticky blocks (like headings) directly before it need to stay with the
/// content that follows.
fn before_sticky(children: &[Child], at: usize) -> usize {
    let mut split = at;
    for (i, child) in children[..at].iter().enumerate().rev() {
        match child {
            Child::Tag(_) | Child::Rel(..) => {}
            Child::Single(single) if single.sticky => split = i,
            Child::Multi(multi) if multi.sticky => split = i,
            _ => break,
        }
    }

    // Spacing and start tags before a sticky block belong to it.
    if split < at {
        while split > 0
            && matches!(children[split - 1], Child::Rel(..) | Child::Tag(Tag::Start(..)))
        {
            split -= 1;
        }
    }

    split
}
