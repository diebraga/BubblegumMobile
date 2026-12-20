# iPhone feasibility plan

## 1. Check the real lesson first

Use a persistent WKWebView with the official Duolingo site as its main page. Test on a physical iPhone before investing in editing or distribution. Record the device, iOS version, course, lesson type and pass/fail for each row. All device checks are pending.

| Test | Pass condition | If it fails |
|---|---|---|
| Open Learn with camera off | Normal sign-in page or existing web session | Check network, retry in Safari as a control |
| Sign in manually | French-to-Chinese course loads and survives relaunch | Use Duolingo’s own email login if available. Google OAuth may block embedded browsers. Never copy cookies or intercept passwords |
| Find Speak in Practice | Same repeat-after-me activity as the iPhone app | Compare Safari and the native app. Stop if the web course lacks this feature |
| Speak with preview off | A real answer is graded | Check microphone permission and browser support. Audio capture alone cannot prove speech recognition |
| Repeat with preview on | Lesson audio, speech grading and moving face all work | Disable segmentation, test without Bluetooth and retry |
| Move and resize | Face stays within the safe area, away from lesson controls | Use corner and size shortcuts |
| Open Control Centre, return, lock, resume | Preview resumes only if previously enabled | Check interruptions and permission changes |
| Manually record 20 seconds using iOS with microphone on | Photos playback contains movement, both voices and the entire exercise | Check capture restrictions and audio conflicts. Do not promise recording compatibility |
| Two ten-minute sessions | No freeze or unacceptable heating, all lessons work | Use standard preview and reduce processing |

## 2. First build

Keep the interface in English. Use a camera-only capture session and let the web page request its own microphone. Start with camera off. Restrict browsing and microphone permissions to trusted HTTPS Duolingo origins. Add a movable, resizable, mirrored preview and optional on-device person segmentation. Preserve the regular preview if segmentation fails.

## 3. Decision

Proceed to signing and wider testing only after the actual lesson works on-device. If the web exercises are missing or incompatible, document the limitation. An independent phrase trainer would require a separate decision and would not update Duolingo progress.

No Safari extension, recording engine, uploads, analytics, custom login, backend, or changes to Bubblegum desktop, WebMirror or RedNote Studio.
