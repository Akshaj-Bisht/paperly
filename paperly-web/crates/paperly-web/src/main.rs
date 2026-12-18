use gpui::{App, WindowOptions, prelude::*};
use paperly_core::View;
use paperly_core::*;
use paperly_ui::{Editor, NotebookRow, Session};
use std::{borrow::Cow, cell::RefCell, collections::BTreeMap, rc::Rc};
use uuid::Uuid;
use wasm_bindgen::prelude::*;
use web_sys::PointerEvent;

#[wasm_bindgen]
extern "C" {
    fn mount(pointer: &JsValue, action: &JsValue, draw: &JsValue);
    fn dirty();
    fn refresh(undo: bool, redo: bool, eraser: bool, color: usize, width: f32);
    fn warning(message: &str);
}

#[derive(Default)]
struct Input {
    owner: Option<i32>,
    touches: BTreeMap<i32, (f32, f32)>,
    finger: bool,
    erasing: bool,
}
impl Input {
    fn gesture(&self) -> (f32, f32, f32) {
        let mut points = self.touches.values();
        let &(x, y) = points.next().unwrap();
        if let Some(&(u, v)) = points.next() {
            ((x + u) / 2., (y + v) / 2., (x - u).hypot(y - v).max(1.))
        } else {
            (x, y, 1.)
        }
    }
    fn event(&mut self, s: &mut Session, e: PointerEvent, left: f32, top: f32) -> bool {
        let id = e.pointer_id();
        let kind = e.type_();
        let down = kind == "pointerdown";
        let end = kind == "pointerup";
        let cancel = matches!(kind.as_str(), "pointercancel" | "lostpointercapture");
        let touch = e.pointer_type() == "touch";
        let (x, y) = (e.client_x() as f32 - left, e.client_y() as f32 - top);
        if touch && (!self.finger || self.touches.contains_key(&id)) {
            if end || cancel {
                self.touches.remove(&id);
            } else if down {
                self.touches.insert(id, (x, y));
            } else if self.touches.contains_key(&id) && self.owner.is_none() {
                let (a, b, d) = self.gesture();
                let anchor = s.view.page(a, b);
                self.touches.insert(id, (x, y));
                let (u, v, length) = self.gesture();
                let fit = View::fit(s.area.0, s.area.1).scale;
                let scale = (s.view.scale * length / d).clamp(fit, fit * 6.);
                s.view = View {
                    left: (u - anchor.0 * scale)
                        .clamp((-W * scale + 32.).min(0.), (s.area.0 - 32.).max(0.)),
                    top: (v - anchor.1 * scale)
                        .clamp((-H * scale + 32.).min(0.), (s.area.1 - 32.).max(0.)),
                    scale,
                };
                return true;
            }
            return false;
        }
        if cancel {
            if self.owner != Some(id) {
                return false;
            }
            self.owner = None;
            s.active = None;
            return true;
        }
        if s.view.scale <= 0. {
            return false;
        }
        let (x, y) = s.view.page(x, y);
        if down {
            if self.owner.is_some()
                || e.button() != 0
                || !(0.0..=W).contains(&x)
                || !(0.0..=H).contains(&y)
            {
                return false;
            }
            self.owner = Some(id);
            self.erasing = s.erase;
            if !s.erase {
                s.active = Some(Stroke {
                    id: Uuid::new_v4(),
                    color: COLORS[s.color],
                    width: WIDTHS[s.width],
                    samples: vec![],
                })
            }
        }
        if self.owner != Some(id) {
            return false;
        }
        let p = Sample {
            x: x.clamp(0., W),
            y: y.clamp(0., H),
            t: e.time_stamp(),
            pressure: (e.pointer_type() == "pen" && e.pressure() > 0.).then_some(e.pressure()),
        };
        if self.erasing {
            if !end {
                s.book.erase(p, 10. / s.view.scale);
            }
        } else if let Some(line) = s.active.as_mut()
            && line.samples.len() <= LIMIT
        {
            line.push(p);
        }
        if end {
            self.owner = None;
            if let Some(line) = s.active.take()
                && !s.book.add(line)
            {
                warning("Page limit reached. Last stroke rejected. Back up your work.")
            }
        }
        true
    }
}

fn sync(s: &Session, previous: u32) {
    let [undo, redo] = s.book.history();
    refresh(undo, redo, s.erase, s.color, WIDTHS[s.width]);
    if s.book.page.revision != previous {
        dirty();
    }
}
fn blank() -> Page {
    Page::blank(Uuid::new_v4(), Uuid::new_v4())
}

fn main() {
    gpui_platform::web_init();
    gpui_platform::single_threaded_web().run(|cx: &mut App| {
        cx.text_system()
            .add_fonts(vec![Cow::Borrowed(include_bytes!(
                "../../../assets/IBMPlexSans-Regular.ttf"
            ))])
            .expect("Paperly font");
        cx.open_window(WindowOptions::default(), |_, cx| {
            cx.new(|cx| {
                let session = Rc::new(RefCell::new(Session::new(blank())));
                let input = Rc::new(RefCell::new(Input::default()));
                let state = session.clone();
                let events = input.clone();
                let pointer =
                    Closure::<dyn FnMut(PointerEvent, f32, f32) -> bool>::new(move |e, x, y| {
                        let mut s = state.borrow_mut();
                        let previous = s.book.page.revision;
                        let repaint = events.borrow_mut().event(&mut s, e, x, y);
                        if previous != s.book.page.revision {
                            sync(&s, previous);
                        }
                        repaint
                    });
                let state = session.clone();
                let action = Closure::<dyn FnMut(String, String) -> String>::new(
                    move |name: String, data: String| {
                        let mut s = state.borrow_mut();
                        let previous = s.book.page.revision;
                        if name == "snapshot" {
                            return s.book.page.encode();
                        }
                        if name == "summary" {
                            let Some(page) = Page::decode(&data) else {
                                return String::new();
                            };
                            let count = page.strokes.len();
                            let paper = if page.ruled { "Ruled" } else { "Blank" };
                            let unit = if count == 1 { "stroke" } else { "strokes" };
                            return serde_json::json!([
                                page.title,
                                format!("{paper} · {count} {unit}")
                            ])
                            .to_string();
                        }
                        if name == "new" || name == "new-blank" {
                            let mut page = blank();
                            if !page.rename(&data) {
                                return String::new();
                            }
                            page.revision = 0;
                            page.ruled = name == "new";
                            return page.encode();
                        }
                        if name == "copy" {
                            let Some(mut copy) = Page::decode(&data) else {
                                return String::new();
                            };
                            copy.id = Uuid::new_v4();
                            copy.notebook = Uuid::new_v4();
                            copy.revision = 0;
                            for stroke in &mut copy.strokes {
                                stroke.id = Uuid::new_v4();
                            }
                            return copy.encode();
                        }
                        if name == "load" {
                            if !data.is_empty() {
                                let Some(page) = Page::decode(&data) else {
                                    return String::new();
                                };
                                s.book = Book::new(page);
                            }
                            sync(&s, s.book.page.revision);
                            return s.book.page.encode();
                        }
                        if input.borrow().owner.is_some() {
                            return String::new();
                        }
                        match name.as_str() {
                            "library" => {
                                let Ok(rows) =
                                    serde_json::from_str::<Vec<(String, String, bool)>>(&data)
                                else {
                                    return String::new();
                                };
                                s.library = Some(
                                    rows.into_iter()
                                        .map(|(title, detail, current)| NotebookRow {
                                            title,
                                            detail,
                                            current,
                                        })
                                        .collect(),
                                );
                            }
                            "editor" => s.library = None,
                            "rename" => {
                                if !s.book.page.rename(&data) {
                                    return String::new();
                                }
                            }
                            "undo" => s.book.undo(),
                            "redo" => s.book.redo(),
                            "pen" => s.erase = false,
                            "erase" => s.erase = true,
                            "color" => {
                                s.color = (s.color + 1) % COLORS.len();
                                s.erase = false
                            }
                            "width" => {
                                s.width = (s.width + 1) % WIDTHS.len();
                                s.erase = false
                            }
                            "fit" => s.fit(),
                            "rule" => s.book.rule(),
                            "finger" => input.borrow_mut().finger = data == "true",
                            _ => return String::new(),
                        }
                        sync(&s, previous);
                        "ok".into()
                    },
                );
                let app = cx.to_async();
                let id = cx.entity_id();
                let draw = Closure::<dyn FnMut()>::new(move || app.update(|cx| cx.notify(id)));
                mount(pointer.as_ref(), action.as_ref(), draw.as_ref());
                pointer.forget();
                action.forget();
                draw.forget();
                Editor(session)
            })
        })
        .detach_and_log_err(cx);
        cx.activate(true);
    });
}
