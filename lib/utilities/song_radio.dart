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
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/local_files_service.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/flutter_toast.dart';

/// Starts a song radio from [song]: the song itself plays immediately as
/// the first queue entry, then similar songs are appended behind it.
///
/// The related lookup runs in parallel with playback, so a slow or failed
/// lookup never delays or blocks the song: it then simply plays alone and
/// a toast says so. Once the radio queue runs out, the existing automatic
/// song picker keeps extending it with similar songs (if enabled).
Future<void> startSongRadio(BuildContext context, Map song) async {
  final ytid = song['ytid']?.toString() ?? '';
  if (ytid.isEmpty) return;

  final playFuture = audioHandler.addPlaylistToQueue([song], replace: true);

  if (isLocalSongId(ytid) || offlineMode.value) {
    if (context.mounted) {
      showToast(context, context.l10n!.songRadioNoSimilarSongs);
    }
    return;
  }

  final similar = await getSimilarSongs(ytid).timeout(
    const Duration(seconds: 10),
    onTimeout: () => <Map<String, dynamic>>[],
  );
  // The queue replace above may still be settling (shuffle sync, stream
  // resolve); only judge relevance once it has landed.
  await playFuture;

  // The user moved on to another song while loading: do not append this
  // radio to their new queue, and do not toast about a stale action.
  if (audioHandler.currentSong?['ytid']?.toString() != ytid) return;

  if (similar.isEmpty) {
    if (context.mounted) {
      showToast(context, context.l10n!.songRadioNoSimilarSongs);
    }
    return;
  }

  // Skip songs already queued: preserved manually added songs, a similar
  // song the automatic picker inserted meanwhile, or a repeated radio
  // start for the same song.
  final queuedYtIds = audioHandler.queueSongs
      .map((queued) => queued['ytid']?.toString())
      .whereType<String>()
      .toSet();
  final radioSongs = similar
      .where((candidate) => !queuedYtIds.contains(candidate['ytid']))
      .toList();
  if (radioSongs.isEmpty) return;

  await audioHandler.addPlaylistToQueue(radioSongs);
  audioHandler.refreshUpcomingPreload();
}
