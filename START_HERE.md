# Initial prompt for the coding agent

You are the lead engineer for Paperly, a native iPad-only handwritten note-taking app. Implement it in this repository, do not merely produce a plan or a visual mockup. The owner uses Notability/Goodnotes but wants a free, simple, offline-first notebook with excellent Apple Pencil writing. Take inspiration from the familiar workflow of those apps, especially a generous page, quick tools and page navigation, but design an original interface. Never reproduce proprietary artwork, icons, exact visual arrangements, app branding or screenshots.

## Environment
- Owner: CachyOS Linux, VS Code/T3 Code/Codex or another coding agent, physical A16 11-inch iPad.
- No local macOS/Xcode, no paid Apple developer membership, no mandatory Swift Playgrounds.
- Develop on Linux; compile with the actual Apple iPadOS SDK on a GitHub-hosted macOS runner. Generate a device (arm64) unsigned IPA for personal re-signing with SideStore. Do not assume this route works until a real install succeeds.
- Work in the existing repo if any. Ask before publishing an existing/private repository, enabling paid services, changing owner settings, or accessing credentials.

Read AGENTS.md and all docs/ first. Discover and use the repository's six skills when relevant. Treat docs/ROADMAP.md as the order of work. Update docs/STATUS.md with implementation, checks run, evidence, blockers and next steps. If delegation is supported, use isolated ownership as specified in the roadmap; otherwise implement sequentially. Never claim tests succeeded when they were not run.

First implement Phase 0 and Phase 1: reproducible Xcode project generation, real first-party PencilKit canvas, minimal original editor, tool controls, debounced + lifecycle-safe drawing persistence, tests, macOS CI and IPA packaging. Produce a runnable increment, not placeholders. Run Linux checks available locally, then actual macOS checks if CI access is available. If you cannot trigger remote CI, supply exact steps; label the device build and install unverified. When an owner-only step is needed, ask for that specific test and explain why. Do not require the owner to provide Apple credentials, pairing files or signing secrets to you.

Continue milestone by milestone once their gates pass. Keep the app usable at every milestone. In your final report, state changed files, features actually working, commands/evidence, limitations, and the exact next action. Do not publish to the App Store or provision accounts. No network analytics, subscriptions, AI or unnecessary dependencies.

Read the product and architecture specifications before implementation. Favor real code, native frameworks, small reviewable changes, good empty/error states and note integrity over feature count. If requirements conflict or an API doesn't exist at the deployment target, stop only the affected work, propose a viable fallback and document the decision.
