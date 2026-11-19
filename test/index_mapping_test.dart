import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indexed_list_view/indexed_list_view.dart';

class _UnusedContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError('$invocation');
}

void main() {
  test('both delegates preserve logical indices when the origin crosses zero', () {
    final controller = IndexedScrollController(initialIndex: 3);
    final seen = <int>[];
    final list = IndexedListView.builder(
        controller: controller,
        itemBuilder: (_, index) {
          seen.add(index);
          return const SizedBox();
        });
    for (final origin in [3, -4, 0]) {
      if (origin != controller.originIndex)
        controller.jumpToIndexAndOffset(index: origin, offset: 12);
      (list.positiveChildrenDelegate as SliverChildBuilderDelegate)
          .builder(_UnusedContext(), 0);
      (list.negativeChildrenDelegate as SliverChildBuilderDelegate)
          .builder(_UnusedContext(), 0);
      expect(seen.sublist(seen.length - 2), [origin, origin - 1]);
    }
    expect(controller.initialScrollOffset, 12);
    controller.dispose();
  });

  test('separators keep the logical item index on either side of zero', () {
    final controller = IndexedScrollController();
    final seen = <String>[];
    final list = IndexedListView.separated(
      controller: controller,
      itemBuilder: (_, index) {
        seen.add('item:$index');
        return const SizedBox();
      },
      separatorBuilder: (_, index) {
        seen.add('separator:$index');
        return const SizedBox();
      },
    );
    for (var index = 0; index < 4; index++) {
      (list.positiveChildrenDelegate as SliverChildBuilderDelegate)
          .builder(_UnusedContext(), index);
      (list.negativeChildrenDelegate as SliverChildBuilderDelegate)
          .builder(_UnusedContext(), index);
    }
    expect(seen, [
      'item:0',
      'separator:0',
      'separator:0',
      'item:-1',
      'item:1',
      'separator:-1',
      'separator:1',
      'item:-2'
    ]);
    controller.dispose();
  });
}
