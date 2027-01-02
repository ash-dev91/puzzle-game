# Brain Crown

An offline brain-training game for Android and iPhone, made with Flutter. Each
day has one short test of logic, calculation, memory and visual puzzles. It ends
with your brain and a crown on your strongest area.

## Parts

| Folder | What it holds |
| --- | --- |
| `packages/brain_engine` | The rules: puzzles, scoring, growth and streaks. No Flutter. |
| `app` | The screens, drawings, sounds and saved progress. |
| `store` | Words and pictures for Google Play. |
| `testers` | Who the AI testers are, and what they look for. |
| `.github/workflows` | Tests and an Android install file for every change. |

The daily test comes from the date alone, so every phone gets the same questions
without a server. A challenge between friends grows from a random number in the
same way, and its code holds that number and the four scores.

`packages/brain_engine/test/saved` holds 30 days of questions for each version
of the rules. If a change alters them, the tests fail. New rules must start on a
future date, in `Rules` in `test_seed.dart`, so that phones with an older game
keep getting the same test until then.

## Puzzles

| Area | First puzzle | Second puzzle |
| --- | --- | --- |
| Logic | Balance the scales | Scrambled picture |
| Calculation | Missing number | Number path |
| Memory | Repeat the shapes | Phone number |
| Visual | Count what flies past | Spotlight |

Each has 12 difficulty steps, in a table at the top of its file in
`packages/brain_engine/lib/src/puzzles`. In the daily test, each area alternates
between its two puzzles.

Four more puzzles are only for practice. They never come up in the daily test,
in challenges or in trials:

| Area | Puzzle | What to do |
| --- | --- | --- |
| Logic | Colour flood | Fill the board with one colour in a few moves. |
| Logic | Candy jars | Sort the candies, so that each jar holds one colour. |
| Visual | Untangle the stars | Drag the stars until no lines cross. |
| Visual | Light the lamps | Turn the wires until the battery lights every lamp. |

Such puzzles are old ideas that many games share. The code, levels, words and
drawings here are our own. The time limits are first guesses. To take one into
the daily test, remove its `isOnlyPractice` and add new `Rules`.

## How the game follows each player

- **Practice**: every puzzle remembers the step at which it ended, and goes on
  there. Two right answers in a row move it up, and a wrong one moves it down.
  Until the first mistake, one quick answer is enough to move up. A right answer
  above that step in the daily test moves it up too.
- **Classic**: every exercise has a skill from 1 to 12, worked out from the
  points of its rounds. It sets the first step of a round. If an open level is
  too hard, the game goes back to the one below until it fits again. A level
  that the player chooses stays. See `classic/skill.dart`.
- **The daily test, challenges and trials** never follow the player, because
  friends compare them and everyone gets the same questions.

## Classic

"Play Classic" on the home page is another way to play: four rounds of 45
seconds, one for each area, each against the clock. It ends with a brain in four
parts that fill up with your points. A finished Classic day keeps the streak,
just as a daily test does, and the two never change each other's results.

| Area | Open from the start | | Opens at 200 | Opens at 400 |
| --- | --- | --- | --- | --- |
| Visual | Highest ball | Star count | Falling leaves | Spotlight |
| Memory | Lit windows | Shape order | Phone number | Box stack |
| Calculation | Quick sums | Clock gap | Alien landing | Running total |
| Logic | Spider web | Picture slider | Balance the scales | Odd one out |

The exercises of an area take turns in the daily rounds, and a player can swap
one of them each day. "All exercises" plays any open one by itself. Each has the
levels Junior, Master and Genius, with 600, 800 and 1,000 points at most. Bronze,
silver and gold take 50, 70 and 85% of that, and gold opens the next level. A
wrong answer costs 2 seconds, so that tapping at random wins nothing.

The brain rating opens the other eight. It starts at 0, moves 15% of the way to
the average of each day's four rounds, and never drops.

The rules are in `packages/brain_engine/lib/src/classic`. A level has four
difficulty steps. A right answer makes the next question a step harder, and a
wrong one makes it two steps easier. A round starts at the step that the
player's earlier rounds have shown. How many right answers fill a round, in
`exercise.dart`, is a first guess.

## Accounts

A player can sign in with Google in Settings, so that their progress is saved
online and follows them to another phone. The game works fully without that.

- `app/lib/data/account/sync.dart` decides when the phone and the account meet,
  and `merge.dart` puts the two together. Nothing that was won on either phone
  gets lost, and growth never counts twice.
- Each account has one document in Firestore, `saves/<account id>`. It holds the
  text from `progress_text.dart`. Raise the version there when the game gets a
  new puzzle, exercise or badge.
- `firebase/firestore.rules` lets players reach only their own save. After a
  change, publish it in the Firebase console, under Firestore > Rules.
- `firebase_config.dart` names the Firebase project. Its values are in every copy
  of the game and are not secret.
- Google sign-in works only in builds whose key has its SHA-1 fingerprint in the
  Firebase console. That includes the key that Google Play signs with.
- `store/delete-account.md` is the page that Google Play links to for deleting an
  account.

There are no accounts on iPhones yet. Apple also asks for "Sign in with Apple"
there.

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
(cd app && flutter test integration_test/full_play_test.dart --device-id <phone>)
```

The last command plays every puzzle of the daily test on a phone, in about six
minutes.
`classic_play_test.dart` does the same for Classic, in about eight. Both need a
phone without the game on it. GitHub can do the same with the "Virtual phone"
workflow, which you start by hand, once for each test.

The "Agent testers" workflow lets [Mobile Agent
Testers](https://github.com/pierridotite/mobile-agent-testers) try the game like
a new player. `["robot"]` opens every screen without any AI. The people in
`testers/personas.json` are played by Claude agents, and together they cover the
whole game. They need a key: see the top of `.github/workflows/testers.yml`.

An agent needs seconds for each look at the screen, so it plays a copy with a
slower clock, from `app/tool/tester_game.dart`. In `personas.json`, `copy` says
which one: `real`, `slow`, or `saved` (slow, with a saved game of two weeks).
Reports go to the Releases page.

After you change how a screen looks, draw the saved pictures again on Linux:

```sh
cd app && flutter test --update-goldens test/screens_test.dart
```

## Try it on an Android phone

Every change builds an install file. Open the Releases page and download
`brain-crown.apk` from "Newest test build". It needs Android 11 or newer.

The builds on the Releases page share a private key, so a new one installs over
the last one and keeps your progress. GitHub has it in two secrets, under
Settings > Secrets and variables > Actions:

- `TESTERS_KEY` is the key file as text: `base64 -w0 testers.jks`. The key in it
  is called `testers`.
- `TESTERS_KEY_PASSWORD` is its password.

Without them, the checks of the default branch fail and nothing is published.
Keep a copy of both somewhere safe. With another key, every tester would have to
remove the game first. Google sign-in needs the SHA-1 fingerprint of this key in
the Firebase console.

Builds of other branches, and the ones you make yourself, use the key in
`app/android/app/testing.keystore`. It is public to anyone with the code, so
never give such a build to players. Versions up to 1.0.0 on the Releases page
still have it. Google Play has a separate, private key.

## Google Play

The "Google Play" workflow builds the signed file and uploads it. Start it by
hand, after the checks of the default branch have passed:

- **only check the connection** uploads nothing and lists what is on Google Play.
- **internal** and **alpha** are testing tracks. The new version waits there as a
  draft, unless you choose to give it to the testers now.

The closed test gets the `test` build, and the shop gets `public`. The workflow
can't publish to everybody. Upload the `public` build to the internal track, and
then promote that release to production in the Play Console.

Google Play takes each version number only once, so raise it in
`app/pubspec.yaml` before each upload. The first sentence about the version in
`CHANGELOG.md` becomes its "What's new".

It was set up once like this:

- `store/connect_google_play.sh`, run in Google Cloud Shell, made a robot account
  that only this workflow can use. There is no password or key file for it. Run
  it again with the new name if the default branch is ever renamed.
- In the Play Console, under "Users and permissions", that account may view Brain
  Crown and release it to testing tracks, and nothing else.
- Two secrets on GitHub hold the upload key: `PLAY_UPLOAD_KEY` is the key file as
  text, and `PLAY_UPLOAD_KEY_PASSWORD` is its password.

To build the file yourself, run `app/tool/build_for_play.sh test`. It makes
`app/build/app/outputs/bundle/release/app-release.aab`. The script says where the
key has to be.

Google Play signs the game again with its own key, so it can't install over a
test build from the Releases page. Remove the test build first.

`app/assets/privacy.md` is both the page in the game and the public
[privacy policy](https://github.com/ash-dev91/puzzle-game/blob/HEAD/app/assets/privacy.md)
that Google Play links to.

## Screen sizes

A page is never wider than 520 (`maxContentWidth`), and stands in the middle of
a tablet. In a window with less room than a small phone, `enough_room.dart` draws
the whole game smaller. `screens_test.dart` opens every page in such windows.

Google Play seems to look for two things in the finished file. Without them, it
warned that the game doesn't fit all screens:

- No `screenOrientation` in the Android manifest, because it would also hold
  tablets. `upright.dart` keeps only phones upright.
- A call of `EdgeToEdge.enable`, which is in `MainActivity.kt`. The rules in
  `app/android/app/proguard-rules.pro` keep it in the file.

## Languages

The game is in English and Arabic. Both texts stand next to each other in the
code, as `say('Settings', 'الإعدادات')` from `app/lib/language.dart`. The privacy
policy has one file for each language, so a change in `app/assets/privacy.md`
also belongs in `privacy_ar.md`.

`arabic_test.dart` opens every page in Arabic and saves its picture. It fails if
a page still shows English words.

## Find out if the areas are equally hard

The four area averages of real players should be within 5 points of each other.
In a test build, Settings has "Send my results", which shares a small file with
the player's answers and times. Put the files in one folder and compare them:

```sh
cd packages/brain_engine && dart run tool/compare_players.dart <folder>
```

Builds without `--dart-define TEST_BUILD=true` don't have that button.

Ask at least 12 people to play for 14 days. With 10 people and 7 days, luck
alone gives a gap above 5 in about one of three tries.

## Generated files

- `store/pictures` and the iOS icon: `cd app && flutter test test/store_pictures.dart`
- `app/lib/data/database.g.dart`: `cd app && dart run build_runner build`
- `app/assets/sounds`: `cd app && dart run tool/make_sounds.dart`
- `daily_v2.txt`: `cd packages/brain_engine && dart run tool/save_daily_questions.dart`.
  Only for new rules.
