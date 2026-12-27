import 'package:flutter/material.dart';

import '../storage/game_record.dart';
import '../storage/game_store.dart';
import '../sudoku_engine.dart';
import 'calendar_sheet.dart';
import 'labels.dart';

class LibrarySheet extends StatefulWidget {
  const LibrarySheet({required this.store, required this.labels, super.key});
  final GameStore store;
  final Labels labels;

  @override
  State<LibrarySheet> createState() => _LibrarySheetState();
}

class _LibrarySheetState extends State<LibrarySheet> {
  Shelf shelf = Shelf.recent;
  int offset = 0;
  late Future<List<GameSummary>> result;
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    result = widget.store.page(shelf, lookAhead: true);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _load(Shelf next, int start) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      shelf = next;
      offset = start;
      result = widget.store.page(shelf, offset: offset, lookAhead: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.labels;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.library,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                tooltip: t.cancel,
              ),
            ],
          ),
          Wrap(
            spacing: 5,
            children: [
              for (final key in Shelf.values)
                ChoiceChip(
                  key: ValueKey('shelf-${key.name}'),
                  label: Text(t.shelf(key)),
                  selected: shelf == key,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  onSelected: (_) => _load(key, 0),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<GameSummary>>(
              future: result,
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text(t.loadError));
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                final hasNext = items.length > GameStore.pageSize;
                return Column(
                  children: [
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Text(t('No puzzles here yet.', '目前沒有題目。')),
                            )
                          : ListView.separated(
                              controller: scroll,
                              itemCount: hasNext
                                  ? GameStore.pageSize
                                  : items.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final game = items[i];
                                final date =
                                    DateTime.fromMillisecondsSinceEpoch(
                                      game.updated,
                                    );
                                final title = game.kind == GameKind.daily
                                    ? game.day!
                                    : t.kind(game.kind);
                                final sub = game.day ?? civilDate(date);
                                final level = game.level == 'custom'
                                    ? ''
                                    : ' · ${t.level(game.level)}';
                                return ListTile(
                                  key: ValueKey(game.id),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  leading: Icon(
                                    statusIcon(game.status),
                                    color: colors.primary,
                                  ),
                                  title: Text(
                                    '$title$level',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${t.status(game.status)} · ${elapsedLabel(game.seconds)}${game.kind == GameKind.daily ? '' : ' · $sub'}',
                                  ),
                                  trailing: Icon(
                                    game.favorite
                                        ? Icons.favorite_rounded
                                        : Icons.chevron_right,
                                    color: game.favorite
                                        ? colors.primary
                                        : colors.outline,
                                  ),
                                  onTap: () => Navigator.pop(context, game.id),
                                );
                              },
                            ),
                    ),
                    if (offset > 0 || hasNext)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: t('Previous page', '上一頁'),
                            onPressed: offset > 0
                                ? () =>
                                      _load(shelf, offset - GameStore.pageSize)
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('${offset ~/ GameStore.pageSize + 1}'),
                          IconButton(
                            tooltip: t('Next page', '下一頁'),
                            onPressed: hasNext
                                ? () =>
                                      _load(shelf, offset + GameStore.pageSize)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
