import 'package:brain_crown/drawing/number_grid.dart';
import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/game_tester.dart';

const _path = PathQuestion(
  step: 7,
  limitMs: 30000,
  columns: 3,
  numbers: [1, 2, 3, 4, 5, 6, 7, 8, 9],
  anyDirection: true,
  target: 25,
  answer: [0, 1, 4, 7, 8],
);

const _picture = PictureQuestion(
  step: 8,
  limitMs: 30000,
  scene: Scene.fish,
  columns: 3,
  start: [1, 0, 2, 3, 5, 4, 6, 7, 8],
  neighboursOnly: true,
  leastSwaps: 2,
  swaps: 4,
);

void main() {
  /// Shows [question], and gives the list that its outcome is added to.
  Future<List<Outcome>> ask(WidgetTester tester, Question question) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final app = await openApp(tester, database, clock: DateTime.now);
    final outcomes = <Outcome>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          theme: buildTheme(),
          home: QuestionView(
            state: GameState(
              stage: GameStage.playing,
              question: question,
              number: 1,
              count: 5,
            ),
            onAnswer: outcomes.add,
            onDone: () {},
            onInterrupted: () {},
            onQuit: () {},
          ),
        ),
      ),
    );
    return outcomes;
  }

  Offset middle(WidgetTester tester, Type grid, int place) {
    final box = tester.getRect(find.byType(grid));
    return box.topLeft +
        Offset(
          (place % 3 + 0.5) * box.width / 3,
          (place ~/ 3 + 0.5) * box.height / 3,
        );
  }

  /// Drags a finger over the middle of each place, in small moves.
  Future<TestGesture> drag(
    WidgetTester tester,
    Type grid,
    List<int> places,
  ) async {
    final finger = await tester.startGesture(
      middle(tester, grid, places.first),
    );
    for (var i = 1; i < places.length; i++) {
      final from = middle(tester, grid, places[i - 1]);
      final to = middle(tester, grid, places[i]);
      for (var part = 1; part <= 10; part++) {
        await finger.moveTo(Offset.lerp(from, to, part / 10)!);
      }
      await tester.pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  List<int> pathOn(WidgetTester tester) =>
      tester.widget<NumberGrid>(find.byType(NumberGrid)).path;

  List<int> piecesOn(WidgetTester tester) =>
      tester.widget<PicturePieces>(find.byType(PicturePieces)).pieces;

  testWidgets('a path can be dragged, and dragged back', (tester) async {
    final outcomes = await ask(tester, _path);
    final finger = await drag(tester, NumberGrid, [0, 1, 2, 5]);
    expect(pathOn(tester), [0, 1, 2, 5]);
    for (final place in [2, 1, 4, 7]) {
      await finger.moveTo(middle(tester, NumberGrid, place));
      await tester.pump();
    }
    expect(pathOn(tester), [0, 1, 4, 7]);
    expect(outcomes, isEmpty);
    await finger.moveTo(middle(tester, NumberGrid, 8));
    await finger.up();
    await tester.pump();
    expect(outcomes.single.right, isTrue);
    expect(outcomes.single.puzzle, Puzzle.path);
  });

  testWidgets('a path never jumps, and the wrong sum is wrong', (tester) async {
    final outcomes = await ask(tester, _path);
    for (final place in [4, 8, 0, 3, 5]) {
      await tester.tapAt(middle(tester, NumberGrid, place));
      await tester.pump();
    }
    expect(pathOn(tester), [0, 3]);
    for (final place in [6, 7, 8]) {
      await tester.tapAt(middle(tester, NumberGrid, place));
      await tester.pump();
    }
    expect(outcomes.single.right, isFalse);
    expect(pathOn(tester), _path.answer);
  });

  testWidgets('pieces swap by taps or by dragging', (tester) async {
    final outcomes = await ask(tester, _picture);
    for (final place in [0, 1]) {
      await tester.tapAt(middle(tester, PicturePieces, place));
      await tester.pump();
    }
    expect(piecesOn(tester), [0, 1, 2, 3, 5, 4, 6, 7, 8]);
    expect(find.text('3'), findsOneWidget);
    final finger = await drag(tester, PicturePieces, [5, 4]);
    await finger.up();
    await tester.pump();
    expect(piecesOn(tester), [0, 1, 2, 3, 4, 5, 6, 7, 8]);
    expect(outcomes.single.right, isTrue);
  });

  testWidgets('a tap that slips a little is still a tap', (tester) async {
    await ask(tester, _picture);
    for (final place in [0, 1]) {
      final finger = await tester.startGesture(
        middle(tester, PicturePieces, place) - const Offset(20, 20),
      );
      await finger.moveBy(const Offset(20, 20));
      await finger.moveBy(const Offset(20, 20));
      await finger.up();
      await tester.pump();
    }
    expect(piecesOn(tester), [0, 1, 2, 3, 5, 4, 6, 7, 8]);
  });

  testWidgets('pieces far apart don’t swap when only neighbours may', (
    tester,
  ) async {
    final outcomes = await ask(tester, _picture);
    final finger = await drag(tester, PicturePieces, [0, 4]);
    await finger.up();
    await tester.pump();
    expect(piecesOn(tester), _picture.start);
    // Taps move the choice to the second piece instead.
    for (final place in [0, 8]) {
      await tester.tapAt(middle(tester, PicturePieces, place));
      await tester.pump();
    }
    expect(piecesOn(tester), _picture.start);
    expect(
      tester.widget<PicturePieces>(find.byType(PicturePieces)).selected,
      8,
    );
    expect(find.text('4'), findsOneWidget);
    expect(outcomes, isEmpty);
  });

  testWidgets('running out of swaps is wrong, and shows the picture', (
    tester,
  ) async {
    final outcomes = await ask(tester, _picture);
    await giveAnswer(tester, _picture, right: false);
    expect(outcomes.single.right, isFalse);
    expect(piecesOn(tester), [0, 1, 2, 3, 4, 5, 6, 7, 8]);
  });

  testWidgets('a number with a zero in it can be typed', (tester) async {
    const question = NumberQuestion(
      step: 9,
      limitMs: 10000,
      digits: '40720',
      backwards: true,
      readMs: 3000,
    );
    final outcomes = await ask(tester, question);
    expect(find.textContaining('407 20', findRichText: true), findsOneWidget);
    // The keys do nothing while the number shows.
    await tester.tap(answerKey('5'));
    await giveAnswer(tester, question);
    expect(outcomes.single.right, isTrue);
  });

  testWidgets('the light fades from stop to stop with less motion', (
    tester,
  ) async {
    final question =
        makeQuestion(Puzzle.spotlight, 5, 'test') as SpotlightQuestion;
    final shownMs = ValueNotifier(0);
    addTearDown(shownMs.dispose);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 200,
            child: RepaintBoundary(
              key: key,
              child: SpotlightView(
                question: question,
                shownMs: shownMs,
                lessMotion: true,
                isLit: false,
              ),
            ),
          ),
        ),
      ),
    );

    /// How bright the middle of the first stop is.
    Future<int> brightness(int ms) async {
      shownMs.value = ms;
      await tester.pump();
      final view =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final (x, y) = question.stops.first;
      return (await tester.runAsync(() async {
        final image = await view.toImage();
        final bytes = await image.toByteData();
        // Just inside the edge of the light, away from the object's middle.
        final rows = [
          for (var dx = -question.radius + 2; dx < question.radius - 2; dx++)
            bytes!.getUint8(
              4 * ((y * 2) * image.width + ((x + dx) * 2).clamp(0, 199)),
            ),
        ];
        return rows.reduce((a, b) => a > b ? a : b);
      }))!;
    }

    expect(await brightness(0), lessThan(40));
    expect(await brightness(question.paceMs ~/ 2), greaterThan(200));
    expect(await brightness(question.paceMs - 1), lessThan(40));
  });

  test('every hidden object has its own drawing and name', () {
    final icons = {for (final one in HiddenObject.values) one.icon.codePoint};
    final names = {for (final one in HiddenObject.values) one.title};
    expect(icons, hasLength(HiddenObject.values.length));
    expect(names, hasLength(HiddenObject.values.length));
  });
}
