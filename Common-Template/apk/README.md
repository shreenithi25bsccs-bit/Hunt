# Hobby Hunt — Project README

Release APK: **`hobby-hunt-1.0.0.apk`** (51,255,169 bytes / 48.9 MB)

## 1. APP NAME

**Hobby Hunt** — a friendly creative-hobbies app built with Flutter.

## 2. DESCRIPTION

Hobby Hunt helps users explore, practise, and track six creative hobbies in one
place: **Drawing**, **Mandala Art**, **Makeup Artist**, **Dream Room Designer**,
**Garden Creator**, and **Cute Pet Creator**. Each hobby has its own interactive
studio, a 7-day challenge with tick boxes, a priced starter list of materials,
and a 6-question interest quiz. Saved work stays safely in a personal gallery,
with notes in a journal and progress reports for every hobby. Separate local
profiles keep each person's work private on the same device.

## 3. 5 FEATURES

1. **Six Interactive Hobby Studios** — freehand drawing canvas, click-to-colour
   mandala patterns, makeup look preview, and three tap-to-place scene creators
   (Dream Room, Garden, Cute Pet), plus a **Save** button and previous artwork panel.
2. **7-Day Challenge with Tick Boxes** — seven different daily ideas for each of
   the six hobbies; tap the box for each completed day and track `/7` progress.
3. **Starter Lists with Rs Prices** — item-wise material costs and estimated total
   cost for all six hobbies, plus simple "What you need" and "How to start" steps.
4. **My Gallery with Download** — dated cards of every saved creation, read-only
   preview, and a **Download** button to export artwork as a PNG.
5. **Quizzes, Journal & Progress** — separate 6-question quizzes per hobby, mood
   and note journal, "Activity Completed" confirmation, and per-hobby completed /
   saved artworks / attended quizzes / 7-day challenge status.

## 4. SEQUENCE OF CODING

1. Set up the Flutter project (`Common-Template/Source-Code/Hunt`) with Material 3
   theming, six bottom-navigation tabs, and local `UserProfile` session handling.
2. Built the first three studios: Drawing canvas with strokes/colours/undo/clear,
   Mandala pattern colouring, and Makeup preview with lipstick/eyeshadow/blush.
3. Added local persistence using `SharedPreferences` for profiles, galleries,
   mood check-ins, and quiz answers so saved art survives app restarts.
4. Added My Gallery with dated thumbnails, read-only preview, and PNG download;
   added the short, skippable check-in after saving an artwork.
5. Added Daily Challenge, Progress page, Try as Teacher profile, and Journal page.
6. Expanded to six hobbies by adding `ScenePlacement` / `SavedScene` creators for
   Dream Room Designer, Garden Creator, and Cute Pet Creator, plus six separate
   interest quizzes and per-hobby progress.
7. Added `HobbyChallenges` (7 daily prompts and priced starter lists for all six
   hobbies) and `SevenDayChallengeStore` with tick-box completion.
8. Verified with `flutter analyze` and `flutter test` (29 tests passing), then built
   the release APK and copied it to `Common-Template/apk/hobby-hunt-1.0.0.apk`.

## 5. TECHNICAL ASPECTS

- **Framework / Language:** Flutter 3.x + Dart (Material 3, `NavigationBar`,
  `IndexedStack`, `CustomPaint`, `GestureDetector`).
- **Storage:** `SharedPreferences` (JSON-encoded galleries, quiz answers, journal
  entries, profiles, 7-day challenge ticks) — fully offline, no login or server.
- **Rendering:** custom `CustomPainter` classes for drawing strokes, mandala
  patterns, makeup templates, and scene placements; PNG export via `toImage()`.
- **State:** `StatefulWidget` with `FutureBuilder` reloads and profile-scoped keys
  so student and teacher data never mix.
- **Quality checks:** `flutter analyze` (no issues) and `flutter test` (29/29 passed).
- **Build:** `flutter build apk --release` (currently uses Flutter's debug signing
  config; configure a production keystore before store publishing).

## 6. OUTCOMES

- A complete, installable Android APK with six pages and six working hobby studios.
- All saved artworks, previous galleries, and separate profiles are preserved.
- Every hobby has its own 7-day challenge (7 tick boxes), priced starter list,
  6-question quiz, and progress card.
- Users can download their creations as PNG images and write journal notes.
- Clean analyzer result and a passing automated test suite covering end-to-end flows.

## 7. END USER KU EPADI POI SERUTHU (How to Use)

1. Open the app and choose a profile (default **Me**, or create/switch profiles;
   teachers can use **Try as Teacher**).
2. On the **Home** page, see all six hobby cards and the 7-day challenge summary.
3. Go to the **Hobbies** tab and tap a hobby (for example, **Drawing**).
4. First see that hobby's **7-day challenge** — tick the box for Day 1, Day 2, etc.
   as you finish each day's idea.
5. Read the **starter list** below it to see the materials, Rs prices per item,
   estimated total cost, and simple steps to begin.
6. Tap **Start drawing / Color a mandala / Create a look / Design…** to open the
   hobby studio and create your artwork.
7. Press **Save** to send the creation to **My Gallery** and complete today's
   challenge day; optionally fill in or skip the short check-in.
8. Take that hobby's **quiz** from the studio or the **Quiz** tab.
9. Open **Gallery** to view saved work and tap **Download** to save a PNG.
10. Write thoughts in the **Journal** tab, and check **Progress** for completed
    activities, saved artworks, attended quizzes, and `7-day challenge: x/7 days`.

## 8. WORKFLOW

```text
Start App -> Select Profile -> Home (all 6 hobbies + 7-day summary)
   -> Hobbies tab -> Tap a hobby
      -> 7-day challenge (tick boxes) -> Priced starter list
         -> Start activity -> Hobby studio -> Save
            -> Saved to My Gallery + challenge day ticked
            -> Check-in -> "Activity Completed" -> Hobby quiz
   -> Gallery (view / Download PNG)   -> Journal (notes & moods)
   -> Quiz (6 questions per hobby)    -> Progress (per-hobby summary)
```

**Rebuild / install the APK:**

```powershell
cd ..\Source-Code\Hunt
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\..\apk\hobby-hunt-1.0.0.apk -Force
adb install -r hobby-hunt-1.0.0.apk
```

## 9. FEATURE EXHANCEMENT (Future Enhancements)

- Push reminders for the daily 7-day challenge idea of each hobby.
- Export the Journal and Progress report as a shareable PDF.
- Add more mandala patterns, makeup shades, and scene decorations.
- Multi-device cloud sync with optional user accounts.
- Badges and streaks for completing 7 days in a hobby.
- Production signing keystore and app-store release packaging.
