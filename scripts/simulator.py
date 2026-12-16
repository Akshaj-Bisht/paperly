"""Select a concrete iPad supported by the generated scheme and active SDK."""
import re
import sys

choices = []
for line in sys.stdin:
    if "Ineligible destinations" in line:
        break
    fields = dict(re.findall(r"(platform|OS|name|id):\s*([^,}]+)", line))
    if fields.get("platform") != "iOS Simulator" or not fields.get("name", "").startswith("iPad"):
        continue
    if not re.fullmatch(r"[0-9A-Fa-f-]{36}", fields.get("id", "")):
        continue
    version = tuple(map(int, fields["OS"].strip().split(".")))
    if version >= (18,):
        choices.append((version, "11-inch" in line, fields["id"]))
if not choices:
    sys.exit("No eligible iPad simulator in xcodebuild destinations")
print(max(choices)[2])
