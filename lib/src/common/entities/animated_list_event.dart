import 'dart:async';

import 'package:stream_animated_lists/stream_animated_lists.dart';

abstract class AnimatedListEvent {
  final Completer<List<AnimatedListItem>>? completer;
  AnimatedListEvent({this.completer});
}

class LoadingMoreEvent extends AnimatedListEvent {
  final AnimatedListItem item;

  LoadingMoreEvent(this.item, {super.completer});
}

class RemoveItemEvent extends AnimatedListEvent {
  final int index;

  RemoveItemEvent({required this.index, super.completer});
}

class AddItemEvent extends AnimatedListEvent {
  final AnimatedListItem item;
  final int? index;

  AddItemEvent(this.item, {this.index, super.completer});
}

class BatchUpdateItemsEvent extends AnimatedListEvent {
  final List<AnimatedListItem> items;

  BatchUpdateItemsEvent(this.items, {super.completer});
}
