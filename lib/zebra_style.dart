// Left, Right, Center, Justify

import 'convert_to_utf.dart';

import 'create_font.dart';

enum AlignZpl { L, R, C, J }

enum Orientation { N, R, I, B }

enum PostPrintModel { T, R, A, C, D, F, K }

enum ErrorCorrection { H, Q, M, L }

enum ModeCheck { Y, N }

class FontStyleDefault {
  const FontStyleDefault(this.fontName, this.height, this.width);
  final String fontName;
  final int height;
  final int width;

  String get script => '^CF$fontName,$height';

  FontStyleDefault copyWith({
    String? mFontName,
    int? mHeight,
    int? mWidth,
  }) =>
      FontStyleDefault(
          mFontName ?? fontName, mHeight ?? height, mWidth ?? width);
}

class FontStyle {
  const FontStyle(this.fontName, this.height, this.width);
  final String fontName;
  final int height;
  final int width;
  String get script => '^A${fontName}N,$height,$width';
  FontStyle copyWith({
    String? mFontName,
    int? mHeight,
    int? mWidth,
  }) =>
      FontStyle(mFontName ?? fontName, mHeight ?? height, mWidth ?? width);
}

class Data {
  Data(this.data);
  final String data;
  String get scriptUtf8Data => '^FH^FD${data.toUft8()}';
  String get scriptData => '^FD$data';
}

class Field {
  Field(this.command, this.xPos, this.yPos);
  String command;
  final int xPos;
  final int yPos;
  String get script => '''^FO$xPos,$yPos$command^FS\n''';
}

class ZplColumn {
  ZplColumn(
    this.text, {
    this.width = 2,
    this.yPos = 0,
    this.fontStyle = const FontStyle('0', 14, 14),
    this.align = AlignZpl.L,
  }) {
    if (width < 1 || width > 12) {
      throw Exception('Column width must be between 1..12');
    }
  }
  AlignZpl align;
  String text;
  int width;
  int yPos;
  FontStyle? fontStyle;

  String getTextFieldCol(int xPos, int colWidth) {
    var textField = TextField(text,
        maxWidth: width * colWidth, maxHeight: fontStyle?.height ?? 0);
    var command = Text(textField.script, fontStyle: fontStyle);
    var field = Field(command.script, xPos, yPos);
    return field.script;
  }

  String getTextBlockCol(int xPos, int colWidth) {
    var textBlock = TextBlock(text, maxWidth: width * colWidth, align: align);
    var command = Text(textBlock.script, fontStyle: fontStyle);
    var field = Field(command.script, xPos, yPos);
    return field.script;
  }
}

// For position text in a given block
class TextBlock extends Data {
  TextBlock(this.blockText,
      {this.maxWidth = 576,
      this.maxLine = 1,
      this.lineSpacing = 0,
      this.align = AlignZpl.L,
      this.hangingIndent = 0})
      : super(align == AlignZpl.C ? '$blockText\\&' : blockText);
  final String blockText;
  AlignZpl align;
  int maxWidth;
  int maxLine;
  int lineSpacing;
  int hangingIndent;
  String get script =>
      '^FB$maxWidth,$maxLine,$lineSpacing,${align.name},$hangingIndent,$scriptUtf8Data';
}

// This class used for truncate text
class TextField extends Data {
  TextField(
    this.blockText, {
    this.align = Orientation.N,
    this.maxWidth = 1,
    this.maxHeight = 1,
  }) : super(blockText);
  final String blockText;
  Orientation align;
  int maxWidth;
  int maxHeight;
  String get script => '^TB${align.name},$maxWidth,$maxHeight,$scriptUtf8Data';
  int get height => maxHeight;
}

// [Text] can be TextField, TextBlock, Data
class Text {
  Text(this.textScript, {this.fontStyle, this.fontStyleDefault});
  final String textScript;
  FontStyle? fontStyle;
  FontStyleDefault? fontStyleDefault;
  String get script =>
      '${fontStyle?.script ?? ''}${fontStyleDefault?.script ?? ''}$textScript';
}

class QRCode extends Data {
  QRCode(this.text,
      {this.errorCorrection = ErrorCorrection.Q,
      this.model = 2,
      this.magnification = 5,
      this.mask = 7})
      : super('H,$text');
  final String text;
  Orientation orientation = Orientation.N;
  int model;
  int magnification;
  ErrorCorrection errorCorrection;
  int mask;
  String get script =>
      '^BQ${orientation.name},$model,$magnification,${errorCorrection.name},$mask,$scriptUtf8Data';
}

class BarCodeCode39 extends Data {
  BarCodeCode39(this.text,
      {this.orientation = Orientation.N,
      this.mode43 = ModeCheck.N,
      this.barCodeHeight = 100,
      this.printInterpretationLine = ModeCheck.Y,
      this.interpretationLineAboveCode = ModeCheck.N})
      : super(text);
  final String text;
  Orientation orientation;
  ModeCheck mode43;
  int barCodeHeight;
  ModeCheck printInterpretationLine;
  ModeCheck interpretationLineAboveCode;
  String get script =>
      '^BY3,3,10^B3${orientation.name},${mode43.name},$barCodeHeight,${printInterpretationLine.name},${interpretationLineAboveCode.name},$scriptData';
}

class BarCodeEAN13 extends Data {
  BarCodeEAN13(this.text,
      {this.orientation = Orientation.N,
      this.barCodeHeight = 100,
      this.printInterpretationLine = ModeCheck.Y,
      this.interpretationLineAboveCode = ModeCheck.N})
      : super(text) {
    if (text.isEmpty || text.length > 12) {
      throw Exception('Field data (^FD) is limited to exactly 12 characters');
    }
  }

  final String text;
  Orientation orientation;
  int barCodeHeight;
  ModeCheck printInterpretationLine;
  ModeCheck interpretationLineAboveCode;
  String get script =>
      '^BE${orientation.name},$barCodeHeight,${printInterpretationLine.name},${interpretationLineAboveCode.name},$scriptData';
}

class CustomFont {
  CustomFont(this.fontName, this.path, {this.storage = Storage.FLASH});
  final String fontName;
  final String path;
  Storage storage;
  Future<String> script() async {
    var font = CreateFont();
    var fontData = await font.getFontData(path);
    var totalBytes = font.totalBytes;
    return fontName.isNotEmpty
        ? '~DU${storage.getPath()}$fontName,$totalBytes,$fontData\n'
        : '';
  }
}
