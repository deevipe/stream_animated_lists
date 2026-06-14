# stream_animated_lists

Flutter package for driving `AnimatedList` and `SliverAnimatedList` from a
`Stream<AnimatedListEvent>`.

The package solves a common integration problem: app state usually changes in a
controller, bloc, cubit, Riverpod notifier, Redux thunk, or another state layer,
while Flutter's animated list APIs need imperative insert/remove calls on an
`AnimatedListState`. `stream_animated_lists` keeps the widget tree focused on
rendering and lets the state layer send list mutation events through a stream.

## What It Provides

- `AnimatedListWrapper` for regular `AnimatedList` UIs.
- `SliverAnimatedListWrapper` for sliver-based scroll views.
- `AnimatedListItem` wrapper for list children and per-item animation metadata.
- `AnimatedListEvent` event types:
  - `AddItemEvent`
  - `RemoveItemEvent`
  - `BatchUpdateItemsEvent`
  - `LoadingMoreEvent`
- Optional loading/shimmer widget support.
- Insert and remove animation type configuration.

## Install

Add the package to your app and import it:

```dart
import 'package:stream_animated_lists/stream_animated_lists.dart';
```

## Event Model

Create a stream controller in your state layer and add events when the list
should change:

```dart
final events = StreamController<AnimatedListEvent>();

events.add(
  AddItemEvent(
    AnimatedListItem(
      isLoading: false,
      child: ListTile(title: Text('New item')),
    ),
  ),
);

events.add(RemoveItemEvent(index: 0));

events.add(
  BatchUpdateItemsEvent([
    AnimatedListItem(
      isLoading: false,
      child: ListTile(title: Text('First')),
    ),
    AnimatedListItem(
      isLoading: false,
      child: ListTile(title: Text('Second')),
    ),
  ]),
);
```

Each event can optionally receive a `Completer<List<AnimatedListItem>>` when the
caller needs to observe the list state after the event is processed.

## AnimatedList Example

```dart
class InboxList extends StatefulWidget {
  const InboxList({super.key});

  @override
  State<InboxList> createState() => _InboxListState();
}

class _InboxListState extends State<InboxList> {
  final events = StreamController<AnimatedListEvent>();
  final items = <AnimatedListItem>[];

  @override
  void dispose() {
    events.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedListWrapper(
      eventStream: events.stream,
      items: items,
      initLoadingState: () {
        events.add(
          BatchUpdateItemsEvent(
            List.generate(
              5,
              (index) => AnimatedListItem(
                isLoading: false,
                child: ListTile(title: Text('Item $index')),
              ),
            ),
          ),
        );
      },
      animationType: ListItemAnimationType.vertical,
      removeAnimationType: ListItemAnimationType.ltr,
    );
  }
}
```

## SliverAnimatedList Example

Use `SliverAnimatedListWrapper` inside a `CustomScrollView` when the list is part
of a larger sliver layout:

```dart
CustomScrollView(
  slivers: [
    const SliverAppBar(title: Text('Feed')),
    SliverAnimatedListWrapper(
      eventStream: events.stream,
      items: items,
      initLoadingState: () {
        events.add(LoadingMoreEvent(loadingItem));
      },
      animationType: ListItemAnimationType.rtl,
      removeAnimationType: ListItemAnimationType.ltr,
    ),
  ],
);
```

## API Notes

`AnimatedListWrapper` and `SliverAnimatedListWrapper` listen to the provided
event stream and translate events into animated insert/remove operations.
`AnimatedListItem` carries the child widget plus item-level flags such as
`isLoading`, `isInserting`, and optional `animationType`.

Use `BatchUpdateItemsEvent` when replacing or extending the current list from a
new state snapshot. Use `AddItemEvent` and `RemoveItemEvent` for focused
single-item mutations. Use `LoadingMoreEvent` for appending a loading placeholder
while the next page is fetched.

## Testing Status

The curated portfolio version includes package tests for the event model and
list behavior. Run them with:

```bash
flutter test
```

## License

MIT. See [LICENSE](LICENSE).
