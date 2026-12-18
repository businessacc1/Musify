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

import 'package:material_ui/material_ui.dart';

// 🎨 Liquid Glass Redesign Color Palette
// Deep Dark Background: #050508
// Ambient Light Blobs: Deep Violet #4C1D95, Night Blue #1E3A8A, Warm Amber/Orange #D97706
// Liquid Glass: white with 0.04-0.09 opacity for backdrop effects

const deepDark = Color(0xFF070A05); // Ultimate deep dark #050508
const deepViolet = Color(0xFF4C1D95); // Ambient light - deep violet #4C1D95
const nightBlue = Color(0xFF1E3A8A); // Ambient light - night blue #1E3A8A
const warmAmber = Color(0xFF2A332A); // Ambient light - warm amber/orange #D97706
const glassWhite = Color(0x24FFFFFF); // Liquid glass white (0.14 alpha over dark)
const glassWhiteHover = Color(0x33FFFFFF); // Liquid glass white hover (0.20 alpha)
const glassBorder = Color(0x40FFFFFF); // Glass border (25% white)
const glassShadowTop = Color(0x35FFFFFF); // Inner top light glow
const glassShadowBottom = Color(0x66000000); // Bottom container shadow

// Color constants used throughout the redesign
const ultraDark = deepDark;
const ultraDarkElevated = Color(0xFF171E11);

// Font constants
const bodyFont = 'Plus Jakarta Sans';
const displayFont = 'Inter';

const availableColors = <Color>[
  // Liquid Glass Redesign palette colors (primary)
  deepDark,
  deepViolet,
  nightBlue,
  warmAmber,
  // Keep some original colors for compatibility but marked as deprecated
  Color(0xFF009688), // Material Teal (deprecated)
  Color(0xFF2196F3), // Material Blue (deprecated)
  Color(0xFFBA68C8), // Material Purple Light (deprecated)
  Color(0xFF00BCD4), // Material Cyan (deprecated)
  Color(0xFF00FA9A), // Medium Spring Green (deprecated)
  Color(0xFF4CAF50), // Green (deprecated)
  Color(0xFF9ACD32), // Yellow Green (deprecated)
  Color(0xFFCDDC39), // Lime (deprecated)
  Color(0xFF9AA69A), // Light Coral (deprecated)
  Color(0xFFA8B5A8), // Dark Salmon (deprecated)
  Color(0xFFFFC0CB), // Pink (deprecated)
  Color(0xFF6495ED), // Cornflower Blue (deprecated)
  Color(0xFFA6C8FF), // Lighter Cornflower Blue (deprecated)
  Color(0xFF02CD41), // Orange (deprecated)
  Color(0xFF02CD41), // Cadmium Yellow (deprecated)
  Color(0xFF7D8A7D), // Dark Khaki (deprecated)
  Color(0xFF8A948A), // Material Brown (deprecated)
  Color(0xFFB9C4B9), // Pale Peach (deprecated)
  Color(0xff91cef4), // Material Skycolor (deprecated)
  Color(0xFFAABBCC), // Light Steel Blue (deprecated)
];
