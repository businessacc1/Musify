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
 */

import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart';
import 'package:musify/services/data_manager.dart';
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/theme/liquid_glass.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/utilities/url_launcher.dart';

/// Sport-Modus (v5.2 Zusatz): spielt die in den Einstellungen
/// gewählte Playlist und öffnet danach Strava. Keine OAuth-/
/// API-Integration, nur App-Start per Deep Link.

/// Auswahl-Dialog für die Sport-Playlist. Gibt die gewählte
/// Playlist-ID zurück oder null bei Abbruch/keinen Playlists.
Future<String?> showSportPlaylistPicker(BuildContext context) async {
  final playlists = sportSelectablePlaylists();
  if (playlists.isEmpty) {
    showToast(
      context,
      'Noch keine Playlist vorhanden. Erstelle zuerst eine Playlist.',
      icon: FluentIcons.info_20_regular,
    );
    return null;
  }

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      return Dialog(
        backgroundColor: ultraDarkElevated,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: glassBorder),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  'Sport-Playlist wählen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: playlists.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    indent: 20,
                    color: Color(0x1AFFFFFF),
                  ),
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    final id = playlist['ytid']?.toString() ?? '';
                    final title =
                        playlist['title']?.toString().trim() ?? '';
                    final songCount = playlist['list'] is List
                        ? (playlist['list'] as List).length
                        : 0;
                    final selected = id == sportPlaylistId.value;
                    return InkWell(
                      onTap: () => Navigator.pop(dialogContext, id),
                      splashColor: accentGreen.withValues(alpha: 0.12),
                      highlightColor: accentGreen.withValues(alpha: 0.06),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              FluentIcons.text_bullet_list_24_filled,
                              color: accentGreen,
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    title.isEmpty ? 'Playlist' : title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (songCount > 0)
                                    Text(
                                      '$songCount Songs',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                        fontSize: 13,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(
                                FluentIcons.checkmark_circle_24_filled,
                                color: accentGreen,
                                size: 22,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Sport-Playlist speichern (Einstellungen + Startseite).
Future<void> saveSportPlaylist(String? playlistId) async {
  sportPlaylistId.value = playlistId;
  await addOrUpdateData<String?>('settings', 'sportPlaylistId', playlistId);
}

/// Strava öffnen. false, wenn die App nicht gefunden wurde.
Future<bool> _openStrava() async {
  try {
    await launchURL(Uri.parse('strava://'));
    return true;
  } catch (_) {
    return false;
  }
}

bool _sportModeStarting = false;

/// Sport-Modus starten: Playlist spielen, dann Strava öffnen.
/// Musik läuft auch weiter, wenn Strava fehlt.
Future<void> startSportMode(BuildContext context) async {
  if (_sportModeStarting) return;
  _sportModeStarting = true;
  try {
    await _startSportMode(context);
  } finally {
    _sportModeStarting = false;
  }
}

Future<void> _startSportMode(BuildContext context) async {
  var playlistId = sportPlaylistId.value;
  if (playlistId == null || playlistId.isEmpty) {
    final hadPlaylists = sportSelectablePlaylists().isNotEmpty;
    playlistId = await showSportPlaylistPicker(context);
    if (!context.mounted) return;
    if (playlistId == null) {
      // Bei gar keinen Playlists hat der Picker schon informiert.
      if (hadPlaylists) {
        showToast(
          context,
          'Keine Sport-Playlist gewählt. Auswahl in den Einstellungen möglich.',
          icon: FluentIcons.info_20_regular,
        );
      }
      return;
    }
    await saveSportPlaylist(playlistId);
    if (!context.mounted) return;
  }

  final songs = await loadSportPlaylistSongs(playlistId);
  if (!context.mounted) return;
  if (songs.isEmpty) {
    showToast(
      context,
      'Sport-Playlist ist leer oder wurde nicht gefunden. Bitte neu wählen.',
      icon: FluentIcons.warning_24_regular,
    );
    final picked = await showSportPlaylistPicker(context);
    if (!context.mounted || picked == null) return;
    await saveSportPlaylist(picked);
    if (!context.mounted) return;
    final retrySongs = await loadSportPlaylistSongs(picked);
    if (!context.mounted) return;
    if (retrySongs.isEmpty) {
      showToast(
        context,
        'Diese Playlist ist leer. Sport-Modus nicht gestartet.',
        icon: FluentIcons.warning_24_regular,
      );
      return;
    }
    await _playSportSongs(context, picked, retrySongs);
    return;
  }

  await _playSportSongs(context, playlistId, songs);
}

Future<void> _playSportSongs(
  BuildContext context,
  String playlistId,
  List<Map> songs,
) async {
  // Musik zuerst starten, Strava danach öffnen: Die Wiedergabe
  // läuft im Hintergrund weiter, auch wenn Strava fehlt.
  unawaited(
    audioHandler.playPlaylistSong(
      playlist: {
        'title': sportPlaylistTitle(playlistId) ?? 'Sport',
        'list': songs,
      },
      songIndex: 0,
    ),
  );
  final stravaOpened = await _openStrava();
  if (!context.mounted) return;
  if (!stravaOpened) {
    showToast(
      context,
      'Strava nicht gefunden. Musik läuft trotzdem.',
      icon: FluentIcons.info_20_regular,
    );
  }
}
