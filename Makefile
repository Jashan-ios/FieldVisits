SHELL := /bin/bash
SIMULATOR ?= $(shell xcrun simctl list devices available -j | python3 Scripts/simulator.py)
DEVICE := $(SIMULATOR)
BUILD := .build/DerivedData
XCODE := xcodebuild -project FieldVisits.xcodeproj -scheme FieldVisits -configuration Debug -destination "platform=iOS Simulator,id=$(DEVICE)" -derivedDataPath "$(BUILD)"

.PHONY: run test boot

run: boot
	$(XCODE) build
	xcrun simctl install "$(DEVICE)" "$(BUILD)/Build/Products/Debug-iphonesimulator/FieldVisits.app"
	xcrun simctl launch --terminate-running-process "$(DEVICE)" com.example.FieldVisits

test: boot
	$(XCODE) test

boot:
	@test -n "$(DEVICE)" || { echo "No accessible iPhone simulator. Check xcrun simctl list devices available."; exit 1; }
	xcrun simctl bootstatus "$(DEVICE)" -b
	open -a Simulator --args -CurrentDeviceUDID "$(DEVICE)"
