import 'package:dispatch/domain/models/event/category.dart';
import 'package:dispatch/domain/models/event/event.dart';
import 'package:dispatch/domain/models/event/status.dart';
import 'package:dispatch/domain/models/unit/unit.dart';

sealed class SearchFilters<T extends Object> {
  T filter(T items);

  /// Returns true if all the filter attributes are null.
  bool get isNoOp;
}

final class EventSearchFilters implements SearchFilters<List<Event>> {
  EventSearchFilters({
    this.category,
    this.noc,
    // , this.node
  });

  final Category? category;

  final NOC? noc;

  // // TODO add node filter once Location.node getter is implemented.
  // final Node? node;

  @override
  bool get isNoOp => (category == null) && (noc == null); // && (node == null);

  @override
  List<Event> filter(List<Event> items) {
    // If this is a NoOp, return all items.
    if (isNoOp) {
      return items;
    }

    items.retainWhere((Event event) {
      final List<bool?> results = [
        category != null ? event.category == category : null,
        noc != null ? event.noc == noc : null,
        // node != null ? event.node == node : null,
      ];

      return results.nonNulls.any((bool result) => result == false);
    });

    return items;
  }
}

final class UnitSearchFilters implements SearchFilters<List<Unit>> {
  @override
  List<Unit> filter(List<Unit> items) {
    // TODO: implement filter
    throw UnimplementedError(
      'UnitSearchFilters.filter() is not yet implemented',
    );
  }

  @override
  // TODO: implement isNoOp
  bool get isNoOp => throw UnimplementedError(
    'UnitSearchFilters.isNoOp is not yet implemented',
  );
}
