"""Generate a root-scoped, content-versioned release worker after Trunk."""
import hashlib
import json
from pathlib import Path

root = Path("dist")
files = sorted(p for p in root.rglob("*") if p.is_file() and not p.name.startswith(".") and p != root / "sw.js")
paths = ["/" + p.relative_to(root).as_posix() for p in files]
assert "/index.html" in paths and any(p.endswith(".wasm") for p in paths)
worker = Path("scripts/worker.js").read_text()
digest = hashlib.sha256(worker.encode())
for path, file in zip(paths, files):
    digest.update(path.encode())
    digest.update(hashlib.sha256(file.read_bytes()).digest())
(root / "sw.js").write_text(
    f'const version = "paperly-{digest.hexdigest()}";\n'
    f'const files = {json.dumps(paths)};\n' + worker
)
