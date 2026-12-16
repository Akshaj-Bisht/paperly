"""Create a self-contained Swift Playground app from the native app sources."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
archive = root / "build/Paperly-Playground.zip"
archive.parent.mkdir(exist_ok=True)
files = [root / "Playground/Package.swift"]
for directory in ("App", "Sources/PaperlyCore"):
    files.extend(sorted((root / directory).rglob("*.swift")))
if len({file.name for file in files}) != len(files):
    raise ValueError("Playground source names must be unique")
with ZipFile(archive, "w", compression=ZIP_DEFLATED) as output:
    for file in files:
        output.write(file, "Paperly.swiftpm/" + file.name)
print(archive)
