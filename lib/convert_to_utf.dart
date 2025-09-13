import 'dart:convert';

extension ConvertStringToUft8 on String {
  String toUft8() {
    return _joinListHexToString(_concatListIntToHex(utf8.encode(this)));
  }

  List<String> _concatListIntToHex(List<int> ints) {
    return ints.map((e) => e.toRadixString(16)).toList();
  }

  String _joinListHexToString(List<String> hexs) {
    return '_${hexs.join('_')}_';
  }
}
