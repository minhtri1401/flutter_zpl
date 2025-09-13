extension SwappableList<T> on List<T> {
  List<T> onSwap(int oldIndex, int newIndex) {
    final temp = this[oldIndex];
    this[oldIndex] = this[newIndex];
    this[newIndex] = temp;
    return this;
  }
}
