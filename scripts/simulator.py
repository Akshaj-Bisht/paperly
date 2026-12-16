"""Select a real, available iPad simulator from simctl's JSON device list."""
import json
import re
import sys

choices = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"\.iOS-(\d+(?:-\d+)*)$", runtime)
    if not match:
        continue
    version = tuple(map(int, match[1].split("-")))
    for device in devices:
        name = device["name"]
        if version >= (18,) and device["isAvailable"] and name.startswith("iPad"):
            choices.append((version, "A16" in name, "11-inch" in name, device["udid"]))
if not choices:
    sys.exit("No available iPad simulator running iOS 18 or newer")
print(max(choices)[-1])
