import 'package:flutter/services.dart';

class Storage {
  final int _value;
  const Storage._internal(this._value);
  static const Storage DRAM = Storage._internal(0);
  static const Storage FLASH = Storage._internal(1);
  String getPath() {
    var path = 'F:';
    switch (_value) {
      case 0:
        path = 'R:';
        break;
      case 1:
        path = 'E:';
    }
    return path;
  }
}

class CreateFont {
  late int totalBytes;
  Future<ByteData> _loadFontFile(String path) async {
    return await rootBundle.load(path);
  }

  Future<String> getFontData(String path) async {
    ByteData byteData = await _loadFontFile(path);
    totalBytes = byteData.lengthInBytes;
    var buffer = byteData.buffer;
    var listString =
        buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
    return await _getHexData(listString);
  }

  Future<String> _getHexData(Uint8List lst) async {
    return lst
        .map((e) => e.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join();
  }
}
