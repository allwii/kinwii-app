import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/kinwii_card.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/journal_repository.dart';
import '../../l10n/l10n.dart';

/// Filter used as a provider key. Kinds are a sorted comma-joined string so
/// equal filters compare equal (Sets compare by identity).
typedef _Filter = ({String query, String kinds, int? goalId});

Set<EntryKind> _kindsOf(String s) =>
    s.isEmpty ? {} : s.split(',').map((n) => EntryKind.values.byName(n)).toSet();

final _timelineProvider = StreamProvider.autoDispose.family<List<JournalDay>, _Filter>(
  (ref, f) => ref
      .watch(journalRepoProvider)
      .watchTimeline(query: f.query, kinds: _kindsOf(f.kinds), goalId: f.goalId),
);

final _reviewedWeeksProvider =
    StreamProvider<List<Week>>((ref) => ref.watch(weekRepoProvider).watchReviewedWeeks());

/// Everything you've written: daily pages, entries and weekly reviews,
/// searchable and filterable.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _search = TextEditingController();
  String _query = '';
  final Set<EntryKind> _kinds = {};
  int? _goalId;
  bool _weekly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(activeGoalsProvider).valueOrNull ?? [];
    final filter = (
      query: _query,
      kinds: (_kinds.map((k) => k.name).toList()..sort()).join(','),
      goalId: _goalId,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverList.list(
                children: [
                  Text(context.l10n.journalTitle, style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: context.l10n.journalSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() {
                                _search.clear();
                                _query = '';
                              }),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final k in EntryKind.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: KindChip(
                              k,
                              selected: _kinds.contains(k),
                              onTap: () => setState(() {
                                _weekly = false;
                                _kinds.contains(k) ? _kinds.remove(k) : _kinds.add(k);
                              }),
                            ),
                          ),
                        ChoiceChip(
                          label: Text(context.l10n.journalWeeklyReviews),
                          selected: _weekly,
                          onSelected: (v) => setState(() {
                            _weekly = v;
                            if (v) _kinds.clear();
                          }),
                        ),
                      ],
                    ),
                  ),
                  if (goals.length > 1 && !_weekly) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final g in goals)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(g.title),
                                selected: _goalId == g.id,
                                onSelected: (v) => setState(() => _goalId = v ? g.id : null),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
            if (_weekly) _WeeklyList(query: _query) else _DayList(filter: filter),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}

class _DayList extends ConsumerWidget {
  const _DayList({required this.filter});
  final _Filter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(_timelineProvider(filter));
    final filtering = filter.query.isNotEmpty || filter.kinds.isNotEmpty || filter.goalId != null;
    return days.when(
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (e, _) => SliverToBoxAdapter(child: Text('$e')),
      data: (days) {
        if (days.isEmpty) {
          return SliverToBoxAdapter(
            child: EmptyState(
              message: filtering ? context.l10n.journalNothingMatches : context.l10n.journalEmpty,
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _DayCard(day: days[i], compact: filtering),
          ),
        );
      },
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.compact});
  final JournalDay day;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final intention = day.day?.intention;
    final freeWrite = day.day?.freeWrite;
    return KinwiiCard(
      onTap: () => context.push('/journal/day/${day.date}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child:
                    Text(Dates.longDayLabel(day.date), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              if (day.day?.reflectedAt != null)
                const Icon(Icons.edit_note, size: 18, color: AppColors.kiwi500),
            ],
          ),
          if (!compact && intention != null) ...[
            const SizedBox(height: 6),
            Text(context.l10n.journalQuoted(intention),
                style: const TextStyle(color: AppColors.contentSecondary, fontStyle: FontStyle.italic)),
          ],
          if (!compact && freeWrite != null) ...[
            const SizedBox(height: 8),
            Text(freeWrite,
                maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.5)),
          ],
          if (day.entries.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final e in day.entries.take(compact ? 20 : 4))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(e.kind.icon, size: 14, color: e.kind.color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(e.body,
                          maxLines: compact ? null : 2,
                          overflow: compact ? null : TextOverflow.ellipsis,
                          style: const TextStyle(height: 1.4)),
                    ),
                  ],
                ),
              ),
            if (!compact && day.entries.length > 4)
              Text(context.l10n.journalMoreEntries(day.entries.length - 4),
                  style: const TextStyle(fontSize: 12, color: AppColors.contentTertiary)),
          ],
        ],
      ),
    );
  }
}

class _WeeklyList extends ConsumerWidget {
  const _WeeklyList({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = query.trim().toLowerCase();
    final weeks = (ref.watch(_reviewedWeeksProvider).valueOrNull ?? [])
        .where((w) =>
            q.isEmpty ||
            [w.reviewText, w.intention, w.aiSummary]
                .whereType<String>()
                .any((t) => t.toLowerCase().contains(q)))
        .toList();
    if (weeks.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(message: context.l10n.journalWeeklyEmpty),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: weeks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final w = weeks[i];
          return KinwiiCard(
            onTap: () => context.push('/week/review?week=${w.weekStart}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.journalWeekOf(Dates.weekLabel(w.weekStart)),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (w.intention != null) ...[
                  const SizedBox(height: 6),
                  Text(context.l10n.journalQuoted(w.intention!),
                      style: const TextStyle(color: AppColors.contentSecondary, fontStyle: FontStyle.italic)),
                ],
                if (w.reviewText != null) ...[
                  const SizedBox(height: 8),
                  Text(w.reviewText!,
                      maxLines: 5, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.5)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
