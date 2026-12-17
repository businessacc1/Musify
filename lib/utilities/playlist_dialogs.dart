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

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/common/widgets/glass_widgets.dart';
import 'package:musify/constants/app_constants.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/services/playlists_manager.dart';
import 'package:musify/theme/liquid_glass.dart';
import 'package:musify/utilities/artwork_provider.dart';
import 'package:musify/utilities/flutter_toast.dart';
import 'package:musify/utilities/playlist_image_picker.dart';
import 'package:musify/widgets/dialog_item.dart';

void showCreatePlaylistDialog(
  BuildContext context, {
  dynamic songToAdd,
  List<dynamic>? songsToAdd,
}) {
  var id = '';
  var customPlaylistName = '';
  var isYouTubeMode = songToAdd == null && songsToAdd == null;
  String? imageUrl;
  String? imageBase64;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, dialogSetState) {
          final colorScheme = Theme.of(context).colorScheme;

          Future<void> _pickImage() async {
            final result = await pickImage();
            if (result != null) {
              dialogSetState(() {
                imageBase64 = result;
                imageUrl = null;
              });
            }
          }

          Widget _imagePreview() {
            return buildImagePreview(
              imageBase64: imageBase64,
              imageUrl: imageUrl,
            );
          }

          return GlassAlertDialog(
            icon: LiquidGlassContainer(
              radius: 28,
              opacity: 0.08,
              padding: const EdgeInsets.all(16),
              child: Icon(
                FluentIcons.add_24_filled,
                color: accentGreen,
                size: 32,
              ),
            ),
            title: context.l10n!.addPlaylist,
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (songToAdd == null && songsToAdd == null)
                    LiquidGlassContainer(
                      radius: 16,
                      opacity: 0.06,
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                dialogSetState(() {
                                  isYouTubeMode = true;
                                  id = '';
                                  customPlaylistName = '';
                                  imageUrl = null;
                                  imageBase64 = null;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isYouTubeMode
                                      ? colorScheme.primaryContainer
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      FluentIcons.globe_20_filled,
                                      size: 20,
                                      color: isYouTubeMode
                                          ? ultraDark
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'YouTube',
                                      style: TextStyle(
                                        color: isYouTubeMode
                                            ? ultraDark
                                            : colorScheme.onSurfaceVariant,
                                        fontWeight: isYouTubeMode
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                dialogSetState(() {
                                  isYouTubeMode = false;
                                  id = '';
                                  customPlaylistName = '';
                                  imageUrl = null;
                                  imageBase64 = null;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: !isYouTubeMode
                                      ? accentGreen
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      FluentIcons.person_20_filled,
                                      size: 20,
                                      color: !isYouTubeMode
                                          ? ultraDark
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      context.l10n!.custom,
                                      style: TextStyle(
                                        color: !isYouTubeMode
                                            ? ultraDark
                                            : colorScheme.onSurfaceVariant,
                                        fontWeight: !isYouTubeMode
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  if (isYouTubeMode)
                    TextField(
                      decoration: InputDecoration(
                        labelText: context.l10n!.youtubePlaylistLinkOrId,
                        prefixIcon: Icon(
                          FluentIcons.link_20_regular,
                          color: accentGreen,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: glassBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: glassBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: accentGreen, width: 2),
                        ),
                        filled: true,
                        fillColor: glassWhite,
                      ),
                      onChanged: (value) {
                        id = value;
                      },
                    )
                  else ...[
                    TextField(
                      decoration: InputDecoration(
                        labelText: context.l10n!.customPlaylistName,
                        prefixIcon: Icon(
                          FluentIcons.text_field_20_regular,
                          color: accentGreen,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: glassBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: glassBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: accentGreen, width: 2),
                        ),
                        filled: true,
                        fillColor: glassWhite,
                      ),
                      autofocus: true,
                      onChanged: (value) {
                        customPlaylistName = value;
                      },
                    ),
                    if (imageBase64 == null) ...[
                      const SizedBox(height: 12),
                      TextField(
                        decoration: InputDecoration(
                          labelText: context.l10n!.customPlaylistImgUrl,
                          prefixIcon: Icon(
                            FluentIcons.image_20_regular,
                            color: accentGreen,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: glassBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: glassBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: accentGreen, width: 2),
                          ),
                          filled: true,
                          fillColor: glassWhite,
                        ),
                        onChanged: (value) {
                          imageUrl = value;
                          imageBase64 = null;
                          dialogSetState(() {});
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (imageUrl == null) ...[
                      buildImagePickerRow(
                        context,
                        _pickImage,
                        imageBase64 != null,
                      ),
                      _imagePreview(),
                    ],
                  ],
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              GlassDialogAction.outlined(
                label: context.l10n!.cancel,
                onPressed: () => Navigator.pop(context),
              ),
              GlassDialogAction.filled(
                label: context.l10n!.add,
                onPressed: () async {
                  if (isYouTubeMode && id.isNotEmpty) {
                    final result = await addUserPlaylist(id, context);
                    if (context.mounted) GlassInfoSnackBar.show(context, message: result);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  } else if (!isYouTubeMode && customPlaylistName.isNotEmpty) {
                    final (result, newPlaylistId) = createCustomPlaylist(
                      customPlaylistName.trim(),
                      imageBase64 ?? imageUrl,
                      context,
                    );
                    if (songToAdd != null) {
                      if (context.mounted) {
                        final addResult = addSongInCustomPlaylist(
                          context,
                          newPlaylistId,
                          songToAdd,
                        );
                        GlassSuccessSnackBar.show(context, message: addResult);
                      }
                    } else if (songsToAdd != null && songsToAdd.isNotEmpty) {
                      if (context.mounted) {
                        final addResult = addSongsInCustomPlaylist(
                          context,
                          newPlaylistId,
                          songsToAdd,
                        );
                        GlassSuccessSnackBar.show(context, message: addResult);
                      }
                    } else {
                      if (context.mounted) GlassInfoSnackBar.show(context, message: result);
                    }
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  } else {
                    GlassErrorSnackBar.show(
                      context,
                      message: '${context.l10n!.provideIdOrNameError}.',
                    );
                  }
                },
                icon: const Icon(FluentIcons.add_20_filled),
                label: Text(context.l10n!.add),
              ),
            ],
          );
        },
      );
    },
  );
}

void showAddToPlaylistDialog(
  BuildContext context, {
  dynamic song,
  List<dynamic>? songs,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      final colorScheme = Theme.of(context).colorScheme;
      final folders = userPlaylistFolders.value
          .where(
            (folder) =>
                folder['playlists'] != null &&
                (folder['playlists'] as List).isNotEmpty,
          )
          .toList();
      final topLevelPlaylists = getPlaylistsNotInFolders();

      final hasAny =
          (folders.isNotEmpty) || (topLevelPlaylists.isNotEmpty);

      Widget buildContent() {
        if (!hasAny) {
          return GlassEmptyState(
            icon: FluentIcons.playlist_add_24_regular,
            title: context.l10n!.noCustomPlaylists,
            subtitle: context.l10n!.createYourFirstPlaylist,
            action: LiquidGlassAccentCard(
              radius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  showCreatePlaylistDialog(
                    context,
                    songToAdd: song,
                    songsToAdd: songs,
                  );
                },
                style: TextButton.styleFrom(foregroundColor: ultraDark),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(FluentIcons.add_24_regular, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n!.createPlaylist,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: ListView.builder(
            itemCount: folders.length + topLevelPlaylists.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              if (index < folders.length) {
                final folder = folders[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ExpansionTile(
                    collapsedBackgroundColor:
                        colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
                    backgroundColor:
                        colorScheme.surfaceContainerLowest.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: commonBarRadius,
                      side: BorderSide(color: glassBorder),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: commonBarRadius,
                      side: BorderSide(color: glassBorder),
                    ),
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    leading: LiquidGlassContainer(
                      radius: 12,
                      opacity: 0.06,
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        FluentIcons.folder_24_regular,
                        color: accentGreen,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      folder['name'] ?? '',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    children: [
                      for (final p in (folder['playlists'] as List? ?? []))
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            right: 16,
                          ),
                          child: DialogItem(
                            icon: FluentIcons.text_bullet_list_24_filled,
                            iconColor: accentGreen,
                            iconBgColor: glassBorder,
                            leading: _playlistArtworkLeading(p, colorScheme),
                            label: p['title'] ?? '',
                            onTap: () {
                              if (song != null) {
                                GlassSuccessSnackBar.show(
                                  context,
                                  message: addSongInCustomPlaylist(
                                    context,
                                    p['ytid'],
                                    song,
                                  ),
                                );
                              } else if (songs != null && songs.isNotEmpty) {
                                GlassSuccessSnackBar.show(
                                  context,
                                  message: addSongsInCustomPlaylist(
                                    context,
                                    p['ytid'],
                                    songs,
                                  ),
                                );
                              }
                              Navigator.pop(context);
                            },
                          ),
                        ),
                    ],
                  ),
                );
              }

              final playlistIndex = index - folders.length;
              final playlist = topLevelPlaylists[playlistIndex];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: DialogItem(
                  icon: FluentIcons.text_bullet_list_24_filled,
                  iconColor: accentGreen,
                  iconBgColor: glassBorder,
                  leading: _playlistArtworkLeading(playlist, colorScheme),
                  label: playlist['title'] ?? '',
                  onTap: () {
                    if (song != null) {
                      GlassSuccessSnackBar.show(
                        context,
                        message: addSongInCustomPlaylist(
                          context,
                          playlist['ytid'],
                          song,
                        ),
                      );
                    } else if (songs != null && songs.isNotEmpty) {
                      GlassSuccessSnackBar.show(
                        context,
                        message: addSongsInCustomPlaylist(
                          context,
                          playlist['ytid'],
                          songs,
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
        );
      }

      return GlassAlertDialog(
        icon: Icon(
          FluentIcons.album_add_24_filled,
          color: accentGreen,
          size: 32,
        ),
        title: context.l10n!.addToPlaylist,
        content: buildContent(),
        actions: [
          GlassDialogAction.outlined(
            label: context.l10n!.cancel,
            onPressed: () => Navigator.pop(context),
          ),
          GlassDialogAction.filled(
            label: context.l10n!.addPlaylist,
            onPressed: () {
              Navigator.pop(context);
              showCreatePlaylistDialog(
                context,
                songToAdd: song,
                songsToAdd: songs,
              );
            },
          ),
        ],
      );
    },
  );
}

Widget? _playlistArtworkLeading(dynamic playlist, ColorScheme colorScheme) {
  if (playlist is! Map) return null;
  final image = playlist['image']?.toString().trim();
  if (image == null || image.isEmpty) return null;

  Widget fallback() => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: colorScheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      FluentIcons.text_bullet_list_24_filled,
      color: colorScheme.tertiary,
      size: 22,
    ),
  );

  try {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image(
        image: ArtworkProvider.get(image),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  } catch (_) {
    return null;
  }
}
