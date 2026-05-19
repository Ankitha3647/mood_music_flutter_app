# Mood Muse

Mood Muse is a Flutter mood-based music app with:

- Beautiful interactive UI
- Voice mood detection
- Mood playlist cards
- Local audio playback from app assets
- YouTube search/open button for every song
- Custom app logo and Android launcher icon

## How to run

```bash
flutter clean
flutter pub get
flutter run
```

## Local songs

The app currently includes demo MP3 files in:

```text
assets/audio/
```

These demo files are only short generated tones so the local player works immediately.

To add your own local songs:

1. Put your MP3 files in `assets/audio/`.
2. Open `lib/main.dart`.
3. Find the song list.
4. Change the last value of each `Song(...)` to your MP3 path.

Example:

```dart
Song(
  'My Song',
  'My Artist',
  '3:30',
  'English',
  <String>['happy', 'pop'],
  'assets/audio/my_song.mp3',
),
```

Then run:

```bash
flutter clean
flutter pub get
flutter run
```

## YouTube links

Every song has a YouTube button. It opens YouTube search using the song title and artist.

## Logo

The logo is here:

```text
assets/logo/mood_muse_logo.png
```

The Android launcher icon has also been updated inside:

```text
android/app/src/main/res/mipmap-*/ic_launcher.png
```

## Android permissions

The main permissions are already added in:

```text
android/app/src/main/AndroidManifest.xml
```

They include microphone access for voice mood detection and internet access for YouTube links.
