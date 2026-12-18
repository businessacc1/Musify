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
import 'package:musify/extensions/l10n.dart';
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
      context.l10n!.sportNoPlaylistYet,
      icon: FluentIcons.info_20_regular,
    );
    return null;
  }

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      final isLight = Theme.of(dialogContext).brightness == Brightness.light;
      return Dialog(
        // Themeabhaengig deckend, damit Text im Light-Mode lesbar
        // bleibt (A1).
        backgroundColor:
            isLight ? colorScheme.surfaceContainerLow : ultraDarkElevated,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: isLight ? colorScheme.outlineVariant : glassBorder,
          ),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  dialogContext.l10n!.sportChoosePlaylist,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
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
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 20,
                    color: colorScheme.outlineVariant.withValues(alpha: 0.4),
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
                                      '$songCount ${dialogContext.l10n!.songs}',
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
    // Rueckgabewert pruefen: false heisst App nicht geoeffnet (C9).
    return await launchURL(Uri.parse('strava://'));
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
          context.l10n!.sportNotChosenToast,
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
      context.l10n!.sportPlaylistEmptyRetry,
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
        context.l10n!.sportPlaylistEmptyNotStarted,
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
  // Ungueltige Songs (ohne ytid) filtern (C10).
  final validSongs = songs
      .where((song) => (song['ytid']?.toString().trim() ?? '').isNotEmpty)
      .toList();
  if (validSongs.isEmpty) {
    showToast(
      context,
      context.l10n!.sportPlaylistEmptyNotStarted,
      icon: FluentIcons.warning_24_regular,
    );
    return;
  }
  // Musik zuerst wirklich starten, Strava erst danach öffnen:
  // Die Wiedergabe läuft im Hintergrund weiter, auch wenn Strava
  // fehlt. Startet die Musik nicht, wird Strava nicht geöffnet
  // und der Fehler gezeigt (C10).
  await audioHandler.playPlaylistSong(
    playlist: {
      'title': sportPlaylistTitle(playlistId) ?? context.l10n!.sportMode,
      'list': validSongs,
    },
    songIndex: 0,
  );
  var musicStarted = audioHandler.hasActivePlayback;
  for (var attempt = 0; !musicStarted && attempt < 12; attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    musicStarted = audioHandler.hasActivePlayback;
  }
  if (!context.mounted) return;
  if (!musicStarted) {
    showToast(
      context,
      context.l10n!.sportMusicStartFailed,
      icon: FluentIcons.warning_24_regular,
    );
    return;
  }
  final stravaOpened = await _openStrava();
  if (!context.mounted) return;
  if (!stravaOpened) {
    showToast(
      context,
      context.l10n!.sportStravaNotFound,
      icon: FluentIcons.info_20_regular,
    );
  }
}
