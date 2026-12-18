import 'package:material_ui/material_ui.dart';

/// Spotifree type system (v5.2).
///
/// One scale for the whole app. Use the named styles (or, inside an
/// existing [TextStyle], the matching `size*` constant) instead of
/// hard-coded `fontSize` numbers, and override only color/weight via
/// `copyWith` where a component genuinely differs.
///
/// | Token          | Size | Weight | Use                                  |
/// |----------------|------|--------|--------------------------------------|
/// | display        | 36   | w800   | logo / hero number                   |
/// | screenTitle    | 28   | w700   | screen headline (Home, Library ...)  |
/// | displaySmall   | 24   | w700   | playlist/artist title, PIN digits    |
/// | titleLarge     | 22   | w700   | app bar, big dialog title            |
/// | titleMedium    | 20   | w600   | dialog / empty-state / section title |
/// | headlineSmall  | 18   | w600   | sub-headline, queue header           |
/// | titleSmall     | 16   | w600   | small title, section title, input    |
/// | listTitle      | 15   | w600   | song/playlist/artist row title       |
/// | body           | 14   | w400   | normal text, button label (w600)     |
/// | bodySmall      | 13   | w400   | secondary row text (artist)          |
/// | caption        | 12   | w400   | meta text, chip label (w600)         |
/// | overline       | 12   | w700   | eyebrow / overline, letter-spaced    |
/// | captionSmall   | 11   | w500   | badge, duration pill                 |
/// | overlineSmall  | 11   | w600   | small eyebrow, letter-spaced         |
/// | micro          | 10   | w500   | chart axis only                      |
///
/// The Material [TextTheme] in `app_themes.dart` maps onto the same
/// sizes, so `Theme.of(context).textTheme.*` and these tokens agree.
///
/// Fonts: display titles use [fontDisplay], everything else [fontBody].
/// Neither family is bundled as an asset (see pubspec.yaml), so Flutter
/// falls back to the platform font; the names are kept in one place so
/// bundling them later is a pubspec-only change.
///
/// Deliberate exceptions: the Wrapped share cards
/// (`screens/wrapped_page.dart`) are artwork with their own display
/// sizes (42-120) and keep them.
abstract final class AppType {
  static const fontBody = 'Plus Jakarta Sans';
  static const fontDisplay = 'Inter';

  // Sizes, for use inside an existing TextStyle.
  static const sizeDisplay = 36.0;
  static const sizeScreenTitle = 28.0;
  static const sizeDisplaySmall = 24.0;
  static const sizeTitleLarge = 22.0;
  static const sizeTitleMedium = 20.0;
  static const sizeHeadlineSmall = 18.0;
  static const sizeTitleSmall = 16.0;
  static const sizeListTitle = 15.0;
  static const sizeBody = 14.0;
  static const sizeBodySmall = 13.0;
  static const sizeCaption = 12.0;
  static const sizeCaptionSmall = 11.0;
  static const sizeMicro = 10.0;

  // Ready-made styles (no color: inherit or copyWith a color).
  static const display = TextStyle(
    fontFamily: fontDisplay,
    fontSize: sizeDisplay,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.1,
  );
  static const screenTitle = TextStyle(
    fontFamily: fontDisplay,
    fontSize: sizeScreenTitle,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.15,
  );
  static const displaySmall = TextStyle(
    fontFamily: fontDisplay,
    fontSize: sizeDisplaySmall,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.2,
  );
  static const titleLarge = TextStyle(
    fontFamily: fontDisplay,
    fontSize: sizeTitleLarge,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );
  static const titleMedium = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeTitleMedium,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const headlineSmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeHeadlineSmall,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const titleSmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeTitleSmall,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Text typed into / hinted by a text field.
  static const input = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeTitleSmall,
    fontWeight: FontWeight.w400,
  );
  static const listTitle = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeListTitle,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const body = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeBody,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const bodySmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );
  static const caption = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeCaption,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );
  static const captionSmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeCaptionSmall,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );
  static const micro = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeMicro,
    fontWeight: FontWeight.w500,
  );

  /// Eyebrow above a title; render the text upper-case.
  static const overline = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeCaption,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );
  static const overlineSmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeCaptionSmall,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  static const button = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeBody,
    fontWeight: FontWeight.w600,
  );
  static const chip = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeBody,
    fontWeight: FontWeight.w600,
  );
  static const chipSmall = TextStyle(
    fontFamily: fontBody,
    fontSize: sizeCaption,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
}

/// One button size for the whole app: compact but still an easy tap
/// target. Dialog/empty-state actions used to stack a 24x12 container
/// padding on top of the button's own padding, which made them far
/// larger than every other button; they now use [text] directly with
/// no outer padding.
abstract final class AppButtons {
  static const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);
  static const minimumSize = Size(0, 40);
  static const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );

  /// Style for a text button sitting inside a glass pill/container,
  /// where the container must not add padding of its own.
  static ButtonStyle text({Color? foregroundColor}) {
    return TextButton.styleFrom(
      foregroundColor: foregroundColor,
      textStyle: AppType.button,
      padding: padding,
      minimumSize: minimumSize,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: shape,
    );
  }
}
