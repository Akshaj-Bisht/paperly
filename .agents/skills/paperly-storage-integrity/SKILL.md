---
name: paperly-storage-integrity
description: Implement or review notebook metadata, revision-safe drawing saves, atomic storage, backup/export, archive import, trash, migration, recovery and privacy.
---

# Data integrity workflow
1. Read docs/ARCHITECTURE.md persistence contract and TESTING.md. Canonical per-notebook manifests and drawing files; optional SwiftData is a rebuildable index only.
2. Define Codable versioned schemas, UUID-based paths, repository protocol/actor with injectable filesystem errors. Never derive file paths from notebook titles. Distinguish new blank page from missing/corrupt existing data.
3. Capture immutable bytes, page ID and revision on relevant lifecycle events; debounced writes with bounded flush latency, serial actor, newer revisions win. Avoid stale save to wrong page; wait or retain dirty state on navigation and background. Save state reflects durable result and exposes retry. No unconditional canvas reset.
4. Use atomic single-file writes and coherent manifest ordering or journal/versioned generation. Assets/page data before publish manifest, clean orphaned items only after consistency check. Recovery never overwrites unreadable ink with empty content. Trash is recoverable.
5. Export coherent snapshot after flush. Validate archive schema, paths, symlinks, sizes/entry counts, compression ratios, IDs and references before staging import. Never overwrite on conflict; remap IDs. Include original PDF and editable ink. Use ZIP dependency only if justified and pinned; no shell tools on iPad.
6. Test round trips, disk full/injected failure, interruption, concurrent/stale saves, migration/unknown versions, malformed malicious archives and duplicate restore. Use nonprivate synthetic data. Document any durability limitation honestly.
