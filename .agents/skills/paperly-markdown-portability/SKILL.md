---
name: paperly-markdown-portability
description: Implement ordinary Markdown document editing, safe preview, standard .md open/save/export, unified library and future hybrid-compatible .paperly structure.
---

# Paperly Markdown Portability

1. Owner confirmed separate notebook and Markdown documents first; handwriting is first milestone. Read PRODUCT, DOCUMENT_FORMAT and ARCHITECTURE. No hybrid editing or sync before prerequisites.
2. Use GPUI text input capabilities verified in selected revision or tested reusable component: cursor, selections, keyboard, clipboard, Unicode/IME, undo/redo. Raw UTF-8 text canonical; optionally split preview using maintained Rust Markdown parser. Sanitize raw HTML and unsafe links; no script or default remote asset fetch.
3. Native file picker reads existing .md, saves atomic with external-modification check; user retains standard .md interoperability. Browser import/export ordinary .md and IndexedDB drafts. No silently changed formatting/newline or destructive conversion.
4. Same library shows distinct document types. .paperly archive can carry Markdown and ink typed references/assets, reserved hybrid content. Preserve original unsupported/mixed archive read-only or refuse explicitly; never drop unknown content. Test plain .md roundtrip, file conflict, and typed archive portability.
5. Keep platform-specific I/O behind repository contract. No mandatory account/backend. Report actual text input/preview tests on Linux and browser; do not claim native Windows/Android tested without evidence.
