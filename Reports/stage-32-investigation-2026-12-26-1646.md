# Stage 32 investigation: 3 UI test failures from the 16:23 full run

Branch: `stage-32-verse-tap-tests` (uncommitted stage 32 code; nothing switched, stashed or committed)

## For Rome and Tyler

None of the 3 failures came back: each test passed 3 out of 3 times when run on its own. None of them points to the stage 32 change, so stage 32 looks safe to commit. Two of the failures came from a test tapping before an animation had finished. In the third, the app was closed during launch and left no crash report.

## Test on your iPhone

Nothing new to check for this investigation.

## For the Architect

Simulator: iPhone 17e, iOS 27.2 (`ACDCA870-…`), the same one used for the 16:23 run (`Test-Promised Land-2026.12.26_16-23-44--0800.xcresult`). The app was built once with `build-for-testing`. Each test was then run with `test-without-building -only-testing:… -parallel-testing-enabled NO` into its own result bundle.

### Q1. Runs on their own, 3 each

| Test | Passed |
|---|---|
| ContinueReadingUITests.testLinkClosesEditorAndKeepsDraft | 3/3 |
| JournalHomeUITests.testFiveHundredEntryHomeAndFiltersRemainInteractive | 3/3 |
| JournalSearchUITests.testTwoNotesSearchReferencePinThenShelvesByBook | 3/3 |

Each result bundle shows `passedTests: 1, failedTests: 0`. My first batch never ran: `xcodebuild` started outside the project folder (exit 66, "does not contain an Xcode project"), so I discarded it and reran.

### Q2. Baseline on d34f9dc

Not run. No test failed in Q1, and the prompt asks for a baseline only after a failure. No worktree was created.

### Q3. What was on screen in the 16:23 failures

The evidence comes from the 16:23 xcresult: activity timelines, UI hierarchies, screen recordings (frames pulled out) and synthesized tap coordinates.

- **JournalSearch (line 71, `action-bar-Note`)**: this is a **problem in the test**.
  - The tap on `Close tip` landed at (51.4, 185.7). XCTest reports the "Close tip" button with the whole tip card's frame, (15.5, 174.5, 359 × 111.7). That point is the card's top-left, not its × button, so the tip stayed open.
  - The `verse-1` tap at (88, 271.7) was inside the tip card, which goes down to y 286. The tip got the tap, so no verse was selected.
  - The recording frames at 10.5 s and 12.8 s, and the hierarchy at the failure, all still show "Tap a verse to select it".
  - The stage 32 change only moves a marker when a verse's first 5 characters wrap onto a second line. Verse 1's marker sits on its first line, next to the drop cap, so I don't think stage 32 moved it. This is an inference: I didn't measure where the marker was before stage 32.
- **ContinueReading (line 80, `Your journals`)**: this is a **problem in the test** (L4).
  - `Start reading` was tapped about 0.5 s after it appeared, while the "How reading works" card was still sliding up. The tap was ignored.
  - The card stayed open from 12.6 s to the end of the recording, and it is in the hierarchy at the failure.
  - The `Back to Library` tap then failed with "Computed hit point {-1, -1}", so the reader never closed.
  - This test doesn't use `-exposeVerseTargets`, so stage 32 can't affect it.
- **JournalHome (line 20, `Journal`)**: **cause unknown**.
  - The new app process (pid 6987) launched at 16:28:26 and was killed with SIGKILL at 16:28:33.7, with no crash report.
  - Its last log lines are normal launch messages. The recording shows the launch clouds, then the iOS Home Screen.
  - I couldn't find what sent the kill. The app didn't crash itself: no fatalError, no report. A Simulator or XCTest problem is likely but unproven.
  - This test doesn't use stage 32's code.

### NOTICED BUT NOT FIXED

- `JournalSearchUITests` closes the tip by tapping the "Close tip" element. That element's frame is the whole card, so the tap can miss the ×, and `verse-1` sits under the card. The same pattern exists in `JournalCreationUITests:93` and `VerseTapSelectUITests`, which use the same launch arguments.
- `ContinueReadingUITests` taps `Start reading` as soon as it exists and doesn't wait for the card to finish moving (L4).

CHANGES MADE: None. Only this report was added. Temporary files in `/tmp/s32inv` were removed, apart from the extracted frames and logs.
