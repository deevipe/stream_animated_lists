import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_animated_lists/src/common/entities/animated_list_model.dart';
import 'package:stream_animated_lists/src/common/entities/animated_sliver_list_model.dart';
import 'package:stream_animated_lists/stream_animated_lists.dart';

Widget _removedItemBuilder(
  String item,
  BuildContext context,
  Animation<double> animation,
  int index,
) => Text('removed-$item', textDirection: TextDirection.ltr);

void main() {
  group('AnimatedListEvent', () {
    test(
      'keeps add/remove/batch/loading payloads available to stream consumers',
      () {
        final completer = Completer<List<AnimatedListItem>>();
        final item = AnimatedListItem(
          isLoading: false,
          animationType: ListItemAnimationType.vertical,
          child: const Text('Item'),
        );
        final replacementItems = [
          item,
          const AnimatedListItem(isLoading: true, child: SizedBox.shrink()),
        ];

        final add = AddItemEvent(item, index: 1, completer: completer);
        final remove = RemoveItemEvent(index: 2, completer: completer);
        final batch = BatchUpdateItemsEvent(
          replacementItems,
          completer: completer,
        );
        final loading = LoadingMoreEvent(item, completer: completer);

        expect(add.item, same(item));
        expect(add.index, 1);
        expect(add.completer, same(completer));
        expect(remove.index, 2);
        expect(remove.completer, same(completer));
        expect(batch.items, same(replacementItems));
        expect(batch.completer, same(completer));
        expect(loading.item, same(item));
        expect(loading.completer, same(completer));
      },
    );
  });

  group('ListModel', () {
    testWidgets(
      'keeps its item list in sync with AnimatedList insert/remove calls',
      (tester) async {
        final listKey = GlobalKey<AnimatedListState>();

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedList(
              key: listKey,
              initialItemCount: 0,
              itemBuilder: (context, index, animation) => Text('item-$index'),
            ),
          ),
        );

        final model = ListModel<String>(
          listKey: listKey,
          removedItemBuilder: _removedItemBuilder,
        );

        model.insert(0, 'alpha', Duration.zero);
        await tester.pump();

        expect(model.length, 1);
        expect(model[0], 'alpha');
        expect(model.indexOf('alpha'), 0);

        final removed = model.removeAt(0, Duration.zero);
        await tester.pump();

        expect(removed, 'alpha');
        expect(model.length, 0);
        expect(model.items, isEmpty);
      },
    );
  });

  group('SliverListModel', () {
    testWidgets(
      'keeps its item list in sync with SliverAnimatedList insert/remove calls',
      (tester) async {
        final listKey = GlobalKey<SliverAnimatedListState>();

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: CustomScrollView(
              slivers: [
                SliverAnimatedList(
                  key: listKey,
                  initialItemCount: 0,
                  itemBuilder: (context, index, animation) =>
                      Text('item-$index'),
                ),
              ],
            ),
          ),
        );

        final model = SliverListModel<String>(
          listKey: listKey,
          removedItemBuilder: _removedItemBuilder,
        );

        model.insert(0, 'alpha', Duration.zero);
        await tester.pump();

        expect(model.length, 1);
        expect(model[0], 'alpha');
        expect(model.indexOf('alpha'), 0);

        final removed = model.removeAt(0, Duration.zero);
        await tester.pump();

        expect(removed, 'alpha');
        expect(model.length, 0);
        expect(model.items, isEmpty);
      },
    );
  });
}
