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

# Let a new iPad-created project supply its own manifest and @main entry point.
# Keep the standalone app's storage path and shared implementation unchanged.
parts = []
for file in files[1:]:
    text = file.read_text()
    if file.name == "PaperlyApp.swift":
        colors, entry = text.split("@main\nstruct PaperlyApp: App {")
        store, body = entry.split("    var body: some Scene {")
        view = body.split("WindowGroup {", 1)[1].split("\n        }", 1)[0]
        text = colors + "struct PaperlyLibrary: View {" + store + "    var body: some View {" + view + "\n    }\n}\n"
    for line in text.splitlines():
        # New app templates can have a deployment target below iPadOS 18.
        if line.startswith(("struct ", "enum ", "final class ", "private ", "actor ", "extension ")):
            parts.append("@available(iOS 18.0, *)")
        parts.append(line)
    parts.append("")

parts.append("""struct PaperlyRoot: View {
    var body: some View {
        if #available(iOS 18.0, *) {
            PaperlyLibrary()
        } else {
            Text("Paperly requires iPadOS 18 or later.")
        }
    }
}
""")
source = archive.parent / "Paperly.swift"
source.write_text("\n".join(parts))
print(source)
