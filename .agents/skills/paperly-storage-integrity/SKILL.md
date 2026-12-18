---
name: paperly-storage-integrity
description: Implement local notebook/Markdown repositories, IndexedDB, native filesystem, save revisions, portable archives, backup, migrations and future sync readiness.
---

# Paperly Storage Integrity

1. Read ARCHITECTURE, DOCUMENT_FORMAT, MIGRATION and TESTING. Shared typed Document kinds, stable IDs, user data canonical vector ink or plain Markdown. Web IndexedDB; desktop atomic workspace files with common model. No mandatory remote server.
2. Save deltas/snapshots identified by page/document ID and revision. Serialize writes, transaction compare-and-swap, wait for commit completion before Saved. Debounce bounded, flush on navigation/background where possible, handle browser suspension. Failed writes retain dirty state, retry, never overwrite corrupt/missing content with blank.
3. Native .md external file changes detect via hash/mtime; preserve source and create conflict copy on conflict. Web .md import/export plain text, not binary replacement. Protect user-selected folders.
4. Archive .paperly version marker, typed manifest, markdown and ink page contents plus original assets. Validate ZIP traversal/absolute paths/symlinks/limits/compression ratio, IDs/references/geometry/schema, stage import atomically, remap duplicates, never destructive overwrite. Unsupported hybrid preserved read-only until feature.
5. Browser storage persistence request/estimate when supported; not guaranteed. External Files backup and verified restore, no cache/localStorage for notebook canonical data. Stable origin and distinct contexts; no data clearing during PWA update. Sync optional later, require owner opt-in and conflict policy, no upload now.
6. Test save ordering, aborted/failed writes, duplicate/external conflict, migration, corrupt inputs and valid roundtrip across platform adapters. Report limitations.
