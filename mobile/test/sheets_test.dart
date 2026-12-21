import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinwii/data/database.dart';
import 'package:kinwii/data/providers.dart';
import 'package:kinwii/data/repositories/routine_repository.dart';
import 'package:kinwii/data/repositories/task_repository.dart';
import 'package:kinwii/features/journal/entry_widgets.dart';
import 'package:kinwii/features/routines/routine_widgets.dart';
import 'package:kinwii/features/tasks/task_widgets.dart';
import 'package:kinwii/l10n/l10n.dart';

/// The add/edit sheets, driven the way a person uses them.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  setUp(() => db = AppDatabase.memory());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(
      WidgetTester tester, void Function(BuildContext context, WidgetRef ref) onOpen) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) =>
                TextButton(onPressed: () => onOpen(context, ref), child: const Text('open')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await tester.runAsync(() => db.close());
  }

  testWidgets('editing only a task title saves it', (tester) async {
    final repo = TaskRepository(db);
    final task = (await tester.runAsync(() async {
      final id = await repo.add(title: 'Old title');
      return repo.byId(id);
    }))!;
    await open(tester, (context, ref) => showTaskSheet(context, ref, task: task));
    await tester.enterText(find.byType(TextField).first, 'New title');
    await tester.tap(find.text('Done'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Edit task'), findsNothing);
    expect((await tester.runAsync(() => repo.byId(task.id)))!.title, 'New title');
    await close(tester);
  });

  testWidgets('editing only a routine title saves it', (tester) async {
    final repo = RoutineRepository(db);
    final routine = (await tester.runAsync(() async {
      await repo.add(title: 'Old routine');
      return (await db.select(db.routines).get()).single;
    }))!;
    await open(tester, (context, ref) => showRoutineSheet(context, routine: routine));
    await tester.enterText(find.byType(TextField).first, 'New routine');
    await tester.tap(find.text('Done'));
    await settle(tester);

    expect(tester.takeException(), isNull);
    final saved = await tester.runAsync(() => db.select(db.routines).get());
    expect(saved!.single.title, 'New routine');
    await close(tester);
  });

  testWidgets('adding a task from the keyboard closes the sheet', (tester) async {
    await open(tester, (context, ref) => showTaskSheet(context, ref));
    await tester.enterText(find.byType(TextField).first, 'Call the bank');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect(find.text('New task'), findsNothing);
    final saved = await tester.runAsync(() => db.select(db.tasks).get());
    expect(saved!.single.title, 'Call the bank');
    await close(tester);
  });

  testWidgets('a decision can be marked long term or rushed', (tester) async {
    final picks = <bool?>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: LongTermChoice(value: null, onChanged: picks.add)),
    ));
    await tester.tap(find.textContaining('ong term').last);
    await tester.tap(find.textContaining('ushed').last);
    expect(picks, [true, false]);
    await tester.runAsync(() => db.close());
  });
}
