import 'package:flutter/services.dart';
import 'package:zebra_print_utility/image_to_zpl.dart';
import 'package:zebra_print_utility/paper_size.dart';
import 'package:zebra_print_utility/zebra_style.dart';

class Generator {
  Generator({this.pageSize = PaperSize.inches2dot84});
  int spaceBetweenRow = 5;
  int curYPos = 0;
  String _rawScript = '';
  String get generatorScript => '^XA $_rawScript ^XZ';
  PaperSize pageSize;

  /// Print horizontal full width separator
  /// If [len] is null, then it will be defined according to the paper width
  hr({String ch = '_', int? len, int? height, int? width, int spaceAfter = 0}) {
    int n = len ?? 61;
    String ch1 = ch.length == 1 ? ch : ch[0];
    var text = Text(
        TextBlock(List.filled(n, ch1).join(), align: AlignZpl.C).script,
        fontStyleDefault: FontStyleDefault('b', height ?? 14, width ?? 14));
    var field = Field(text.script, 0, curYPos);
    _rawScript += field.script;
    curYPos += (text.fontStyle?.height ?? text.fontStyleDefault?.height ?? 0) +
        spaceBetweenRow +
        spaceAfter;
  }

  row(List<ZplColumn> cols, {bool isTextField = true, int padding = 0}) {
    var colWidth = (pageSize.width - padding) ~/ 12;
    var xpos = padding ~/ 2;
    var isSumInValid = cols.fold(
            0, (previousValue, element) => previousValue + element.width) !=
        12;
    if (isSumInValid) {
      throw Exception('Total columns width must be equal to 12');
    } else {
      for (int i = 0; i < cols.length; ++i) {
        _rawScript += isTextField
            ? cols[i].getTextFieldCol(xpos, colWidth)
            : cols[i].getTextBlockCol(xpos, colWidth);
        xpos += cols[i].width * colWidth;
      }
      var height = cols.first.fontStyle?.height ?? 0;
      curYPos += height + spaceBetweenRow;
    }
  }

  text(String text,
      {int? xPos,
      int? yPos,
      FontStyle? fontStyle,
      FontStyleDefault? fontStyleDefault}) {
    var textScript = Text(Data(text).scriptUtf8Data,
        fontStyle: fontStyle, fontStyleDefault: fontStyleDefault);
    _rawScript += Field(textScript.script, xPos ?? 0, yPos ?? curYPos).script;
    curYPos += (textScript.fontStyle?.height ?? 0) +
        (textScript.fontStyleDefault?.height ?? 0) +
        spaceBetweenRow;
  }

  textField(
    String text, {
    int? xPos,
    int? yPos,
    FontStyle? fontStyle,
    FontStyleDefault? fontStyleDefault,
    Orientation align = Orientation.N,
    int maxWidth = 1,
    int maxHeight = 1,
  }) {
    var textField =
        TextField(text, align: align, maxHeight: maxHeight, maxWidth: maxWidth);
    var textScript = Text(textField.script,
        fontStyle: fontStyle, fontStyleDefault: fontStyleDefault);
    _rawScript += Field(textScript.script, xPos ?? 0, yPos ?? curYPos).script;
    curYPos += (textScript.fontStyle?.height ?? 0) +
        (textScript.fontStyleDefault?.height ?? 0) +
        spaceBetweenRow;
  }

  textBlock(String text,
      {int? xPos,
      int? yPos,
      FontStyle? fontStyle,
      FontStyleDefault? fontStyleDefault,
      int? maxWidth,
      int maxLine = 1,
      int lineSpacing = 0,
      AlignZpl align = AlignZpl.L,
      int hangingIndent = 0}) {
    var textBlock = TextBlock(text,
        maxWidth: maxWidth ?? pageSize.width,
        maxLine: maxLine,
        lineSpacing: lineSpacing,
        align: align,
        hangingIndent: hangingIndent);
    var textScript = Text(textBlock.script,
        fontStyle: fontStyle, fontStyleDefault: fontStyleDefault);
    _rawScript += Field(textScript.script, xPos ?? 0, yPos ?? curYPos).script;
    curYPos += (textScript.fontStyle?.height ?? 0) +
        (textScript.fontStyleDefault?.height ?? 0) +
        spaceBetweenRow;
  }

  addScript(String script, {int? nextYPos}) {
    _rawScript += script;
    curYPos += nextYPos ?? 0;
  }

  qr(
    String text,
    int xPos,
    int requireSpace, {
    ErrorCorrection errorCorrection = ErrorCorrection.Q,
    int model = 2,
    int magnification = 5,
    int mask = 5,
  }) {
    var qr = QRCode(text,
        errorCorrection: errorCorrection,
        model: model,
        magnification: magnification,
        mask: mask);
    _rawScript += Field(qr.script, xPos, curYPos).script;
    curYPos += requireSpace + spaceBetweenRow;
  }

  barCode39(String text, int xPos,
      {Orientation orientation = Orientation.N,
      ModeCheck mode43 = ModeCheck.N,
      int barCodeHeight = 100,
      ModeCheck printInterpretationLine = ModeCheck.Y,
      ModeCheck interpretationLineAboveCode = ModeCheck.N}) {
    var barCode = BarCodeCode39(text,
        orientation: orientation,
        mode43: mode43,
        barCodeHeight: barCodeHeight,
        printInterpretationLine: printInterpretationLine,
        interpretationLineAboveCode: interpretationLineAboveCode);

    _rawScript += Field(barCode.script, xPos, curYPos).script;
    curYPos += barCodeHeight + spaceBetweenRow;
  }

  barCodeEAN13(String text, int xPos,
      {Orientation orientation = Orientation.N,
      int barCodeHeight = 100,
      ModeCheck printInterpretationLine = ModeCheck.Y,
      ModeCheck interpretationLineAboveCode = ModeCheck.N}) {
    var barCode = BarCodeEAN13(text,
        orientation: orientation,
        barCodeHeight: barCodeHeight,
        printInterpretationLine: printInterpretationLine,
        interpretationLineAboveCode: interpretationLineAboveCode);

    _rawScript += Field(barCode.script, xPos, curYPos).script;
    curYPos += barCodeHeight + spaceBetweenRow;
  }

  Future<String> image(int xPos, String imagePath, {int moreSpace = 0}) async {
    ByteData byteData = await rootBundle.load(imagePath);
    var buffer = byteData.buffer;
    var imageAsU8 =
        buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
    HexImageString tuple = await ImgToZpl.getHexBody(imageAsU8);
    var body = tuple.hexImage;
    var height = tuple.totalBytes ~/ tuple.widthBytes;
    var imageScript =
        '^FO$xPos,$curYPos\n^GFA,${tuple.dataBytes.toInt()},${tuple.totalBytes.toInt()},${tuple.widthBytes.toInt()}, $body\n';
    _rawScript += imageScript;
    curYPos += (height + moreSpace);
    return imageScript;
  }

  clear() {
    _rawScript = '';
    curYPos = 0;
  }
}
