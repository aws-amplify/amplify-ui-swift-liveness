# Changelog

## 1.7.0 (2026-12-15)

### Features

- let apps provide the text shown by the liveness views (#285)

### Bug Fixes

- pick up a language the app switches to while running (#283)
- remove localized strings no code path can show (#263)

## 1.6.0 (2026-11-06)

### Features

- add session and face tracking diagnostics (#279)

## 1.5.3 (2026-10-26)

### Bug Fixes

- don't crash when a frame arrives while the video is finishing (#276)

## 1.5.2 (2026-10-15)

### Bug Fixes

- don't restart the light challenge colors when the face is lost (#273)

## 1.5.1 (2026-10-12)

### Bug Fixes

- keep the screen awake during the liveness check (#269)
- start the check straight away, without restarting the camera (#267)

## 1.5.0 (2026-10-07)

### Features

- add options to hide or replace the close button (#262)
- add FaceLivenessDetectorTheme for customizing colors and fonts (#260)

### Bug Fixes

- align the light challenge video with the timestamps sent to the service (#265)
- match Android's liveness check layout (#259)

## 1.4.10 (2026-10-01)

### Bug Fixes

- show face distance hints on every frame, matching Android (#257)

## 1.4.9 (2026-09-24)

### Bug Fixes

- Re-export credential protocols for import FaceLiveness (#253)

## 1.4.8 (2026-09-22)

### Bug Fixes

- correct preview geometry on resized windows and gate non-portrait use (#246)

## 1.4.7 (2026-09-09)

## 1.4.6 (2026-09-02)

### Bug Fixes

- handle face loss during active check, correct REC indicator visibility, and distinguish interrupted sessions (#240)
- restore brightness after liveness check (#236)

## 1.4.5 (2026-07-27)

### Bug Fixes

- update amplify dependency for url signing fix (#231)

## 1.4.4 (2025-11-10)

### Bug Fixes

- capture weak self reference in dispatchqueue execute blocks (#220)

## 1.4.3 (2025-10-13)

### Bug Fixes

- avoid invoking onCompletion handler twice for non-service errors (#214)

## 1.4.2 (2025-07-17)

## 1.4.1 (2025-07-01)

## 1.4.0 (2025-06-30)

### Features

- add no-light/facemovementonly challenge and back camera support  (#131)

## 1.3.5 (2025-03-18)

## 1.3.4 (2025-01-13)

## 1.3.3 (2024-09-24)

## 1.3.2 (2024-08-20)

## 1.3.1 (2024-08-19)

### Bug Fixes

- Returning .userCancelled when the app goes to the background during a Liveness check. (#167)

## 1.3.0 (2024-08-06)

### Features

- Adding new error when the camera is not available even though permissions were granted. (#163)

## 1.2.18 (2024-07-29)

### Bug Fixes

- Fixing a crash when attempting to call finishWriting (#161)

## 1.2.17 (2024-07-11)

### Bug Fixes

- Updating the camera frame position when the subviews are laid out (#158)

## 1.2.16 (2024-07-02)

### Bug Fixes

- Fixing video not being mirrored in the 'Get Ready' screen (#153)

## 1.2.15 (2024-06-26)

## 1.2.14 (2024-05-15)

## 1.2.13 (2024-05-06)

## 1.2.12 (2024-04-25)

### Bug Fixes

- remove strong reference retain cycle from camera preview view model (#135)

## 1.2.11 (2024-04-23)

## 1.2.10 (2024-04-18)

## 1.2.9 (2024-04-11)

### Bug Fixes

- prevent AVCaptureSession from starting during session configuration (#124)

## 1.2.8 (2024-04-09)

### Bug Fixes

- update preview layer to be optional and check for nil values (#122)

## 1.2.7 (2024-03-18)

### Bug Fixes

- use higher priority task queue for AVCaptureSession (#118)

## 1.2.6 (2024-03-11)

## 1.2.5 (2024-02-08)

### Bug Fixes

- add additional guard for finishing AVAssetWriter (#108)

## 1.2.4 (2024-02-05)

### Bug Fixes

- ensure video image is mirrored (#105)

## 1.2.3 (2024-02-05)

### Bug Fixes

- cleanup camera session in the preview page (#101)

## 1.2.2 (2024-01-10)

### Bug Fixes

- resolve race condition when starting AVCaptureSession (#93)

## 1.2.1 (2023-12-05)

### Bug Fixes

- send the final video event at a delayed time interval (#87)

## 1.2.0 (2023-12-04)

### Features

- **ux**: update get ready page with new preview screen (#78)

## 1.1.4 (2023-10-31)

### Bug Fixes

- prevent duplicate session timeout error messages (#70)

## 1.1.3 (2023-10-23)

### Bug Fixes

- update session timed out error handling (#65)

## 1.1.2 (2023-10-05)


