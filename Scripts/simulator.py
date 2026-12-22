import json
import re
import sys

data = sys.stdin.read()
if not data:
    sys.exit(1)
devices = json.loads(data)["devices"]
phones = []
for runtime, group in devices.items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(map(int, runtime.split(".iOS-")[1].split("-")))
    for device in group:
        model = device["deviceTypeIdentifier"].split(".")[-1]
        if model.startswith("iPhone") and version >= (17,):
            number = re.search(r"\d+", model)
            phones.append((version, int(number[0]) if number else 0, model, device["udid"]))

if not phones:
    sys.exit("Install an iOS 17 or newer iPhone simulator in Xcode.")
print(max(phones)[-1])
