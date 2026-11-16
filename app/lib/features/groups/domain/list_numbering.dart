/// List-number helpers. Students are numbered 1..n with no gaps; the number
/// is their position in the list.
abstract final class ListNumbering {
  /// Moves the item at [oldIndex] so it ends up at [newIndex] (the
  /// `ReorderableListView.onReorderItem` convention: the final position).
  static List<T> reorder<T>(List<T> items, int oldIndex, int newIndex) {
    final result = [...items];
    final item = result.removeAt(oldIndex);
    result.insert(newIndex, item);
    return result;
  }

  /// The list number for position [index] (0-based).
  static int numberAt(int index) => index + 1;
}
