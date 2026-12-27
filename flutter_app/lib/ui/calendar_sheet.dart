import 'dart:async';

import 'package:flutter/material.dart';

import '../storage/game_record.dart';
import '../storage/game_store.dart';
import '../sudoku_engine.dart';
import 'labels.dart';

typedef DailyChoice = ({String day, String level});

class CalendarSheet extends StatefulWidget {
  const CalendarSheet({
    required this.store,
    required this.labels,
    required this.initialLevel,
    required this.now,
    this.initialDay,
    super.key,
  });
  final GameStore store;
  final Labels labels;
  final String initialLevel;
  final String? initialDay;
  final DateTime Function() now;

  @override
  State<CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<CalendarSheet> {
  late String level;
  late DateTime month;
  late String today;
  late Future<List<GameSummary>> results;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    today = civilDate(widget.now());
    level = widget.initialLevel;
    final date = DateTime.parse(widget.initialDay ?? today);
    month = DateTime.utc(date.year, date.month);
    _readMonth();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final day = civilDate(widget.now());
      if (day != today) setState(() => today = day);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _readMonth() {
    results = widget.store.month(civilDate(month).substring(0, 7), level);
  }

  void _move(int delta) => setState(() {
    month = DateTime.utc(month.year, month.month + delta);
    _readMonth();
  });

  void _select(String day) {
    if (day.compareTo(civilDate(widget.now())) <= 0) {
      Navigator.pop(context, (day: day, level: level));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.labels;
    final colors = Theme.of(context).colorScheme;
    final next = DateTime.utc(month.year, month.month + 1);
    final length = DateTime.utc(month.year, month.month + 1, 0).day;
    final offset = month.weekday % 7;
    final heading = t.zh
        ? '${month.year} 年 ${month.month} 月'
        : MaterialLocalizations.of(context).formatMonthYear(month);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.daily,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                key: const Key('play-today'),
                onPressed: () => _select(today),
                icon: const Icon(Icons.today_rounded),
                label: Text(t.today),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final key in levels)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: ChoiceChip(
                      label: FittedBox(child: Text(t.level(key))),
                      showCheckmark: false,
                      labelPadding: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      selected: level == key,
                      onSelected: (_) => setState(() {
                        level = key;
                        _readMonth();
                      }),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            t.technique(level),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: t('Previous month', '上個月'),
                onPressed: month.year == 1 && month.month == 1
                    ? null
                    : () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    heading,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: t('Next month', '下個月'),
                onPressed: civilDate(next).compareTo(today) <= 0
                    ? () => _move(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final label in (t.zh ? '日一二三四五六' : 'SMTWTFS').split(''))
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          FutureBuilder<List<GameSummary>>(
            future: results,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(t.loadError);
              final days = {
                for (final s in snapshot.data ?? <GameSummary>[])
                  s.day: s.status,
              };
              return GridView.builder(
                shrinkWrap: true,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: length + offset,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 3,
                  crossAxisSpacing: 3,
                  mainAxisExtent: 48,
                ),
                itemBuilder: (context, i) {
                  if (i < offset) return const SizedBox.shrink();
                  final n = i - offset + 1;
                  final day = civilDate(
                    DateTime.utc(month.year, month.month, n),
                  );
                  final status =
                      snapshot.connectionState == ConnectionState.done
                      ? days[day]
                      : null;
                  final enabled = day.compareTo(today) <= 0;
                  final isToday = day == today;
                  return Semantics(
                    label: '$day ${status == null ? '' : t.status(status)}',
                    button: true,
                    enabled: enabled,
                    child: Material(
                      color: isToday
                          ? colors.primary
                          : status == null
                          ? Colors.transparent
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        key: ValueKey('day-$day'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: enabled ? () => _select(day) : null,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '$n',
                                  style: TextStyle(
                                    fontWeight: isToday
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isToday
                                        ? colors.onPrimary
                                        : enabled
                                        ? colors.onSurface
                                        : colors.onSurface.withValues(
                                            alpha: .28,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            if (status != null)
                              Icon(
                                statusIcon(status),
                                size: 13,
                                color: isToday
                                    ? colors.onPrimary
                                    : colors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final status in GameStatus.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon(status), color: colors.primary, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      t.status(status),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData statusIcon(GameStatus status) => switch (status) {
  GameStatus.playing => Icons.timelapse_rounded,
  GameStatus.completed => Icons.check_circle_rounded,
  GameStatus.revealed => Icons.visibility_outlined,
};
