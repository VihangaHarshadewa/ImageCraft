<div align="center">

<img src="assets/images/icon.png" width="96" alt="ImageCraft icon">

# ImageCraft

**Your creative photo toolbox, built with Flutter.**

Edit, convert, batch process and share your photos.

</div>

## Screenshots

<p align="left">
  <img src="https://github.com/user-attachments/assets/ad023264-643d-4c8a-b963-ed0a8c1fe850" width="280" alt="Home screen">
  &nbsp;&nbsp;
  <img src="https://github.com/user-attachments/assets/4bc14a97-ae9c-42d5-bd86-6213b183e850" width="280" alt="Photo editor">
</p>

## Features

- **Editor:** crop (free, 1:1, 4:3, 16:9), rotate, flip, draw and add text, with undo and redo.
- **Filters:** Golden, Cool and Mono presets with adjustable intensity.
- **Resize, compress and convert:** export as JPG, PNG or WebP with a quality slider and size estimate.
- **Batch tools:** resize, convert, watermark and target a file size for many photos at once. Saved copies have EXIF data, including location, removed.
- **Collage:** combine 2 to 9 photos in 1, 2 or 3 columns.
- **Images to PDF:** reorder pages, then share as A4 or fit-to-image.
- **Gallery:** browse albums and select several photos to edit.
- **Convenience:** automatic drafts, recent files, a custom save album and light, dark or system themes.

AI enhance and clean-up is not available yet.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer and an Android device or emulator.

```bash
git clone https://github.com/VihangaHarshadewa/ImageCraft
cd ImageCraft
flutter pub get
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

> Release builds are currently signed with the debug key. Add your own signing config and application ID before publishing.

## Project structure

```
lib/
├── main.dart      # App entry point
├── components/    # Reusable widgets
├── models/        # Data models
├── pages/         # Screens
├── services/      # Image rendering and storage
└── theme/         # Colors and icons
```

## Built with

[image_picker](https://pub.dev/packages/image_picker) ·
[flutter_image_compress](https://pub.dev/packages/flutter_image_compress) ·
[photo_manager](https://pub.dev/packages/photo_manager) ·
[gal](https://pub.dev/packages/gal) ·
[pdf](https://pub.dev/packages/pdf) ·
[share_plus](https://pub.dev/packages/share_plus) ·
[shared_preferences](https://pub.dev/packages/shared_preferences) ·
[path_provider](https://pub.dev/packages/path_provider)

Fonts: Inter and Lucide. Their licenses are in `assets/fonts/`.
