/*
 *     Copyright (C) 2026 Valeri Gokadze
 *
 *     Musify is free software: you can redistribute it and/or modify
 *     it under the terms of the GNU General Public License as published by
 *     the Free Software Foundation, either version 3 of the License, or
 *     (at your option) any later version.
 *
 *     Musify is distributed in the hope that it will be useful,
 *     but WITHOUT ANY WARRANTY; without even the implied warranty of
 *     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *     GNU General Public License for more details.
 *
 *     You should have received a copy of the GNU General Public License
 *     along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 *
 *     For more information about Musify, including how to contribute,
 *     please visit: https://github.com/gokadzev/Musify
 */

import 'dart:ui' as ui;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';

// 🎨 Spotifree Liquid Glass Redesign Theme v4.0.0
// Theme always follows the system setting.
ThemeMode themeMode = ThemeMode.system;
Brightness brightness = getBrightnessFromThemeMode(themeMode);

// Search-spezifische Theme-Einstellungen
const searchFieldBackground = Color(0x1A000000);
const searchIconColor = Colors.white70;
const placeholderTextColor = Colors.white54;

// Spotifree Liquid Glass Redesign Color Palette v4.0.0
// Ultra-Dark Background: #09090B (matte black)
// Accent Color: Vivid Chartreuse Green #CCFF00 (derived from logo)
// Liquid Glass: white with 0.04-0.09 opacity for backdrop effects

const _ultraDark = Color(0xFF09090B);
const accentGreen = Color(0xFF1ED760);
const deepDark = Color(0xFF0A0A0A);
const ultraDarkElevated = Color(0xFF1A1A1A);
const warmAmber = Color(0xFFFFB347);
const deepViolet = Color(0xFF6C3CE9);
const nightBlue = Color(0xFF1B2A4A); // Vivid Chartreuse Green
const _glassWhite = Color(0x0AFFFFFF);
const _glassWhiteHover = Color(0x17FFFFFF);
const glassBorder = Color(0x1AFFFFFF);
const glassShadowTop = Color(0x35FFFFFF);
const glassShadowBottom = Color(0x66000000);

// Hilfsfunktion: Extrahiere Brightness aus ThemeMode
Brightness getBrightnessFromThemeMode(ThemeMode themeMode) {
  return themeMode == ThemeMode.light ? Brightness.light : Brightness.dark;
}

/// Pure black für dunkle Modi - verwendet wenn das Theme komplett dunkel ist
const bool isPureBlack = true;
const Color _pureBlackContainer = Color(0xFF000000);

// Schriftarten des Redesigns. Werden als fontFamily gesetzt; ohne
// registrierte Font-Dateien faellt Flutter auf die Systemschrift zurueck.
const _bodyFont = 'Plus Jakarta Sans';
const _displayFont = 'Inter';

/// Creates a ColorScheme with liquid glass surface colors for dark mode.
ColorScheme liquidGlassColorScheme(ColorScheme scheme, Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  // Use deep dark as base, with ambient light colors for variety
  final surfaceColor = isDark ? deepDark : Color(0xFFFFFFFF);
  final surfaceDimColor = isDark ? Color(0xFF1A1A2E) : Color(0xFFE8E8E8);
  final surfaceContainerLowestColor =
      isDark ? Color(0xFF0A0A12) : Color(0xFFFFFFFF);
  final surfaceContainerLowColor =
      isDark ? ultraDarkElevated : Color(0xFFF5F5F5);
  final surfaceContainerColor =
      isDark ? Color(0xFF16161E) : Color(0xFFFFFFFF);
  final surfaceContainerHighColor =
      isDark ? Color(0xFF2A2A3A) : Color(0xFFF0F0F0);
  final surfaceContainerHighestColor =
      isDark ? Color(0xFF3A3A4A) : Color(0xFFE0E0E0);

  return ColorScheme(
    brightness: brightness,
    primary: isDark ? accentGreen : Color(0xFF00B300),
    onPrimary: Colors.white,
    primaryContainer: isDark ? accentGreen.withValues(alpha: 0.3) : Color(0xFF00B300).withValues(alpha: 0.1),
    onPrimaryContainer: isDark ? Colors.white : Colors.black,
        secondary: isDark ? accentGreen : Color(0xFF006064),
    onSecondary: isDark ? Colors.white : Colors.black,
    secondaryContainer: isDark ? warmAmber.withValues(alpha: 0.3) : Color(0xFFE0F7FA),
    onSecondaryContainer: isDark ? Colors.white : Colors.black,
    tertiary: accentGreen,
    onTertiary: Colors.white,
        tertiaryContainer: accentGreen.withValues(alpha: 0.1),
    onTertiaryContainer: Colors.white,
    error: Colors.red,
    onError: Colors.white,
    errorContainer: Colors.red.withValues(alpha: 0.1),
    onErrorContainer: Colors.white,
    surface: surfaceColor,
    onSurface: isDark ? Colors.white : Colors.black,
    surfaceDim: surfaceDimColor,
    surfaceContainerLowest: surfaceContainerLowestColor,
    surfaceContainerLow: surfaceContainerLowColor,
    surfaceContainer: surfaceContainerColor,
    surfaceContainerHigh: surfaceContainerHighColor,
    surfaceContainerHighest: surfaceContainerHighestColor,
    outline: isDark ? Colors.white70 : Colors.black87,
    inverseSurface: isDark ? deepViolet : nightBlue,
    onInverseSurface: Colors.white,
    inversePrimary: isDark ? accentGreen : Color(0xFF00B300),
    shadow: glassShadowBottom,
  );
}

/// Applies liquid glass decoration for containers with backdrop filter
/// Unterstützt verschiedene Radius-Stärken für unterschiedliche UI-Komponenten
BoxDecoration _liquidGlassDecoration({
  required Color color,
  required double borderRadius,
  bool withBorder = true,
  bool withShadow = true,
  bool withInnerShadow = true,
  double opacity = 0.04,
  // Spezielle Optionen für unterschiedliche Komponenten
  bool isCard = false,
  bool isNavBar = false,
}) {
  final baseColor = color.withValues(alpha: opacity);

  return BoxDecoration(
    color: baseColor,
    borderRadius: BorderRadius.circular(borderRadius),
    border: withBorder
        ? Border.fromBorderSide(
            BorderSide(
              color: glassBorder,
              width: isNavBar ? 1 : 1,
            ),
          )
        : null,
    boxShadow: withShadow
        ? [
            // Bottom shadow for lift effect
            BoxShadow(
              color: glassShadowBottom,
              blurRadius: isCard ? 20 : 24,
              offset: const Offset(0, isCard ? 6 : 8),
            ),
            // Top inner light glow
            if (withInnerShadow)
              BoxShadow(
                color: glassShadowTop,
                offset: const Offset(0, 1),
                blurRadius: 1,
                spreadRadius: 0,
              ),
          ]
        : null,
  );
}

/// Spezielle Liquid Glass Dekoration für Home Screen Cards
/// Große abgerundete Ecken (Radius 28), sanfter Schatten, leichtes Glow
BoxDecoration _homeScreenCardDecoration(Color color) {
  return BoxDecoration(
    color: color.withValues(alpha: 0.04),
    borderRadius: BorderRadius.circular(28),
    border: Border.fromBorderSide(
      BorderSide(
        color: glassBorder,
        width: 1,
      ),
    ),
    boxShadow: [
      // Sanfter Bottom-Schatten
      BoxShadow(
        color: glassShadowBottom,
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
      // Inneres leichtes Glow
      BoxShadow(
        color: glassShadowTop,
        offset: const Offset(0, 1),
        blurRadius: 1,
        spreadRadius: 0,
      ),
    ],
  );
}

/// Liquid Glass Dekoration für Cover-Bilder mit Titel-Overlay
BoxDecoration _coverImageDecoration({required double borderRadius}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    // Glas-Overlay für Titel unterhalb des Covers
    colorBlendMode: BlendMode.dstIn,
  );
}

/// Applies liquid glass decoration for navigation bars
BoxDecoration _navigationBarDecoration({
  required bool isLight,
  required ColorScheme effectiveColorScheme,
}) {
  final bgColor = isLight
      ? effectiveColorScheme.surface
      : ultraDarkElevated;

  return BoxDecoration(
    color: bgColor.withValues(alpha: 0.55),
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(20),
    ),
  );
}

ThemeMode getThemeMode(int themeModeIndex) {
  const themeModes = ThemeMode.values;
  if (themeModeIndex >= 0 && themeModeIndex < themeModes.length) {
    return themeModes[themeModeIndex];
  }
  return ThemeMode.system;
}

ThemeData getAppTheme(ColorScheme colorScheme) {
  final base = colorScheme.brightness == Brightness.light
      ? ThemeData.light()
      : ThemeData.dark();

  final isLight = colorScheme.brightness == Brightness.light;
  final effectiveColorScheme = liquidGlassColorScheme(colorScheme, brightness);

  final bgColor = isLight
      ? effectiveColorScheme.surface
      : deepDark;

  final cardBgColor = isLight
      ? effectiveColorScheme.surfaceContainerLow
      : ultraDarkElevated;

  return ThemeData(
    scaffoldBackgroundColor: bgColor,
    colorScheme: effectiveColorScheme,
    cardColor: cardBgColor,
    cardTheme: base.cardTheme.copyWith(
      elevation: 0,
      color: cardBgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: bgColor,
      foregroundColor: effectiveColorScheme.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 30,
        fontFamily: _displayFont,
        fontWeight: FontWeight.w700,
        color: effectiveColorScheme.primary,
        letterSpacing: -0.5,
      ),
            actionsIconTheme: IconThemeData(
              color: effectiveColorScheme.onSurfaceVariant,
              size: 24,
            ),
      toolbarHeight: 64,
      iconTheme: IconThemeData(
        color: effectiveColorScheme.onSurfaceVariant,
        size: 24,
      ),
      actionsIconTheme: IconThemeData(
        color: effectiveColorScheme.onSurfaceVariant,
        size: 24,
      ),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      textColor: effectiveColorScheme.primary,
      iconColor: effectiveColorScheme.primary,
    ),
    sliderTheme: base.sliderTheme.copyWith(
      year2023: false,
      trackHeight: 12,
      thumbSize: WidgetStateProperty.all(const Size(6, 30)),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: isLight
          ? effectiveColorScheme.surfaceContainerLow
          : ultraDarkElevated,
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      isDense: true,
      fillColor: isLight
          ? effectiveColorScheme.surfaceContainerHighest
          : ultraDarkElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.fromLTRB(18, 14, 20, 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: glassBorder,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: accentGreen,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.red,
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.red,
              width: 1.5,
            ),
          ),
          hintStyle: TextStyle(
            color: placeholderTextColor,
            fontFamily: _bodyFont,
            fontSize: 16,
          ),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: isLight
          ? effectiveColorScheme.surfaceContainerLow
          : ultraDarkElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      // Schwebende Nav-Pille: transparenter Hintergrund fuer den
      // Glassmorphism-Effekt (BackdropFilter in bottom_navigation_page.dart).
      backgroundColor: (isLight
              ? effectiveColorScheme.surface
              : ultraDarkElevated)
          .withValues(alpha: 0.55),
      elevation: 0,
      height: 64,
      indicatorColor: effectiveColorScheme.primary.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(
            color: effectiveColorScheme.onPrimaryContainer,
            size: 24,
          );
        }
        return IconThemeData(
          color: effectiveColorScheme.onSurfaceVariant,
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: effectiveColorScheme.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return TextStyle(
          color: effectiveColorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        );
      }),
    ),
        // Bottom Navigation mit Liquid Glass Style: glaskapsel-Design
        // mit halbtransparentem Hintergrund und Akzentgrün für selected Items
        bottomNavigationBarTheme: BaseBottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          height: 64,
          selectedItemColor: accentGreen,
          unselectedItemColor: Colors.white54,
        ),
    navigationRailTheme: base.navigationRailTheme.copyWith(
      backgroundColor: bgColor,
      elevation: 0,
      indicatorColor: effectiveColorScheme.primaryContainer,
      selectedIconTheme: IconThemeData(
        color: effectiveColorScheme.onPrimaryContainer,
        size: 24,
      ),
      unselectedIconTheme: IconThemeData(
        color: effectiveColorScheme.onSurfaceVariant,
        size: 24,
      ),
      selectedLabelTextStyle: TextStyle(
        color: effectiveColorScheme.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: effectiveColorScheme.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      color: isLight
          ? colorScheme.surfaceContainerLow
          : (isPureBlack ? _pureBlackContainer : null),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: base.dividerTheme.copyWith(
      color: effectiveColorScheme.outlineVariant,
      thickness: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: effectiveColorScheme.secondaryContainer,
      closeIconColor: effectiveColorScheme.onSecondaryContainer,
      contentTextStyle: TextStyle(
        color: effectiveColorScheme.onSecondaryContainer,
        fontWeight: FontWeight.w500,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: effectiveColorScheme.outlineVariant,
          width: 0.2,
        ),
      ),
      elevation: 0,
      actionTextColor: effectiveColorScheme.secondary,
    ),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    useMaterial3: true,
    textTheme: base.textTheme.apply(
      fontFamily: _bodyFont,
      displayColor: effectiveColorScheme.onSurface,
      bodyColor: effectiveColorScheme.onSurface,
    ),
  );
}
