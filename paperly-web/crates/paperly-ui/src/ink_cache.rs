//! Disposable committed-ink textures. Keep a fixed budget independent of zoom.
//! Active ink and small pages stay on GPUI paths. The page is always vector data.
use gpui::{Bounds, ImageFrame, RenderImage, Window, point, px, size};
use paperly_core::{H, Page, Stroke, View, W};
use std::{sync::Arc, time::Duration};
use tiny_skia as sk;

const ROWS: usize = 16;
const HEIGHT: f32 = H / ROWS as f32;
const SCALE: f32 = 3.;

#[derive(Default)]
struct Band {
    ids: Vec<u128>,
    image: Option<Arc<RenderImage>>,
}
#[derive(Default)]
pub struct InkCache {
    revision: Option<u32>,
    bands: [Band; ROWS],
}

fn raster(lines: &[&Stroke], top: f32) -> Option<Arc<RenderImage>> {
    let w = (W * SCALE) as u32;
    let h = (HEIGHT * SCALE) as u32;
    let mut pixels = sk::Pixmap::new(w, h)?;
    for line in lines {
        let mut builder = sk::PathBuilder::new();
        let mut prev = line.samples[0];
        builder.move_to(prev.x, prev.y - top);
        for &p in &line.samples[1..] {
            builder.quad_to(
                prev.x,
                prev.y - top,
                (prev.x + p.x) * 0.5,
                (prev.y + p.y) * 0.5 - top,
            );
            prev = p;
        }
        builder.line_to(
            prev.x + if line.samples.len() == 1 { 0.02 } else { 0. },
            prev.y - top,
        );
        let mut paint = sk::Paint::default();
        paint.set_color_rgba8(
            (line.color >> 16) as u8,
            (line.color >> 8) as u8,
            line.color as u8,
            255,
        );
        let stroke = sk::Stroke {
            width: line.width,
            line_cap: sk::LineCap::Round,
            line_join: sk::LineJoin::Round,
            ..Default::default()
        };
        pixels.stroke_path(
            &builder.finish()?,
            &paint,
            &stroke,
            sk::Transform::from_scale(SCALE, SCALE),
            None,
        );
    }
    let mut bytes = pixels.take_demultiplied();
    for rgba in bytes.as_chunks_mut::<4>().0 {
        rgba.swap(0, 2);
    }
    let frame = ImageFrame::from_bgra(w, h, bytes, Duration::ZERO).ok()?;
    Some(Arc::new(RenderImage::from_frames([frame])))
}

impl InkCache {
    pub fn paint(&mut self, page: &Page, v: View, window: &mut Window) -> bool {
        if page.strokes.len() < 64 {
            return false;
        }
        if self.revision != Some(page.revision) {
            let mut groups: [Vec<&Stroke>; ROWS] = Default::default();
            for line in &page.strokes {
                let (low, high) = line
                    .samples
                    .iter()
                    .fold((H, 0f32), |(a, b), p| (a.min(p.y), b.max(p.y)));
                let first = ((low - line.width) / HEIGHT) as usize;
                let last = (((high + line.width) / HEIGHT) as usize).min(ROWS - 1);
                for group in &mut groups[first..=last] {
                    group.push(line);
                }
            }
            // Stroke IDs are immutable through erase, undo and redo.
            for (i, (band, lines)) in self.bands.iter_mut().zip(groups).enumerate() {
                if band
                    .ids
                    .iter()
                    .copied()
                    .eq(lines.iter().map(|s| s.id.as_u128()))
                {
                    continue;
                }
                let next = if lines.is_empty() {
                    None
                } else {
                    let Some(image) = raster(&lines, i as f32 * HEIGHT) else {
                        return false;
                    };
                    Some(image)
                };
                if let Some(old) = band.image.take() {
                    let _ = window.drop_image(old);
                }
                band.image = next;
                band.ids = lines.iter().map(|s| s.id.as_u128()).collect();
            }
            self.revision = Some(page.revision);
        }
        for (i, band) in self.bands.iter().enumerate() {
            let Some(image) = &band.image else { continue };
            let top = v.top + i as f32 * HEIGHT * v.scale;
            let bounds = Bounds::new(
                point(px(v.left), px(top)),
                size(px(W * v.scale), px(HEIGHT * v.scale)),
            );
            if window
                .paint_image(bounds, bounds, Default::default(), image.clone(), 0, false)
                .is_err()
            {
                return false;
            }
        }
        true
    }
}
