import json
import re
import sys

data = sys.stdin.read()
if not data:
    sys.exit(1)
devices = json.loads(data)["devices"]
phones = []
for runtime, group in devices.items():
    # Some runtimes append a device identifier, e.g. iOS-27-2-iPhone19-4.
    match = re.search(r"\.iOS-(\d+(?:-\d+)*)", runtime)
    if not match:
        continue
    version = tuple(map(int, match[1].split("-")))
    for device in group:
        model = device["deviceTypeIdentifier"].split(".")[-1]
        if model.startswith("iPhone") and version >= (17,):
            number = re.search(r"\d+", model)
            phones.append((version, int(number[0]) if number else 0, model, device["udid"]))

if not phones:
    sys.exit("Install an iOS 17 or newer iPhone simulator in Xcode.")
print(max(phones)[-1])
