# LCD Date

Apple Watch app with retro LCD-style date complications (Month first, Day first, Day name). WidgetKit extension in `LCDDateWidgets`. Complications use `.unredacted()` so the date shows before the first unlock. Website picture: `lcd-date-shot-v5.jpg` on apps-website. Has a privacy manifest.

## How Senalbert likes to work

1. Use plain English. When asked, explain step by step. If he says "don't put it in a chart", don't use charts or tables.
2. "Don't do nothing until I tell you" means wait: don't change, build, commit, push or upload anything until he says go.
3. Show pictures before uploading them to the website.
4. Say "iPhone", "iPad" or "Apple Watch", whichever is right, not just "device".
5. Ask before anything that can't be undone.

## Version rules

- 1.0 is the first release, then 1.1, 1.2, and so on.
- Every update gets a "What's New" list (the README's Versions section).
- The build number goes up by 1 on every upload.
- Every update: change the version and build number on both the iPhone wrapper target "LCD Date" and the "LCD Date Watch App" target, so they match. Archive with the "LCD Date" scheme. The complications target (LCDDateWidgetsExtension) needs the same build number too, or Apple rejects the upload.
- iPhone and Apple Watch icons must match (Guideline 2.3.8): when the icon changes, put the same 1024×1024 picture (no transparency) in both `LCD Date/Assets.xcassets` and `LCD Date Watch App/Assets.xcassets`.
- Every December: make a new version with the icon's year changed to the new year, submit it early in December, and schedule it to release on January 1. Make the icon with `swift IconMaker/make-icon.swift <year>` (writes both AppIcon.png files); don't redraw the icon by hand. Show Senalbert the new icon before committing.

## Senalbert's projects

- App Store apps (release around November 1): WatchTamer, LCD Date, PM & DST, Make Forever QR Codes.
- Downloader: personal use only, never on the App Store.
- Website: apps.senalbert.com (repo apps-website); app support pages live there.
- On hold: Lighthouse Island, Lost Signal: Unit 117. Cancelled: Volt Pair (don't touch it).
- Next up, in order: (1) Attendance web page, (2) sign all four apps and Downloader with the paid developer team so Xcode installs last a year, (3) first App Store upload, step by step.
