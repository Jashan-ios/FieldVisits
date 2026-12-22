# FieldVisits

Log shop visits on an iPhone without waiting for a connection. Today shows visits from the current local calendar day, newest first. The in-app server works without a network.

## Run

Use a Mac with Xcode 16 or later, Swift 6, the Xcode command line tools and an installed iPhone simulator running iOS 17 or later. From the repository root run

```sh
make run
```

The Makefile uses Python 3 to select an available iPhone on the newest installed iOS runtime, boots it, builds and launches the app. To choose a particular device, use `make run SIMULATOR=<UDID>`. You can also open FieldVisits.xcodeproj and run the FieldVisits scheme. No packages, credentials or physical device are required.

## Try an offline visit

1. Turn on **Simulate offline** in Today. Tap **+** and enter a shop name, outcome and optional note.
2. Save. The banner explains that visits are on the phone. The row should say **Not synced**.
3. Turn simulation off. Pending visits upload immediately. A simulated failure changes the status to **Retrying**. Pull down to try again without waiting.
4. To check persistence, save another visit offline and run `make run` again without deleting the app. The row should remain. Simulation resets to online on launch, so the status may already be **Synced**.

## How sync works

- Save writes to SwiftData before dismissing the form. If the write fails, the form keeps its values and shows the error. Today reads only from SwiftData.
- One loop checks at startup and every five seconds, skipping ticks during an active upload. Saving, returning to the foreground or refreshing during an upload queues one more pass. Manual refresh takes priority.
- Each pass sends eligible pending visits oldest first, including older days. The fake waits half a second and randomly fails 20% of online requests. It remembers accepted UUIDs in UserDefaults so a repeated upload counts once.
- The app persists each result. Failures schedule another attempt after 2, 4, 8, 16, 32, then 60 seconds. The next eligible pass retries it. There is no attempt limit.
- Pulling to refresh or switching offline simulation off bypasses the delay. Today refreshes its date range on significant clock changes and when the app becomes active.

## Tests

Run `make test` to execute Swift Testing on the simulator. Seven tests cover successful uploads, failure and eligibility, manual retry, capped delays, older visits and overlapping requests, duplicate IDs after a lost response, and reopening an on-disk store. Tests use zero delay and no random failures. The disk test creates a temporary store, and the other sync tests use in-memory SwiftData.

## What I would change

I would replace continuous polling with a wake-up at the earliest retry date, keeping the immediate save and refresh triggers. This would avoid repeatedly fetching an empty queue during a long shift.

## Next steps and stopping point

For a production API I would enforce a unique visit ID on the server and test a dropped response after a successful write. UserDefaults is only a stand-in for the server here. Sync runs while the app is active and resumes on launch. Photos and background uploads are out of scope.

I used Codex to plan and implement the app, review the sync logic and troubleshoot simulator selection. I ran `make run` successfully on my Mac with Xcode 27.2. The iOS app and test bundle compiled, and all seven tests passed on macOS using the same model, service and test sources in a temporary Swift package. I haven't confirmed a full test run on the iOS simulator or included a screen recording.
