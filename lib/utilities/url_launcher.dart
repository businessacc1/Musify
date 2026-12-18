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

import 'package:url_launcher/url_launcher.dart';

/// Gibt false zurueck, wenn die URL nicht geoeffnet werden konnte
/// (launchUrl-Rueckgabewert wird geprueft, C9). Aufrufer, die den
/// Wert ignorieren, bekommen keinen unbehandelten Fehler mehr.
Future<bool> launchURL(Uri url) async {
  if (await canLaunchUrl(url)) {
    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
  return false;
}
