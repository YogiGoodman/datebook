import 'package:material_ui/material_ui.dart';

/// The 8-point grid with 4-point half steps (D18).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

/// Fixed sizes (D17, D55, D58, D72 to D74, D83).
abstract final class AppSizes {
  static const double minTarget = 48;
  static const double cardMaxWidth = 430;
  static const double cardMargin = 28;
  static const double sphere = 196;
  static const double sphereMin = 96;

  /// A circle's folder: iOS's app-folder corner, gaps and four faces (D60).
  static const double folderRadiusRatio = 0.225;
  static const double folderGapRatio = 0.08;
  static const int folderFaces = 4;

  /// A face's width in the folder for one, two and three people (D107).
  static const double folderOneFace = 0.72;
  static const double folderTwoFaces = 0.62;
  static const double folderThreeFaces = 0.52;

  /// An empty circle's dashed folder edge (D107).
  static const double folderDash = 4;

  /// The iOS back swipe starts within this of the leading edge (Derived).
  static const double iosEdgeZone = 20;

  /// How far a pull down on Coming up goes before it opens search, as far
  /// as pull to refresh (spec 011, Derived).
  static const double pullToSearch = 64;
  static const double resultSphere = 40;

  /// A stack of date cards, in All dates and circles (D115, D40): each face, and how much of
  /// a card shows above the next one at 100% text.
  static const double stackSphere = 36;
  static const double stackPeek = 64;

  /// From iOS's first accessibility text size (28pt over 17pt) the
  /// countdown moves under the line, so the names keep the row's width.
  static const double stackScale = 1.6;

  /// The import preview: two columns of mini cards (spec 012).
  static const int previewColumns = 2;
  static const double previewSphere = 48;

  /// The animal sheet's grid: each face, and the widest a column grows
  /// (D132).
  static const double animalFace = 72;
  static const double animalTile = 96;

  /// The people picker's grid: tile width, sphere and tick (D50).
  static const double pickerTile = 96;
  static const double pickerSphere = 64;
  static const double pickerTick = 22;
  static const double stackEdgeNear = 16;
  static const double stackEdgeFar = 30;
  static const double leftPileVisible = 18;
  static const double hintNudge = 28;
  static const double focusRing = 3;
  static const double focusGap = 4;
  static const double dotsHeight = 48;
  static const double dot = 8;
  static const double circleDot = 10;
  static const double hairline = 1;

  /// Android's note sits this far above the safe area, clear of the bottom
  /// bar's buttons; M3 snackbar sizes (D123).
  static const double noteBottom = 96;
  static const double snackbarHeight = 48;
  static const double snackbarMaxWidth = 600;

  /// iOS's note capsule and its symbol, as the system's HUDs (D123).
  static const double noteHeight = 44;
  static const double noteSymbol = 20;
  static const double patternDot = 1.5;
  static const double patternGrid = 12;
  static const int maxDots = 7;
  static const int riffleMaxCards = 8;

  /// How far down, as a share of the height, a swipe closes the detail.
  static const double dismissFraction = 0.25;

  /// The most of the screen's height the iOS hold menu's card preview takes.
  static const double menuPreviewFraction = 0.5;

  /// The iOS date picker sheet, wheel and Done bar.
  static const double pickerHeight = 300;
  static const double wheelItem = 32;

  /// Android's month and day wheels, as its NumberPicker: five rows of a
  /// touch target each, nearly flat, in a dialog of a fixed width so
  /// nothing moves as the month changes (D99).
  static const int materialWheelRows = 5;
  static const double materialWheelDiameter = 8;
  static const double materialWheelDialogWidth = 280;

  /// Bar buttons on their container and the symbol inside, and a form
  /// row's icon and least height on iOS (D97).
  static const double barButton = 44;
  static const double barSymbol = 20;
  static const double rowIcon = 20;
  static const double rowMinHeight = 52;

  /// A choice row's ⌃⌄, drawn at about the value's cap height.
  static const double rowAccessory = 18;

  /// iOS list rows' leading slot, as CupertinoListTile draws it.
  static const double iosRowLeading = 28;

  /// A colour swatch in the editor, inside its tap target.
  static const double swatch = 36;

  /// The photo in the editor's header, which is also its button.
  static const double editorSphere = 128;
  static const double editorSphereMin = 72;

  /// The editor's card is at least this share of its width tall, and of
  /// the window's height, whichever is less.
  static const double editorCardRatio = 0.75;
  static const double editorCardShare = 0.45;
  static const double photoBadge = 24;
  static const double photoBadgeIcon = 14;

  /// The smallest a name's word shrinks to before it wraps inside itself,
  /// and the fewest lines a card gives a name before it shrinks (D87).
  static const double nameMinScale = 0.75;
  static const int nameLines = 2;

  /// How many characters from a name's limit its counter appears (D85).
  static const int nameCounterWithin = 10;

  /// Share's picture of a card: 4:5, as Instagram's feed and chat apps
  /// show a photo uncropped, drawn at 1080 by 1350 pixels (D124).
  static const double shareWidth = 360;

  /// The kind icon before a card's countdown, and inside the countdown
  /// pill of a stack's card (D133).
  static const double kindIcon = 16;
  static const double kindIconGap = 6;

  /// A card's countdown pill, padded as the circle mark beside it (D133).
  static const cardPillPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.s,
    vertical: AppSpacing.xs,
  );
  static const double stackKindIcon = 14;
  static const double stackPillStart = 8;
  static const double stackPillEnd = 10;
  static const double stackPillVertical = 4;
  static const double stackPillGap = 5;

  /// The border of a birthday or anniversary card on the day itself (D127).
  static const double todayEdge = 2;

  /// The Today pill and the balloons on a
  /// birthday or anniversary card on the day itself (D131).
  static const double todayPillHeight = 28;
  static const double todayPillStart = 10;
  static const double todayPillEnd = 12;
  static const double todayPillGap = 6;
  static const double todayPillIcon = 12;
  static const double balloonsWidth = 72;
  static const double balloonsHeight = 140;
  static const double balloonsEnd = 12;
  static const double balloonsTop = 62;
  static const double balloonString = 1;
  static const double shareHeight = 450;
  static const double sharePixelRatio = 3;
  static const double shareSphere = 168;
  static const double shareSphereRing = 4;
  static const double shareRing = 1.5;
  static const double shareRingStep = 24;
  static const int shareRings = 3;
  static const double shareName = 44;
  static const double shareLine = 19;
  static const double shareMark = 13;
  static const double shareMarkTracking = 1.2;
}

/// Window size class breakpoints in logical pixels (D15).
abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  /// Under this height, a card lays out side by side.
  static const double compactHeight = 480;
}

/// The radius family (D10).
abstract final class AppRadii {
  static const card = Radius.circular(32);
  static const tile = Radius.circular(16);
  static const sheet = Radius.circular(24);

  /// M3's extra-small corner, for the Android note (D123).
  static const snackbar = Radius.circular(4);
}

/// The one soft card shadow (D12).
abstract final class AppShadows {
  static const card = [BoxShadow(color: Color(0x1F000000), blurRadius: 24)];
}
