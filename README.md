# Brain Crown

An offline brain-training game for Android and iPhone, made with Flutter. Each
day has one short test of logic, calculation, memory and visual puzzles. It ends
with your brain and a crown on your strongest area.

"Brain Crown" is a placeholder name.

## Parts

| Folder | What it holds |
| --- | --- |
| `packages/brain_engine` | The rules: puzzles, scoring, growth and streaks. No Flutter. |
| `app` | The screens, drawings, sounds and saved progress. |
| `.github/workflows` | Tests and an Android install file for every change. |

The daily test comes from the date alone, so every phone gets the same questions
without a server. `packages/brain_engine/test/saved/daily_v1.txt` holds 30 days
of questions. If a change alters them, the tests fail.

## Run it

You need Flutter 3.50.4.

```sh
flutter pub get
cd app && flutter run
```

## Test it

```sh
dart analyze
(cd packages/brain_engine && dart test)
(cd app && flutter test)
(cd app && flutter test integration_test --device-id <phone>)
```

The last command plays a whole test and a practice on a phone, in about four
minutes. It needs a phone without the game on it. GitHub can do the same with
the "Virtual phone" workflow, which you start by hand.

After you change how a screen looks, draw the saved pictures again on Linux:

```sh
cd app && flutter test --update-goldens test/screens_test.dart
```

## Try it on an Android phone

Every change builds an install file. Open the latest run of the "Checks"
workflow and download `brain-crown-android`. It needs Android 11 or newer.

Test builds share the key in `app/android/app/testing.keystore`, so a new one
installs over the last one and keeps your progress. This key is public to anyone
with the code. Google Play needs a separate, private key.

## Generated files

- `app/lib/data/database.g.dart`: `cd app && dart run build_runner build`
- `app/assets/sounds`: `cd app && dart run tool/make_sounds.dart`
- `daily_v1.txt`: `cd packages/brain_engine && dart run tool/save_daily_questions.dart`.
  Only for a new rules version.
