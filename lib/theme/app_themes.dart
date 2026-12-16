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

import 'dart:ui' show ImageFilter;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';

// Theme always follows the system setting.
ThemeMode themeMode = ThemeMode.system;
Brightness brightness = getBrightnessFromThemeMode(themeMode);

// Liquid-Glass/Glassmorphism Design Colors
const Color liquidGlassBackground = Color(0xFF050508); // Deep ultra-dark background
const Color deepViolet = Color(0x4C1D95); // Deep Violet
const Color nightBlue = Color(0x1E3A8A); // Night Blue
const Color warmAmber = Color(0xD97706); // Warm Amber

// Organismic pulsating ambient blobs colors (derived from album cover adaptation)
const Color ambientViolet = Color(0x6C3CB9); // Lighter deep violet
const Color ambientBlue = Color(0x2F669A); // Lighter night blue
const Color ambientAmber = Color(0xFFB56D0E); // Lighter warm amber

// Glassmorphism surface colors with varying transparency
const Color glassSurfaceLight = Color(0x0A0A0A); // Light glass surface (white with alpha 0.04)
const Color glassSurfaceDark = Color(0x121216); // Dark glass surface (white with alpha 0.04)
const Color glassSurfaceElevatedLight = Color(0x1A1A24); // Elevated light glass
const Color glassSurfaceElevatedDark = Color(0x20202E); // Elevated dark glass

// Specular highlight and shadow colors
const Color specularHighlight = Color(0x3FFFFFFF); // White 15% for border
const Color innerLightGlow = Color(0x35FFFFFF); // Inner light glow: rgba(255,255,255,0.35)
const Color deepShadow = Color(0x99000000); // Deep shadow: rgba(0,0,0,0.6)

// Border colors
const Color glassBorderLight = Color(0x15FFFFFF); // White 15% for thin frame border
const Color glassBorderDark = Color(0x35000000); // Darker border for dark mode

const _pureBlack = Color(0xFF000000);
const _pureBlackElevated = Color(0xFF0A0A0A);
const _pureBlackContainer = Color(0xFF121212);
const _pureBlackContainerHigh = Color(0xFF1A1A1A);

// Ultra-Dark Hintergrund des Redesigns (Abschnitt D).
const _ultraDark = Color(0xFF09090B);
const _ultraDarkElevated = Color(0xFF121216);

// Glassmorphism accent colors for ambient blobs
const Color _accentViolet = Color(0x4C1D95);
const Color _accentBlue = Color(0x1E3A8A);
const Color _accentAmber = Color(0xD97706);

// Schriftarten des Redesigns. Werden als fontFamily gesetzt; ohne
// registrierte Font-Dateien faellt Flutter auf die Systemschrift zurueck.
const _bodyFont = 'Plus Jakarta Sans';
const _displayFont = 'Inter';

ColorScheme _withPureBlackSurfaces(ColorScheme scheme) => scheme.copyWith(
  surface: _pureBlack,
  surfaceDim: _pureBlack,
  surfaceContainerLowest: _pureBlack,
  surfaceContainerLow: _pureBlackElevated,
  surfaceContainer: _pureBlackContainer,
  surfaceContainerHigh: _pureBlackContainerHigh,
  surfaceContainerHighest: _pureBlackContainerHigh,
);

Brightness getBrightnessFromThemeMode(ThemeMode mode) => switch (mode) {
  ThemeMode.light => Brightness.light,
  ThemeMode.dark => Brightness.dark,
  ThemeMode.system => SchedulerBinding.instance.platformDispatcher.platformBrightness,
};

ThemeMode getThemeMode(int themeModeIndex) {
  const themeModes = ThemeMode.values;
  if (themeModeIndex >= 0 && themeModeIndex < themeModes.length) {
    return themeModes[themeModeIndex];
  }
  return ThemeMode.system;
}

// Helper to create glassmorphism decoration
BoxDecoration _glassDecoration(BuildContext context, {double blurSigma = 20, double opacity = 0.04}) {
  final colorScheme = Theme.of(context).colorScheme;
  final isDark = colorScheme.brightness == Brightness.dark;
  final surfaceColor = isDark ? glassSurfaceDark : glassSurfaceLight;
  final elevatedColor = isDark ? glassSurfaceElevatedDark : glassSurfaceElevatedLight;
  
  return BoxDecoration(
    color: surfaceColor.withValues(alpha: opacity),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: glassBorderLight.withValues(alpha: 0.15)),
    boxShadow: [
      BoxShadow(
        color: innerLightGlow,
        blurRadius: 32,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

// Helper for specular highlight border
BorderRadius _glassBorderRadius(double radius) => BorderRadius.radius(
  radius: radius,
  // Add specular highlight simulation through border color
);

ThemeData getAppTheme(ColorScheme colorScheme) {
  final base = colorScheme.brightness == Brightness.light
      ? ThemeData.light()
      : ThemeData.dark();

  final isLight = colorScheme.brightness == Brightness.light;
  final isPureBlack =
      colorScheme.brightness == Brightness.dark && usePureBlackColor.value;

  final bgColor = isLight
      ? colorScheme.surface
        : (isPureBlack ? _pureBlack : liquidGlassBackground);

  final cardBgColor = isLight
      ? colorScheme.surfaceContainerLow
        : (isPureBlack ? _pureBlackElevated : glassSurfaceElevatedDark);

  // modified color scheme for pure black theme
  final effectiveColorScheme = isPureBlack
      ? _withPureBlackSurfaces(colorScheme)
      : colorScheme;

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
          ? colorScheme.surfaceContainerLow
          : (isPureBlack ? _pureBlackElevated : null),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      isDense: true,
      fillColor: isLight
          ? colorScheme.surfaceContainerHighest
          : (isPureBlack
                ? _pureBlackContainerHigh
                : colorScheme.surfaceContainerHigh),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.fromLTRB(18, 14, 20, 14),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: isLight
          ? colorScheme.surfaceContainerLow
          : (isPureBlack ? _pureBlackContainer : null),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      // Schwebende Nav-Pille: transparenter Hintergrund fuer den
      // Glassmorphism-Effekt (BackdropFilter in bottom_navigation_page.dart).
      backgroundColor: (isLight
              ? effectiveColorScheme.surface
                    : glassSurfaceElevatedDark)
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
