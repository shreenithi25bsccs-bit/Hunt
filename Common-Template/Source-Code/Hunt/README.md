# HobbyHunt

A friendly Flutter app for trying creative hobbies. Drawing Studio includes a
freehand canvas with color choices, brush sizing, eraser, undo, clear
confirmation, and a local save gallery. Mandala Studio offers seven patterns
with click-to-color petals and separate saves in My Gallery. Makeup Artist
Studio previews lipstick, eyeshadow, and blush on a face template with
selectable shades, and saves each makeup look separately in My Gallery.
Saving an artwork opens a short, skippable check-in about feelings and enjoyment;
mandala check-ins also cover color impressions and relaxation, while makeup
check-ins ask how easy the look was to create. Saved reflections appear with
their artwork in the read-only preview. When a check-in is saved, an "Activity
Completed" message confirms that the artwork and check-in are done.
My Gallery combines all three kinds of saved work in a dated thumbnail grid.
Each activity also shows recent saves beside the workspace on wide screens and
in a compact thumbnail strip on smaller screens. Select a thumbnail to open a
read-only preview; returning to an activity keeps its current canvas unchanged.
New drawing, mandala, and makeup sessions open separately, keeping previous
designs available. In a web browser, choose **Download image** from the preview
to save that artwork as a PNG through the browser's normal download flow.

Local profiles let people on the same device keep their galleries separate.
Profiles and artwork are stored on the device; they are not authenticated
accounts and do not sync between devices. Artwork saved before profiles were
added remains in the default **Me** profile.

A **Daily Challenge** card shows a new drawing theme and palette, mandala design,
and makeup look for each day; yesterday's saved artworks remain in My Gallery.
The **Progress** page summarizes completed activities, saved artworks, and quiz
results for each hobby. **Try as Teacher** opens a separate Teacher profile with
a five-step quick start so a teacher can open a hobby, start a new activity,
create artwork, save it, and complete the quiz without touching student work.

The app is organized into six pages: **Home**, **Hobbies**, **Gallery**,
**Journal**, **Quiz**, and **Progress**. The Hobbies page offers all six hobbies:
**Drawing**, **Mandala Art**, **Makeup Artist**, **Dream Room Designer**,
**Garden Creator**, and **Cute Pet Creator**. Choosing a hobby opens its own
activity and quiz; saved creations from all six hobbies appear in My Gallery,
and the Journal stores personal notes and moods.

The **Quiz** page offers separate 6-question feedback quizzes for all six
hobbies, covering favourite designs, colours, decorations, and user experience.
Each profile's answers are saved separately and a friendly "Activity Completed"
confirmation appears after submit. The **Progress** page shows, for every hobby,
completed activities, saved artworks, attended quizzes, latest quiz result, and
whether the hobby is completed.

## Run

```powershell
flutter pub get
flutter run -d chrome
```

## Verify

```powershell
flutter analyze
flutter test
```
