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

import 'package:audio_service/audio_service.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/common/widgets/glass_bottom_sheet.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/services/common_services.dart';
import 'package:musify/services/local_files_service.dart';
import 'package:musify/services/playlist_download_service.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/utilities/mediaitem.dart';
import 'package:musify/utilities/playlist_dialogs.dart';
import 'package:musify/widgets/queue_list_view.dart';

class BottomActionsRow extends StatefulWidget {
  const BottomActionsRow({
    super.key,
    required this.metadata,
    required this.iconSize,
    required this.isLargeScreen,
    required this.lyricsController,
  });
  final MediaItem metadata;
  final double iconSize;
  final bool isLargeScreen;
  final dynamic lyricsController;

  @override
  State<BottomActionsRow> createState() => _BottomActionsRowState();
}

class _BottomActionsRowState extends State<BottomActionsRow> {
  late final ValueNotifier<bool> _songOfflineStatus;
  String? get audioId => widget.metadata.extras?['ytid']?.toString();
  bool get isLiveStream => widget.metadata.extras?['isLive'] == true;
  bool get isLocalFile => isLocalSongId(audioId);

  @override
  void initState() {
    super.initState();
    _songOfflineStatus = ValueNotifier<bool>(isSongAlreadyOffline(audioId));
    userOfflineSongs.addListener(_syncOfflineStatus);
  }

  void _syncOfflineStatus() {
    final newStatus = isSongAlreadyOffline(audioId);
    if (_songOfflineStatus.value != newStatus) {
      _songOfflineStatus.value = newStatus;
    }
  }

  @override
  void didUpdateWidget(BottomActionsRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAudioId = oldWidget.metadata.extras?['ytid']?.toString();
    if (oldAudioId != audioId) {
      _songOfflineStatus.value = isSongAlreadyOffline(audioId);
    }
  }

  @override
  void dispose() {
    userOfflineSongs.removeListener(_syncOfflineStatus);
    _songOfflineStatus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n!; // ignore: unnecessary_null_checks

    final screenWidth = MediaQuery.sizeOf(context).width;
    final responsiveIconSize = screenWidth < 360
        ? widget.iconSize * 0.85
        : widget.iconSize;

    return StreamBuilder<List<Map>>(
      stream: audioHandler.queueAsMapStream,
      builder: (context, snapshot) {

        final actions = <Widget>[
          if (!isLiveStream && !isLocalFile)
            _buildActionButton(
              context: context,
              icon: FluentIcons.arrow_download_24_regular,
              activeIcon: FluentIcons.arrow_down_24_filled,
              colorScheme: colorScheme,
              size: responsiveIconSize,
              statusNotifier: _songOfflineStatus,
              onPressed: audioId == null
                  ? null
                  : () => _toggleOffline(
                      _songOfflineStatus,
                      audioId,
                      widget.metadata,
                    ),
              tooltip: l10n.makeOffline,
            ),
          if (!offlineMode.value && !isLiveStream && !isLocalFile)
            _buildSimpleActionButton(
              context: context,
              icon: FluentIcons.add_24_regular,
              colorScheme: colorScheme,
              size: responsiveIconSize,
              onPressed: () => showAddToPlaylistDialog(
                context,
                song: mediaItemToMap(widget.metadata),
              ),
              tooltip: l10n.addToPlaylist,
            ),
          _buildShuffleButton(context, responsiveIconSize),
          // Queue-Button nur mobil: auf grossen Bildschirmen ist die
          // Queue daneben sichtbar (B6).
          if (!widget.isLargeScreen)
            _buildSimpleActionButton(
              context: context,
              icon: FluentIcons.apps_list_24_regular,
              colorScheme: colorScheme,
              size: responsiveIconSize,
              onPressed: () => _showQueue(context),
              tooltip: l10n.queue,
            ),
        ];

        // Mit vier Buttons ist die Pille auf schmalen Geraeten
        // (<360dp) mit 28dp Abstand zu breit: 4 Buttons a ca. 40dp
        // + 3*28 Abstand + 38dp Padding/Rahmen = ca. 282dp, verfuegbar
        // sind aber nur Breite minus 40dp Seitenpadding. Darum dort
        // 18dp Abstand (ca. 252dp gesamt), sonst unveraendert 28dp.
        // Abstand und Innenpadding gestaffelt, damit die Pille auch
        // auf sehr schmalen Geraeten (<320dp) passt (B2).
        final actionGap = screenWidth < 320
            ? 8.0
            : screenWidth < 360
            ? 18.0
            : screenWidth < 400
            ? 22.0
            : 28.0;
        final pillPadding = screenWidth < 320
            ? 10.0
            : screenWidth < 360
            ? 14.0
            : 18.0;

        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              // Vertikal 4 statt 6 (v5.2): Pille ist 48dp hoch
              // (Icon-Button 38 + 2*4 Padding + 2*1 Rahmen) und gibt
              // 4dp an die Flaeche darueber ab, damit Bogen und
              // Play-Button tiefer sitzen koennen, ohne die Pille
              // zu beruehren.
              padding: EdgeInsets.symmetric(
                horizontal: pillPadding,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0x1F02CD41),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x6602CD41)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) SizedBox(width: actionGap),
                    actions[i],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  /// Oeffnet die bestehende Warteschlangen-Ansicht als deckendes
  /// Bottom-Sheet im App-Look. Die QueueWidget-Bottom-Sheet-Variante
  /// markiert den aktuellen (und naechsten) Song, scrollt zum
  /// aktuellen Song und springt per Tippen zu einem Song
  /// (audioHandler.skipToSong) und schliesst sich dabei.
  void _showQueue(BuildContext context) {
    GlassBottomSheet.show<void>(
      context: context,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: const QueueWidget(isBottomSheet: true),
    );
  }

  Widget _buildShuffleButton(BuildContext context, double size) {
    return ValueListenableBuilder<bool>(
      valueListenable: shuffleNotifier,
      builder: (_, value, __) {
        return IconButton(
          icon: Icon(
            value
                ? FluentIcons.arrow_shuffle_24_filled
                : FluentIcons.arrow_shuffle_off_24_regular,
            color: const Color(0xFF02CD41),
          ),
          iconSize: size,
          tooltip: context.l10n!.shuffle,
          style: IconButton.styleFrom(
            backgroundColor:
                value ? const Color(0x3302CD41) : Colors.transparent,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            audioHandler.setShuffleMode(
              value
                  ? AudioServiceShuffleMode.none
                  : AudioServiceShuffleMode.all,
            );
          },
        );
      },
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required ColorScheme colorScheme,
    required double size,
    required ValueNotifier<bool> statusNotifier,
    required VoidCallback? onPressed,
    Color? activeColor,
    String? tooltip,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: statusNotifier,
      builder: (_, isActive, __) {
        return IconButton(
          icon: Icon(
            isActive ? activeIcon : icon,
            color: const Color(0xFF02CD41),
          ),
          iconSize: size,
          tooltip: tooltip,
          style: IconButton.styleFrom(
            backgroundColor: isActive
                ? (activeColor ?? colorScheme.primary).withValues(alpha: 0.15)
                : Colors.transparent,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: onPressed,
        );
      },
    );
  }

  Widget _buildSimpleActionButton({
    required BuildContext context,
    required IconData icon,
    required ColorScheme colorScheme,
    required double size,
    required VoidCallback onPressed,
    String? tooltip,
  }) {
    return IconButton(
      icon: Icon(icon, color: const Color(0xFF02CD41)),
      iconSize: size,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
    );
  }

}

Future<void> _toggleOffline(
  ValueNotifier<bool> status,
  String? audioId,
  MediaItem metadata,
) async {
  final originalValue = status.value;
  status.value = !originalValue;

  try {
    final bool success;
    if (originalValue) {
      success =
          !(audioId == null) &&
          await OfflinePlaylistService().removeSongFromOfflineAndResync(
            audioId,
          );
    } else {
      success = await makeSongOffline(mediaItemToMap(metadata));
    }
    if (!success) {
      _setStatusSafely(status, originalValue);
    }
  } catch (e) {
    _setStatusSafely(status, originalValue);
    logger.log('Error toggling offline status', error: e);
  }
}


void _setStatusSafely(ValueNotifier<bool> status, bool value) {
  try {
    status.value = value;
  } catch (_) {
    // Notifier already disposed (player closed during download toggle).
  }
}
