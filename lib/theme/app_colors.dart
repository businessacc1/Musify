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

const availableColors = <Color>[
  Color(0xFF009688), // Material Teal
  Color(0xFF2196F3), // Material Blue
  Color(0xFFBA68C8), // Material Purple Light
  Color(0xFF00BCD4), // Material Cyan
  Color(0xFF00FA9A), // Medium Spring Green
  Color(0xFF4CAF50), // Green
  Color(0xFF9ACD32), // Yellow Green
  Color(0xFFCDDC39), // Lime
  Color(0xFFF08080), // Light Coral
  Color(0xFFE9967A), // Dark Salmon
  Color(0xFFFFC0CB), // Pink
  Color(0xFF6495ED), // Cornflower Blue
  Color(0xFFA6C8FF), // Lighter Cornflower Blue
  Color(0xFFFF9800), // Orange
  Color(0xFFF8C733), // Cadmium Yellow
  Color(0xFFBDB76B), // Dark Khaki
  Color(0xFFC4A092), // Material Brown
  Color(0xFFE2C09F), // Pale Peach
  Color(0xff91cef4), // Material Skycolor
  Color(0xFFAABBCC), // Light Steel Blue
];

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
