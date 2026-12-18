mod ink_cache;
use gpui::{prelude::*, *};
use paperly_core::View;
use paperly_core::*;
use std::{cell::RefCell, rc::Rc};

pub struct Editor(pub Rc<RefCell<Session>>);
pub struct NotebookRow {
    pub title: String,
    pub detail: String,
    pub current: bool,
}
pub struct Session {
    pub library: Option<Vec<NotebookRow>>,
    pub book: Book,
    pub active: Option<Stroke>,
    pub view: View,
    pub area: (f32, f32),
    pub erase: bool,
    pub color: usize,
    pub width: usize,
    // Immutable strokes share GPUI curve buffers until the transform changes.
    ink: ink_cache::InkCache,
    cache_view: View,
    paths: Vec<(u128, Option<Path>)>,
}
impl Session {
    pub fn new(page: Page) -> Self {
        Self {
            library: None,
            book: Book::new(page),
            active: None,
            view: View::default(),
            area: (0., 0.),
            erase: false,
            color: 0,
            width: 1,
            ink: Default::default(),
            cache_view: View::default(),
            paths: vec![],
        }
    }
    pub fn fit(&mut self) {
        self.view = View::fit(self.area.0, self.area.1)
    }
}

fn build_stroke(s: &Stroke, v: View) -> Option<Path> {
    let coord = |p: Sample| {
        let (x, y) = v.screen(p.x, p.y);
        point(px(x), px(y))
    };
    let width = (s.width * v.scale).max(0.8);
    let mut path = PathBuilder::stroke(px(width)).with_style(PathStyle::Stroke(StrokeOptions {
        line_width: width,
        line_join: LineJoin::Round,
        line_cap: LineCap::Round,
        ..Default::default()
    }));
    let mut prev = coord(s.samples[0]);
    path.move_to(prev);
    if s.samples.len() == 1 {
        path.line_to(point(prev.x + px(0.02), prev.y));
    } else {
        for p in &s.samples[1..] {
            let next = coord(*p);
            path.curve_to(
                point((prev.x + next.x) * 0.5, (prev.y + next.y) * 0.5),
                prev,
            );
            prev = next;
        }
        path.line_to(prev);
    }
    path.build().ok()
}

impl Render for Editor {
    fn render(&mut self, _: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
        let state = self.0.borrow();
        if let Some(rows) = &state.library {
            let mut list = div()
                .size_full()
                .bg(rgb(0xf0f1ef))
                .flex()
                .flex_col()
                .items_center()
                .pt(px(72.))
                .font_family("IBM Plex Sans")
                .text_color(rgb(0x202721));
            if rows.is_empty() {
                list = list.child("No matching notebooks");
            }
            for row in rows {
                let accent = if row.current { 0x356a59 } else { 0x73877d };
                let cover = div()
                    .flex_none()
                    .w(px(38.))
                    .h(px(48.))
                    .rounded(px(4.))
                    .bg(rgb(accent))
                    .pl(px(6.))
                    .child(div().w(px(1.)).h_full().bg(rgb(0xb7cabe)));
                let text = div()
                    .min_w_0()
                    .flex_1()
                    .flex()
                    .flex_col()
                    .gap(px(3.))
                    .child(div().truncate().text_size(px(17.)).child(row.title.clone()))
                    .child(
                        div()
                            .truncate()
                            .text_size(px(13.))
                            .text_color(rgb(0x536058))
                            .child(row.detail.clone()),
                    );
                list = list.child(
                    div()
                        .w_full()
                        .max_w(px(640.))
                        .h(px(84.))
                        .flex_none()
                        .px(px(12.))
                        .pb(px(8.))
                        .child(
                            div()
                                .size_full()
                                .flex()
                                .items_center()
                                .gap(px(14.))
                                .px(px(16.))
                                .rounded(px(10.))
                                .bg(rgb(if row.current { 0xe4eee8 } else { 0xfcfcfa }))
                                .child(cover)
                                .child(text),
                        ),
                );
            }
            return list;
        }
        let mut shelf = div()
            .flex()
            .w_full()
            .h(px(52.))
            .flex_none()
            .items_center()
            .justify_center()
            .font_family("IBM Plex Sans")
            .text_size(px(14.))
            .bg(rgb(0xfcfcfa));
        let history = state.book.history();
        for (i, label) in ["Undo", "Redo", "Pen", "Erase", "", "", "Fit"]
            .iter()
            .enumerate()
        {
            let selected = (i == 2 && !state.erase) || (i == 3 && state.erase);
            let mut item = div()
                .flex()
                .justify_center()
                .items_center()
                .size(px(44.))
                .rounded(px(9.))
                .text_color(rgb(if i < 2 && !history[i] {
                    0x858e88
                } else if selected {
                    0x245442
                } else {
                    0x202721
                }));
            if selected {
                item = item
                    .bg(rgb(0xe4eee8))
                    .border_b_2()
                    .border_color(rgb(0x356a59));
            }
            shelf = shelf.child(match i {
                4 => item.child(
                    div()
                        .size(px(20.))
                        .rounded_full()
                        .bg(rgb(COLORS[state.color])),
                ),
                5 => item.child(
                    div()
                        .w(px(24.))
                        .h(px(WIDTHS[state.width]))
                        .rounded_full()
                        .bg(rgb(0x202721)),
                ),
                _ => item.child(*label),
            });
        }
        let session = self.0.clone();
        div()
            .size_full()
            .flex()
            .flex_col()
            .bg(rgb(0xf0f1ef))
            .child(shelf)
            .child(
                canvas(
                    |_, _, _| (),
                    move |bounds, _, window, _| {
                        let mut s = session.borrow_mut();
                        let area = (f32::from(bounds.size.width), f32::from(bounds.size.height));
                        if area != s.area {
                            s.area = area;
                            s.fit();
                            s.active = None;
                        }
                        let mut v = s.view;
                        v.top += f32::from(bounds.origin.y);
                        v.left += f32::from(bounds.origin.x);
                        let rect =
                            |x, y, w, h| Bounds::new(point(px(x), px(y)), size(px(w), px(h)));
                        window.with_content_mask(Some(ContentMask { bounds }), |window| {
                            let width = W * v.scale;
                            let height = H * v.scale;
                            window.paint_quad(fill(
                                rect(v.left - 1., v.top - 1., width + 2., height + 3.),
                                rgb(0xdbded9),
                            ));
                            window.paint_quad(fill(
                                rect(v.left, v.top, width, height),
                                rgb(0xfffefa),
                            ));
                            if s.book.page.ruled {
                                for n in 2..30 {
                                    let (x, y) = v.screen(24., 28. * n as f32);
                                    window.paint_quad(fill(
                                        rect(x, y, width - 48. * v.scale, 1.),
                                        rgb(0xd9e2e0),
                                    ));
                                }
                            }
                            if s.cache_view != v {
                                s.paths.clear();
                                s.cache_view = v;
                            }
                            let Session {
                                book,
                                ink,
                                paths,
                                active,
                                ..
                            } = &mut *s;
                            if !ink.paint(&book.page, v, window) {
                                paths.truncate(book.page.strokes.len());
                                for (index, line) in book.page.strokes.iter().enumerate() {
                                    let id = line.id.as_u128();
                                    if paths.get(index).is_none_or(|cached| cached.0 != id) {
                                        paths.truncate(index);
                                        paths.push((id, build_stroke(line, v)));
                                    }
                                    if let Some(path) = &paths[index].1 {
                                        window.paint_path(path.clone(), rgb(line.color));
                                    }
                                }
                            }
                            if let Some(line) = active
                                && let Some(path) = build_stroke(line, v)
                            {
                                window.paint_path(path, rgb(line.color));
                            }
                        });
                    },
                )
                .w_full()
                .flex_1(),
            )
    }
}
