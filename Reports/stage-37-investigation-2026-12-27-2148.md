# For Rome and Tyler

Verified the current Promised Land build on the iPhone 17 Simulator using the existing Xcode device session `Stage 37 Move Verification` (the session key was accepted directly; Xcode would not create a second session with that name). The fresh-state launch, edit mode, starter move, Done save, and relaunch persistence all worked. No project files were edited; this report is the only file added.

# Test on your iPhone

No iPhone test was performed. This was Simulator-only verification on `iPhone 17` / iOS 27.2.

# For the Architect

## Destination and launch

- Xcode destination checked immediately before the run: active scheme `Promised Land`, active destination `iPhone 17`, Simulator, iOS 27.2.
- The app was installed and run with DEBUG `-resetProgress` for a fresh reader/island state. The requested app-delete operation was not available through the Xcode device tools, so the fresh reset argument was used instead.
- Edit mode was entered on the fresh state with the DEBUG `-editIsland` launch argument. This is the existing app entry point and did not modify project files.

## Screenshots inspected

1. `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_46_23_306-screenshot.png`
   - Fresh new-reader/island state after a 3-second settle period.
   - Clouds remain as the background pattern but the island is fully visible: one starter house/place, empty lower starter plot, Start · Genesis 1 card, and the four-tab bar.

2. `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_46_54_706-screenshot.png`
   - Edit mode settled state.
   - Shows the edit controls (Cancel, Undo, Tidy up, Done), the instruction text, the two platform areas with edit grid, and the disabled Extras tray.

3. `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_47_20_929-screenshot.png`
   - Post-drag / in-edit verification frame before Done.
   - The empty starter footprint is highlighted green at its moved location on the lower platform, and the instruction changes to `Green means it fits. Tap Done when finished.` This confirms the drag landed in a valid position.

4. `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_47_35_254-screenshot.png`
   - Settled frame after tapping Done.
   - Edit controls and grid are gone; the island returns to the normal home view. The starter land is visibly in the moved lower-center position. This is the reliable post-save frame (the immediately following capture at `21_47_27_797` was still in the normal exit animation and is not used as the settled result).

5. `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_47_47_581-screenshot.png`
   - Clean relaunch after the save.
   - The normal home view returns with the starter land still in the moved lower-center position, the house above it, the player character visible near the house, the Start · Genesis 1 card, and the bottom navigation. The saved move persisted across relaunch.

## Other captured artifacts

- Edit-mode hierarchy: `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_46_54_706-hierarchy.txt`
  - Confirmed hit points for Cancel, Undo, Tidy up, and Done; Done was tapped at `{345.3, 102.0}`.
- Fresh home hierarchy: `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_46_23_306-hierarchy.txt`
- Relaunch hierarchy: `/var/folders/6k/48whtdrs2s93ncys_10k2tkh0000gn/T/ActionArtifacts/7C3EFD16-E58E-42AA-A26B-9AB14B4FD79C/DeviceInteractionSynthesize/Stage 37 Move Verification-21_47_47_581-hierarchy.txt`

## Limitations

- The device interaction capture API returns a screenshot after an interaction completes; it did not expose a mid-gesture frame while the finger was physically down. The drag verification screenshot is therefore the immediate post-drag edit frame, with the green valid footprint visible before Done.
- No full build/test suite was run; this request was runtime verification of the current installed build.
- No real iPhone was used, so iPhone hardware behavior and performance remain unverified.
