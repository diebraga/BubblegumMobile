# Bubblegum Mobile

An iPhone prototype that opens the Duolingo website and displays a movable front-camera preview over the lesson. Independent project, unaffiliated with Duolingo. Requires iOS 17 or later. No Safari extension, recording engine or server.

**Status** — Compiles for iPhone without signing. Real-device login, pronunciation grading, camera orientation, segmentation and iOS screen recording remain unverified. See the [test plan](PLAN.md).

## Install for development

1. Open BubblegumMobile.xcodeproj in Xcode. The generated project is included. XcodeGen is only needed to regenerate it after changing project.yml.
2. Select the BubblegumMobile target, then Signing & Capabilities. Select your development team and a unique bundle identifier if required.
3. Connect an iPhone, choose it as the destination and run the app. Follow Apple's device pairing and development prompts.

## Try a lesson

- Sign in directly on the Duolingo website. Start with the camera off. The app does not import an existing session from Safari or the native app. External sign-in pages are blocked. Google sign-in may be unavailable.
- Check whether the web course offers the speaking activity and actually grades an answer. Microphone permission alone is insufficient.
- Tap the camera icon. Drag the preview or choose a corner and size from the settings menu. Try Transparent background. If masking fails, the regular camera image may be visible.
- The camera preview uses local image processing. Only the Duolingo website can request microphone access in the main frame. Its website uses its own cookies and network services. The app does not save camera frames to disk.
- To test recording, use iOS Screen Recording manually after signing in. Check the result in Photos for both voices and visible face movement before recording a full lesson. Avoid showing private information.

## Developer checks

Run from the repository root on macOS with Xcode selected.

```sh
swiftc App/Policy.swift Tests/main.swift -o /tmp/bubblegum-checks && /tmp/bubblegum-checks
xcodebuild -project BubblegumMobile.xcodeproj -scheme BubblegumMobile -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```
