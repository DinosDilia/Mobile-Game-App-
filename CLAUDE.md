# MathQuest: project context (handoff from the first chat)

Flutter Android game for **primary school children**. Educational, PISA-inspired maths puzzles in Malaysian everyday contexts (RM, bus, school, nature park). The user is a beginner at Flutter: explain things simply.

- Project path: `/home/dinos_dilia/mobile_game_app/mathquest`
- GitHub: https://github.com/DinosDilia/Mobile-Game-App-.git (remote `origin`, branch `main`)
- Separate from the user's Laravel project CoPED-PULSE. Do not put game code there.
- Style reference from the user: flat, bright cartoon supermarket scene ("Math Market Adventures") with kids, price tags, a big calculator. All characters are drawn in code (`lib/widgets/cartoon_*.dart`).

## Original requirements (summary)

- Framework: Flutter/Dart, VS Code, Android, **offline**, local storage (`shared_preferences`), `flutter_animate`, `audioplayers`.
- 4 PISA content areas: Quantity, Space & Shape, Change & Relationships, Uncertainty & Data. 3 processes: Formulate, Employ, Interpret.
- 5 locations: Supermarket, City Adventure, Amusement Park, Nature Park, Space Adventure. Each level takes 3-5 minutes.
- 3 difficulties (easy, medium, hard) rising gradually.
- Puzzle types: multiple choice, missing number, ordering (drag and drop), matching, sudoku-style grid, graph/table reading.
- Between levels: car journey animation, coins, destination unlock, short optional mini challenge.
- Rewards: stars, points, badges, coins, unlockable destinations, achievements dashboard. No punishment, no ads, no purchases, no manipulative features. Wrong answers can be retried.
- 10 screens: splash, home, profile, world map, game, feedback, level complete, journey, achievements, settings.
- At least 40 questions (10 per category), each with id, category, difficulty, scenario, text, options, answer, explanation, skill.
- Only a nickname is collected from the child.

## What is built (all done and tested)

- All screens above, working navigation, no decorative buttons.
- 40 questions in `assets/data/questions.json` (exactly 10 per category).
- Scoring: 100 points first try, 50 on second try, 0 if the solution is revealed, hint costs 20 (minimum 10). Stars: 3 for 80% or more, 2 for 50% or more, otherwise 1 (finishing always gives at least 1 star). Coins: 5 or 3 per correct answer, plus 10 bonus for 3 stars. Level N+1 unlocks when level N is completed.
- Store (in Profile, tabs Cars and Characters): the only place to buy car types (hatch 20 coins, van, sport, pickup, jeep, rocket) and characters with coins. "My car" and "Pick your character" show only owned items. Each car has its own colour, changed for free in "My car". New players own NO car: the journey and home screen show the character walking on foot until the first car is bought. Owners can also pick "Walk" in My car (selectedCar = -1) to keep walking. Quick challenge has 6 easy kinds.
- Sounds and music are generated WAV files in `assets/audio/`. Font Fredoka is bundled so it works offline.
- Tests: `flutter test` runs 36 tests (question bank checks, answer checking, scoring, saving/reset, and a full level played with real taps). `test/flutter_test_config.dart` loads the real font so layout checks are realistic.

## Known limits and next steps

- **Never built into an APK or run on an emulator/phone** (the first machine had no Android SDK). Visuals, animation and audio are not yet checked by eye. First job in a new chat: run `flutter run` and fix whatever looks wrong.
- Not pushed to GitHub yet: the user must run `git push -u origin main` and sign in (no GitHub login in the Claude terminal).
- `package:flutter/material.dart` gives "deprecated" info notes on the newest Flutter (3.50). Kept on purpose for compatibility with older versions.
- Ideas: better artwork, more questions and levels, a progress save in the middle of a level, a parent/teacher view.

## Conventions

- Game logic (`lib/game_logic/`) stays free of UI code so it can be unit tested.
- To add a level: add a `GameLocation` in `lib/data/locations_data.dart` and questions with the matching `"location"` id. `flutter test` validates the question bank.
- Run `flutter analyze` and `flutter test` before committing.
- Commit author email for this repo is GitHub's no-reply address; do not put the user's personal email in commits.
