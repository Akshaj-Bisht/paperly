# Portable Paperly document format

Use .paperly as a versioned ZIP container. It is not a proprietary binary-only replacement for Markdown. Plain .md documents remain plain UTF-8 files on native desktop, also import/exportable on the web. Both document kinds share library navigation. Later hybrid documents may combine pages and Markdown sections; the initial editor need only edit distinct kinds.

Illustrative schema (final field validation agreed before coding):
```json
{
  "format": "paperly",
  "schemaVersion": 1,
  "id": "document-uuid",
  "kind": "notebook",
  "title": "Machine Learning",
  "contents": [
    {"type": "inkPage", "id": "page-uuid", "path": "pages/page-uuid.json"}
  ],
  "assets": [],
  "revision": 1
}
```
A Markdown document uses kind markdown and a markdown content node with path markdown/main.md. Future hybrid uses kind hybrid plus ordered mixed nodes. Every reference validated, unique ID, paths match strict relative allowlist, asset sizes and hashes where used. Numeric geometry values finite and bounded, page sample lists bounded; no arbitrary executable content. Archive may hold original images and PDFs. Export/download snapshot must include all references, write after durable revision. Import stages validation then transaction; duplicate ID imports as a separate copy with rewritten references, original preserved. Do not reinterpret a native PencilKit archive as this portable web format. If an older app encounters hybrid or new content type, retain original archive read-only or refuse with clear message and permit external export; never silently strip data. Do not implement hybrid editing yet.

Cross-device sync later, using explicit document IDs, revision/conflict rules and content hashes, not automatic by file extension. Content ownership remains user-controlled, local first. Standard .md direct save preserves exact user text and respects external edits.
