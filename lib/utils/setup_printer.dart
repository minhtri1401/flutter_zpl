import 'package:zebra_print_utility/create_font.dart';
import 'package:zebra_print_utility/paper_size.dart';
import 'package:zebra_print_utility/zebra_style.dart';

class SetupPrinter {
  SetupPrinter._internal(SetupPrinterBuilder builder)
      : _printpeed = builder.printpeed,
        _tearOffPosition = builder.tearOffPosition,
        _charset = builder.charset,
        _model = builder.model,
        _darkness = builder.darkness,
        _width = builder.width ?? PaperSize.inches2dot84.width,
        _length = builder.length,
        _shiftVertical = builder.shiftVertical,
        _shiftHorizontal = builder.shiftHorizontal,
        _labelXPos = builder.labelXPos,
        _labelYPos = builder.labelYPos,
        _fontName = builder.fontName,
        _fontPath = builder.fontPath,
        _storage = builder.storage,
        _fontKeyIdentifier = builder.fontKeyIdentifier;

  final int _printpeed;
  final int _tearOffPosition;
  final PostPrintModel _model;
  final int _darkness;
  final int _charset;
  final int _width;
  final int _length;
  final int _shiftVertical;
  final int _shiftHorizontal;
  final int _labelXPos;
  final int _labelYPos;
  final String _fontKeyIdentifier;
  final String _fontName;
  final String _fontPath;
  final Storage _storage;

  String get setupScript => '''\n^XA
^LH$_labelXPos,$_labelYPos
^PW$_width
^LL$_length
^PR$_printpeed
~TA$_tearOffPosition
^MM${_model.name}
~SD$_darkness
^LS$_shiftHorizontal
^LT$_shiftVertical
^CI$_charset
${setFontKeyIndentity()}
^XZ\n''';

  Future<String?> addFont(String fontName, String path) async {
    if (fontName.isNotEmpty && path.isNotEmpty) {
      var customFont = await CustomFont(fontName, path).script();
      return '^XA $customFont ^XZ';
    } else {
      return null;
    }
  }

  String setFontKeyIndentity() => (_fontName.isNotEmpty &&
          _fontPath.isNotEmpty &&
          _fontKeyIdentifier.isNotEmpty)
      ? '^CW$_fontKeyIdentifier,${_storage.getPath()}$_fontName'
      : '';
}

class SetupPrinterBuilder {
  SetupPrinterBuilder({
    this.printpeed = 6,
    this.tearOffPosition = 0,
    this.model = PostPrintModel.T,
    this.darkness = 15,
    this.width,
    this.length = 2000,
    this.shiftVertical = 0,
    this.shiftHorizontal = 0,
    this.labelXPos = 0,
    this.labelYPos = 0,
    this.charset = 28,
    this.fontName = '',
    this.fontPath = '',
    this.storage = Storage.FLASH,
    this.fontKeyIdentifier = 'K',
  });

  int printpeed;
  int tearOffPosition;
  PostPrintModel model;
  int darkness;
  int? width;
  int length;
  int shiftVertical;
  int shiftHorizontal;
  int labelXPos;
  int labelYPos;
  int charset;
  String fontKeyIdentifier;
  String fontName;
  String fontPath;
  Storage storage;

  SetupPrinter build() {
    return SetupPrinter._internal(this);
  }

  SetupPrinterBuilder withPrintSpeed(int speed) {
    printpeed = speed;
    return this;
  }

  SetupPrinterBuilder withTearOffPosition(int position) {
    tearOffPosition = position;
    return this;
  }

  SetupPrinterBuilder withModel(PostPrintModel mModel) {
    model = mModel;
    return this;
  }

  SetupPrinterBuilder withDarkness(int mDarkness) {
    darkness = mDarkness;
    return this;
  }

  SetupPrinterBuilder withWidth(int mWidth) {
    width = mWidth;
    return this;
  }

  SetupPrinterBuilder withLength(int mLength) {
    length = mLength;
    return this;
  }

  SetupPrinterBuilder withShiftVertical(int verticalLength) {
    shiftVertical = verticalLength;
    return this;
  }

  SetupPrinterBuilder withShiftHorizontal(int horizontalLength) {
    shiftHorizontal = horizontalLength;
    return this;
  }

  SetupPrinterBuilder withLabelXPos(int xPos) {
    labelXPos = xPos;
    return this;
  }

  SetupPrinterBuilder withLabelYPos(int yPos) {
    labelYPos = yPos;
    return this;
  }

  SetupPrinterBuilder withCharset(int mCharset) {
    charset = mCharset;
    return this;
  }

  SetupPrinterBuilder withFontName(String mFontName) {
    fontName = mFontName;
    return this;
  }

  SetupPrinterBuilder withFontPath(String mFontPath) {
    fontPath = mFontPath;
    return this;
  }

  SetupPrinterBuilder withStorage(Storage mStorage) {
    storage = mStorage;
    return this;
  }

  SetupPrinterBuilder withFontKeyIdentifier(String mFontKeyIdentifier) {
    fontKeyIdentifier = mFontKeyIdentifier;
    return this;
  }
}
