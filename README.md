# MathQuest

A PISA-inspired mathematical puzzle adventure for primary school children (Android, Flutter).
Players travel through five locations, solving real-life maths problems in Malaysian everyday contexts (RM, bus, school, nature park).

- Works **fully offline**. No ads, no purchases, no accounts.
- Only a **nickname** is saved, on the device.
- 40 original questions across the four PISA content areas (Quantity, Space & Shape, Change & Relationships, Uncertainty & Data).

## The game

| Level | Place | Focus |
|-------|-------|-------|
| 1 | Supermarket | Prices, offers, change |
| 2 | City Adventure | Time, distance, bar graphs, tables |
| 3 | Amusement Park | Shapes, perimeter, area, patterns |
| 4 | Nature Park | Sequences, simple equations, ordering |
| 5 | Space Adventure | Data, chance, sudoku-style logic |

Each level has 5 challenges (about 3-5 minutes), played from easy to hard.
A wrong answer gets one more try; after that the solution is explained. Finishing a level always earns at least 1 star.
After each level a cartoon car drives to the next destination: tap the coins on the road, then try the optional quick challenge.

Puzzle types: multiple choice, number keypad, drag-and-drop ordering, matching, sudoku-style grid, graph and table reading.

## Project structure

```
lib/
  main.dart               app start-up
  screens/                splash, home, profile, world map, game, level complete,
                          journey, achievements, settings
  widgets/                cartoon buttons/cards, characters, car, answer inputs,
                          graph/table views, feedback sheet
  models/                 Question, GameLocation, PlayerProgress
  game_logic/             answer checking, scoring/stars, question selection
  data/                   locations, achievements, question loader
  services/               saving progress, audio, app-wide state
  theme/                  colours and text styles
assets/
  data/questions.json     all questions (edit this to add more)
  audio/                  sound effects and music (generated WAV files)
  fonts/Fredoka.ttf       rounded font (SIL Open Font License)
test/                     unit and widget tests
```

### Adding questions or levels

- **New question:** add an entry to `assets/data/questions.json`. Copy an existing one of the same `type`
  (`multipleChoice`, `numberInput`, `ordering`, `matching`).
- **New level:** add a `GameLocation` in `lib/data/locations_data.dart` and questions with the matching `"location"` number.
  Run `flutter test`: it checks every question and that each level has enough questions.

## Setup (VS Code)

1. Install [Flutter](https://docs.flutter.dev/get-started/install) and Android Studio (for the Android SDK and emulator).
2. In VS Code install the **Flutter** extension.
3. Open this folder, then in the terminal:

```bash
flutter doctor        # fix anything marked with a red X
flutter pub get       # download packages
flutter test          # optional: run all tests
```

## Run on an emulator

1. In VS Code press `Ctrl+Shift+P` -> **Flutter: Launch Emulator** (create one in Android Studio's Device Manager first).
2. Press `F5` (or run `flutter run`).

## Run on a real Android phone

1. On the phone: Settings -> About phone -> tap **Build number** 7 times, then enable **USB debugging** in Developer options.
2. Plug in the USB cable and accept the prompt on the phone.
3. Run `flutter devices` to check it is listed, then `flutter run`.

## Build an APK

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`. Copy it to a phone and open it to install
(allow "install unknown apps" if asked).

## Packages

`shared_preferences` (saving progress), `flutter_animate` (animations), `audioplayers` (sound).
The font is bundled instead of using `google_fonts` so the game works offline on first launch.
