class PaperSize {
  const PaperSize._internal(this._value);
  final int _value;
  static const inches2dot84 = PaperSize._internal(1);
  static const inches4 = PaperSize._internal(2);
  int get width => _getWidth();

  int _getWidth() {
    var width = 576;
    switch (_value) {
      case 1:
        width = 576;
        break;
      case 2:
        width = 700;
        break;
    }
    return width;
  }
}
