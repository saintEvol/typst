use typst_library::introspection::SplitLocator;
use typst_library::layout::{Frame, Point, Size};
use typst_utils::Numeric;

use super::*;

/// Turns the selected lines into frames.
#[typst_macros::time]
pub fn finalize(
    engine: &mut Engine,
    p: &Preparation,
    lines: &[Line],
    region: Size,
    expand: bool,
    locator: &mut SplitLocator<'_>,
) -> SourceResult<Fragment> {
    // Determine the resulting width: Full width of the region if we should
    // expand or there's fractional spacing, fit-to-width otherwise.
    let cutout = p.config.cutout;
    let width = if !region.x.is_finite()
        || (!expand && cutout.rows == 0 && lines.iter().all(|line| line.fr().is_zero()))
    {
        region.x.min(
            p.config.hanging_indent
                + lines.iter().map(|line| line.width).max().unwrap_or_default(),
        )
    } else {
        region.x
    };

    // Keep track of active links across lines, as some links might span
    // multiple lines.
    //
    // The list of active links starts with those that began before the
    // paragraph started.
    let mut active_links = p.initial_events.iter().map(|x| &**x).collect::<Vec<_>>();

    // Stack the lines into one frame per region.
    lines
        .iter()
        .enumerate()
        .map(|(row, line)| {
            let room = cutout.at(row);
            let frame = commit(
                engine,
                p,
                line,
                width - room,
                region.y,
                locator,
                &mut active_links,
            )?;
            if room.is_zero() {
                return Ok(frame);
            }
            // Keep the full width, so that whatever goes into the cutout can be
            // put next to the line.
            let mut output = Frame::soft(Size::new(width, frame.height()));
            output.set_baseline(frame.baseline());
            let x = if cutout.left { room } else { Abs::zero() };
            output.push_frame(Point::with_x(x), frame);
            Ok(output)
        })
        .collect::<SourceResult<_>>()
        .map(Fragment::frames)
}
