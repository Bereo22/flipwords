# FlipWords

Multi-language vocabulary learning app with 3D flip card animations. Supports English, Turkish, Spanish, German, and French.

## Screenshots

<!-- Add screenshots here -->

## Features

- 819 vocabulary words across 5 languages (EN, TR, ES, DE, FR)
- 3D flip card animation for interactive learning
- Text-to-speech pronunciation in all supported languages
- Smart repetition - incorrect words automatically repeat
- Independent progress tracking per language pair
- Custom word management (add, edit, delete)
- Sound effects with toggle option
- Progress persistence across sessions
- Progressive Web App (PWA) support

## Download & Use

### Android
Download the APK from [Releases](https://github.com/Bereo22/flipwords/releases) and install.

### Web / iOS
Open [flipwords0.netlify.app](https://flipwords0.netlify.app) in your browser. On iOS, tap Share > "Add to Home Screen" for a native app experience.

## Tech Stack

- **Flutter** 3.27.1 / Dart 3.6.0
- **SharedPreferences** - Data persistence (per language pair)
- **Audioplayers** - Sound effects
- **Flutter TTS** - Text-to-speech pronunciation
- **Material Design 3** - UI components

## Project Structure

```
lib/
  main.dart                          # Main UI, flip card, learning screen
  screens/language_selection_screen.dart  # Language pair picker
  models/word.dart                   # Multi-language word model
  services/
    word_manager.dart                # Word pools, progress, game logic
    sound_manager.dart               # Sound effects
    tts_manager.dart                 # Text-to-speech
assets/
  words_multilingual.json            # 819 words x 5 languages
  sounds/                            # Correct, wrong, flip sounds
  fonts/                             # DM Sans font
web/                                 # PWA config (manifest, index)
android/                             # Android build config
```

## Build from Source

```bash
flutter pub get
flutter run

# Android APK
flutter build apk --release

# Web
flutter build web --release
```

## How to Use

1. Select your source and target language
2. Swipe the card to flip and reveal the translation
3. Tap the speaker icon to hear pronunciation
4. Mark as correct (checkmark) or incorrect (cross)
5. Incorrect words will be repeated until mastered
6. Switch language pairs anytime - progress is saved independently

## License

MIT License
