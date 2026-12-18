use serde::{Deserialize, Serialize};
use std::collections::HashSet;
use uuid::Uuid;

pub const COLORS: [u32; 4] = [0x202721, 0x315887, 0xb24a42, 0x356a59];
pub const WIDTHS: [f32; 3] = [1.5, 2.5, 4.5];
pub const W: f32 = 600.;
pub const H: f32 = 848.;
pub const LIMIT: usize = 100_000;
const MAX_STROKES: usize = 4096;

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq)]
#[serde(deny_unknown_fields)]
pub struct Sample {
    pub x: f32,
    pub y: f32,
    pub t: f64,
    pub pressure: Option<f32>,
}

impl Sample {
    pub fn distance(self, b: Self) -> f32 {
        (self.x - b.x).hypot(self.y - b.y)
    }
    fn segment_distance(self, a: Self, b: Self) -> f32 {
        let (dx, dy) = (b.x - a.x, b.y - a.y);
        let u = (((self.x - a.x) * dx + (self.y - a.y) * dy)
            / (dx * dx + dy * dy).max(f32::EPSILON))
        .clamp(0., 1.);
        (self.x - a.x - u * dx).hypot(self.y - a.y - u * dy)
    }
}

#[derive(Clone, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Stroke {
    pub id: Uuid,
    pub color: u32,
    pub width: f32,
    pub samples: Vec<Sample>,
}
impl Stroke {
    pub fn push(&mut self, p: Sample) {
        if self
            .samples
            .last()
            .is_none_or(|q| p.t >= q.t && p.distance(*q) > 0.08)
        {
            self.samples.push(p);
        }
    }
    fn hit(&self, p: Sample, r: f32) -> bool {
        let radius = r + self.width * 0.75;
        self.samples
            .iter()
            .copied()
            .scan(self.samples[0], |a, b| {
                let d = p.segment_distance(*a, b);
                *a = b;
                Some(d)
            })
            .any(|d| d <= radius)
    }
}

#[derive(Clone, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Page {
    pub format: String,
    pub version: u8,
    #[serde(default)]
    pub title: String,
    pub notebook: Uuid,
    pub id: Uuid,
    pub revision: u32,
    pub ruled: bool,
    pub strokes: Vec<Stroke>,
}
fn valid_title(title: &str) -> bool {
    !title.trim().is_empty() && title.chars().count() <= 80 && !title.chars().any(char::is_control)
}
impl Page {
    pub fn rename(&mut self, name: &str) -> bool {
        let title = name.trim();
        if !valid_title(title) {
            return false;
        }
        if self.title != title {
            self.title = title.into();
            self.revision += 1;
        }
        true
    }

    pub fn blank(notebook: Uuid, id: Uuid) -> Self {
        Self {
            format: "paperly-ink".into(),
            version: 2,
            title: "My notebook".into(),
            notebook,
            id,
            revision: 0,
            ruled: true,
            strokes: vec![],
        }
    }
    pub fn encode(&self) -> String {
        serde_json::to_string(self).unwrap()
    }
    pub fn decode(s: &str) -> Option<Self> {
        if s.len() > 16_000_000 {
            return None;
        }
        let mut page: Self = serde_json::from_str(s).ok()?;
        if page.version == 1 && page.title.is_empty() {
            page.version = 2;
            page.title = "My notebook".into();
        }
        let mut ids = HashSet::from([Uuid::nil(), page.id, page.notebook]);
        if ids.len() != 3
            || page.format != "paperly-ink"
            || page.version != 2
            || !valid_title(&page.title)
            || page.revision >= 1_000_000_000
            || page.strokes.len() > MAX_STROKES
            || page.count() > LIMIT
        {
            return None;
        }
        for line in &page.strokes {
            if !ids.insert(line.id)
                || !COLORS.contains(&line.color)
                || !WIDTHS.contains(&line.width)
                || line.samples.is_empty()
            {
                return None;
            }
            let mut last = 0.;
            for p in &line.samples {
                if !(0.0..=W).contains(&p.x)
                    || !(0.0..=H).contains(&p.y)
                    || !p.t.is_finite()
                    || p.t < last
                    || p.pressure.is_some_and(|v| !(0.0..=1.).contains(&v))
                {
                    return None;
                }
                last = p.t;
            }
        }
        Some(page)
    }
    pub fn count(&self) -> usize {
        self.strokes.iter().map(|s| s.samples.len()).sum()
    }
}

enum Edit {
    Insert(usize, Stroke),
    Remove(usize),
    Rule,
}
pub struct Book {
    pub page: Page,
    undo: Vec<Edit>,
    redo: Vec<Edit>,
}
impl Book {
    pub fn new(page: Page) -> Self {
        Self {
            page,
            undo: vec![],
            redo: vec![],
        }
    }
    fn apply(&mut self, e: Edit) -> Edit {
        self.page.revision += 1;
        match e {
            Edit::Insert(i, s) => {
                self.page.strokes.insert(i, s);
                Edit::Remove(i)
            }
            Edit::Remove(i) => Edit::Insert(i, self.page.strokes.remove(i)),
            Edit::Rule => {
                self.page.ruled = !self.page.ruled;
                Edit::Rule
            }
        }
    }
    fn edit(&mut self, e: Edit) {
        let inverse = self.apply(e);
        self.redo.clear();
        self.undo.push(inverse);
        if self.undo.len() > 64 {
            self.undo.remove(0);
        }
    }
    pub fn add(&mut self, s: Stroke) -> bool {
        if s.samples.is_empty()
            || self.page.strokes.len() >= MAX_STROKES
            || self.page.count() + s.samples.len() > LIMIT
        {
            return false;
        }
        self.edit(Edit::Insert(self.page.strokes.len(), s));
        true
    }
    pub fn erase(&mut self, p: Sample, r: f32) -> bool {
        if let Some(i) = self.page.strokes.iter().rposition(|s| s.hit(p, r)) {
            self.edit(Edit::Remove(i));
            true
        } else {
            false
        }
    }
    pub fn rule(&mut self) {
        self.edit(Edit::Rule)
    }
    pub fn history(&self) -> [bool; 2] {
        [!self.undo.is_empty(), !self.redo.is_empty()]
    }
    pub fn undo(&mut self) {
        if let Some(e) = self.undo.pop() {
            let inverse = self.apply(e);
            self.redo.push(inverse)
        }
    }
    pub fn redo(&mut self) {
        if let Some(e) = self.redo.pop() {
            let inverse = self.apply(e);
            self.undo.push(inverse)
        }
    }
}

#[derive(Clone, Copy, Default, PartialEq)]
pub struct View {
    pub left: f32,
    pub top: f32,
    pub scale: f32,
}
impl View {
    pub fn fit(w: f32, h: f32) -> Self {
        let scale = ((w - 24.) / W).min((h - 24.) / H).max(0.01);
        Self {
            left: (w - W * scale) / 2.,
            top: (h - H * scale) / 2.,
            scale,
        }
    }
    pub fn screen(self, x: f32, y: f32) -> (f32, f32) {
        (self.left + x * self.scale, self.top + y * self.scale)
    }
    pub fn page(self, x: f32, y: f32) -> (f32, f32) {
        ((x - self.left) / self.scale, (y - self.top) / self.scale)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn p(x: f32) -> Sample {
        Sample {
            x,
            y: 2.,
            t: 1.,
            pressure: None,
        }
    }
    fn book() -> Book {
        Book::new(Page::blank(Uuid::from_u128(1), Uuid::from_u128(2)))
    }
    fn dot() -> Stroke {
        Stroke {
            id: Uuid::from_u128(3),
            color: COLORS[0],
            width: 2.5,
            samples: vec![p(1.)],
        }
    }
    #[test]
    fn intersection_and_history() {
        let mut b = book();
        let mut s = dot();
        s.push(p(200.));
        b.add(s);
        assert!(b.erase(p(100.), 1.));
        b.undo();
        assert_eq!(b.page.strokes.len(), 1);
        b.redo();
        assert!(b.page.strokes.is_empty());
        b.undo();
        b.rule();
        assert!(!b.history()[1]);
        assert_eq!(b.page.revision, 6);
    }
    #[test]
    fn backup_validation() {
        let mut b = book();
        b.add(dot());
        let s = b.page.encode();
        assert_eq!(Page::decode(&s).unwrap().strokes[0].samples, [p(1.)]);
        assert!(Page::decode(&s.replace("paperly-ink", "future")).is_none());
        b.add(dot());
        assert!(Page::decode(&b.page.encode()).is_none());
        b.undo();
        b.page.strokes[0].samples[0].x = 601.;
        assert!(Page::decode(&b.page.encode()).is_none());
    }
    #[test]
    fn legacy_title_and_identity() {
        let mut original = book();
        original.add(dot());
        let mut json = serde_json::to_value(&original.page).unwrap();
        json.as_object_mut().unwrap().remove("title");
        json["version"] = 1.into();
        let mut opened = Page::decode(&json.to_string()).unwrap();
        assert_eq!(opened.id, original.page.id);
        assert_eq!(opened.strokes[0].id, original.page.strokes[0].id);
        assert!(!opened.rename("  "));
        assert!(!opened.rename(&"x".repeat(81)));
        assert!(opened.rename(" Linear algebra ∑ "));
        assert_eq!(opened.revision, 2);
        assert_eq!(
            Page::decode(&opened.encode()).unwrap().title,
            "Linear algebra ∑"
        );
        json["version"] = 2.into();
        assert!(Page::decode(&json.to_string()).is_none());
    }
    #[test]
    fn dot_and_transform() {
        let mut b = book();
        b.add(dot());
        assert!(b.erase(p(1.), 1.));
        for (w, h) in [(820., 1080.), (1180., 720.), (360., 600.)] {
            let v = View::fit(w, h);
            let (x, y) = v.screen(22., 45.);
            let (a, b) = v.page(x, y);
            assert!((22. - a).abs() + (45. - b).abs() < 0.001);
        }
    }
}
