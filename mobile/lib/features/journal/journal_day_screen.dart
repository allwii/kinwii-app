import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import 'entry_widgets.dart';

/// A single day's journal page: intention, tasks, free write and entries.
class JournalDayScreen extends ConsumerWidget {
  const JournalDayScreen({super.key, required this.date});
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dayProvider(date)).valueOrNull;
    final entries = ref.watch(dayEntriesProvider(date)).valueOrNull ?? [];
    final tasks = ref.watch(dayTasksProvider(date)).valueOrNull ?? [];
    final done = tasks.where((t) => t.status == TaskStatus.done).toList();
    final notDone = tasks.where((t) => t.status != TaskStatus.done).toList();
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(Dates.dayLabel(date)),
        actions: [
          TextButton(
            onPressed: () => context.push('/reflect?date=$date'),
            child: Text(day?.reflectedAt == null ? l.journalReflect : l.journalEditReflection),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(Dates.longDayLabel(date), style: Theme.of(context).textTheme.headlineMedium),
          if (day?.intention != null) ...[
            const SizedBox(height: 12),
            Text(l.journalQuoted(day!.intention!),
                style: const TextStyle(
                    fontSize: 16, fontStyle: FontStyle.italic, color: AppColors.contentSecondary)),
          ],
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 24),
            SectionLabel(l.journalTasksDone(done.length)),
            for (final t in [...done, ...notDone])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      switch (t.status) {
                        TaskStatus.done => Icons.check_box,
                        TaskStatus.dropped => Icons.indeterminate_check_box_outlined,
                        TaskStatus.open => Icons.check_box_outline_blank,
                      },
                      size: 18,
                      color: t.status == TaskStatus.done ? AppColors.kiwi400 : AppColors.contentTertiary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t.status == TaskStatus.dropped && t.dropReason != null
                            ? l.journalTaskDropped(t.title, t.dropReason!)
                            : t.title,
                        style: TextStyle(
                          color: t.status == TaskStatus.done ? AppColors.content : AppColors.contentSecondary,
                          fontWeight: t.isFocus ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (day?.mood != null || day?.steady != null) ...[
            const SizedBox(height: 24),
            SectionLabel(l.journalMood),
            Text(
              [
                if (day!.mood != null) moodLabels(l)[day.mood! - 1],
                if (day.steady != null)
                  switch (day.steady!) {
                    Steadiness.yes => l.journalSteadyYes,
                    Steadiness.mostly => l.journalSteadyMostly,
                    Steadiness.no => l.journalSteadyNo,
                  },
              ].join(' · '),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            if (day.moodNote != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(day.moodNote!,
                    style: const TextStyle(color: AppColors.contentSecondary, height: 1.5)),
              ),
          ],
          if (day?.freeWrite != null) ...[
            const SizedBox(height: 24),
            SectionLabel(l.journalSectionJournal),
            SelectableText(day!.freeWrite!, style: const TextStyle(fontSize: 17, height: 1.65)),
          ],
          for (final kind in EntryKind.values)
            if (entries.any((e) => e.kind == kind)) ...[
              const SizedBox(height: 24),
              SectionLabel(kind.pluralLabel),
              for (final e in entries.where((e) => e.kind == kind))
                Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryCard(entry: e)),
            ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => showEntrySheet(context, date: date),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.journalAddEntry),
            ),
          ),
        ],
      ),
    );
  }
}
