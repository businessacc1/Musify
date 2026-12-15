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

import 'package:material_ui/material_ui.dart;

// 🎨 Liquid Glass Redesign Color Palette
// Deep Dark Background: #050508
// Ambient Light Blobs: Deep Violet #4C1D95, Night Blue #1E3A8A, Warm Amber/Orange #D97706
// Liquid Glass: white with 0.04-0.09 opacity for backdrop effects

const _deepDark = Color(0xFF050508); // Ultimate deep dark #050508
const _deepViolet = Color(0xFF4C1D95); // Ambient light - deep violet #4C1D95
const _nightBlue = Color(0xFF1E3A8A); // Ambient light - night blue #1E3A8A
const _warmAmber = Color(0xFFD97706); // Ambient light - warm amber/orange #D97706
const _glassWhite = Color(0x0AFFFFFF); // Liquid glass white (0.04 alpha over dark)
const _glassWhiteHover = Color(0x17FFFFFF); // Liquid glass white hover (0.09 alpha)
const _glassBorder = Color(0x1AFFFFFF); // Glass border (15% white)
const _glassShadowTop = Color(0x35FFFFFF); // Inner top light glow
const _glassShadowBottom = Color(0x66000000); // Bottom container shadow

// Color constants used throughout the redesign
const ultraDark = _deepDark;
const ultraDarkElevated = Color(0xFF121216);

// Font constants
const bodyFont = 'Plus Jakarta Sans';
const displayFont = 'Inter';

const availableColors = <Color>[
  // Liquid Glass Redesign palette colors (primary)
  _deepDark,
  _deepViolet,
  _nightBlue,
  _warmAmber,
  // Keep some original colors for compatibility but marked as deprecated
  Color(0xFF009688), // Material Teal (deprecated)
  Color(0xFF2196F3), // Material Blue (deprecated)
  Color(0xFFBA68C8), // Material Purple Light (deprecated)
  Color(0xFF00BCD4), // Material Cyan (deprecated)
  Color(0xFF00FA9A), // Medium Spring Green (deprecated)
  Color(0xFF4CAF50), // Green (deprecated)
  Color(0xFF9ACD32), // Yellow Green (deprecated)
  Color(0xFFCDDC39), // Lime (deprecated)
  Color(0xFFF08080), // Light Coral (deprecated)
  Color(0xFFE9967A), // Dark Salmon (deprecated)
  Color(0xFFFFC0CB), // Pink (deprecated)
  Color(0xFF6495ED), // Cornflower Blue (deprecated)
  Color(0xFFA6C8FF), // Lighter Cornflower Blue (deprecated)
  Color(0xFFFF9800), // Orange (deprecated)
  Color(0xFFF8C733), // Cadmium Yellow (deprecated)
  Color(0xFFBDB76B), // Dark Khaki (deprecated)
  Color(0xFFC4A092), // Material Brown (deprecated)
  Color(0xFFE2C09F), // Pale Peach (deprecated)
  Color(0xff91cef4), // Material Skycolor (deprecated)
  Color(0xFFAABBCC), // Light Steel Blue (deprecated)
];
