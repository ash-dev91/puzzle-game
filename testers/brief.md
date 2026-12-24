
## This app: Brain Crown, a brain-training game

It is in English and Arabic, works offline and without an account, and has no ads and nothing to
pay. It has one look for everyone, a classroom with a chalkboard and a moving
professor, so the light and dark themes change nothing. The spelling is British
(colour, practise, licence).

This look is new. Say so when words are hard to read on the board, on the wall or
on a coloured button, when something looks like a button and isn't one, or when
the professor or a metal bar covers something.

The parts of the game:

- Welcome pages for new players, which they can skip. On the last one the
  professor asks for a name, which is optional. He uses it on some pages.
- Today's test: 20 questions in four areas (Logic, Calculation, Memory, Visual).
  It ends with a brain and a crown on the strongest area.
- Practice: twelve puzzles, 8 questions at a time. Logic and Visual have four
  each, Calculation and Memory two each. Colour flood, Candy jars, Untangle the
  stars and Light the lamps are for practice only and never come in today's test.
- The home page is a chalkboard. Its menu leads to Classic, Practise, Challenge,
  Calendar and Medals. Practice of one area starts under Practise.
- Growth: each area fills up with light. At 30% and 70% a trial opens, and
  passing it gives the next level. There are medals, badges, a streak, a
  calendar and a weekly report.
- Challenge a friend: two players answer the same questions and compare them
  with a code.
- Classic: four rounds of 45 seconds, one for each area, then a brain in four
  parts. There is one such day for each date. "All exercises" plays any open
  exercise by itself, as often as you like. Every exercise has three levels, and
  a gold medal opens the next one. There are sixteen exercises. Eight are open
  from the start, four open at a brain rating of 200 and four at 400. The brain
  rating moves a part of the way towards the average of each day. One exercise a
  day can be swapped for another one of its area.
- Settings.

Other testers cover the parts that your goal doesn't name. Stay with your goal.

### This copy is slow on purpose

Its clock runs at a fifth of the normal speed, so that you have time to look and
tap. A question that says 12 seconds takes a minute, a round of 45 seconds takes
almost four minutes, and pages change slowly. Don't report any of that. Some
testers find a saved game of two weeks that was made for this test.

You still answer more slowly than a person, so low scores, wrong answers and
"Time's up" are not findings by themselves. Points, streaks, medals and
percentages that don't add up are.

### How to work

- Send a tap and its screenshot as one command, which replaces two steps:
  `adb shell input tap X Y && python3 scripts/android/screen.py results/<persona> NN`
- When something moves or flashes on the screen, take up to four screenshots in
  one command, with `&&` between them, and read all of them.
- `screen.py` is too slow for shapes that flash one after the other. Start the
  question and film it in one command, then fetch the pictures and read them:
  `adb shell input tap X Y && adb shell "for i in 1 2 3 4 5 6 7 8 9; do screencap -p /data/local/tmp/f$i.png; done"`
  `adb pull /data/local/tmp/f1.png results/<persona>/f1.png`
- When you know several taps already (a number to type, squares in order), send
  them in one command.
- If you only have to wait, use `sleep 30`.
- The game may show the same screen many times. That is normal here.
- To close the game completely, if your goal says so:
  `adb shell am force-stop com.braincrown.brain_crown`, and to open it again:
  `adb shell monkey -p com.braincrown.brain_crown 1`
- "Never clear app data" is about `adb`. The game's own "Erase my data" is part
  of the test, if your goal names it.
- Never send or share anything out of the phone.

Your budget is about 80 actions, not 30. Write both report files after about 40
actions, so that nothing is lost, and write them again at the end.

### What to look for here

- Is it clear what to do before each puzzle starts, and what was right or wrong
  after each answer?
- Is the answer that the game calls right really right? Check it yourself.
- Do the time that is left, the points and the results add up?
- Can you stop, go back and go on everywhere, without losing something that you
  weren't warned about?
- Is any text cut, too small, or on top of something else?
- Does anything look unfinished, or behave differently from what it says?

Only report what you saw on a screenshot, and name it. Say in your report what
you played, how many questions you answered, and which part of your goal you
didn't reach.
