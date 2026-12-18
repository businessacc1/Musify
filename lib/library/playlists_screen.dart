import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/theme/app_typography.dart';

/// Playlists Screen für Spotifree v4.0.0
/// Liquid Glass Design mit Liste von Playlists und Swipe-Actions
class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColorScheme = liquidGlassColorScheme(
      Theme.of(context).colorScheme,
      Theme.of(context).brightness,
    );

    // Dummy-Playlists-Daten
    final List<PlaylistItem> playlists = [
      const PlaylistItem(
        title: 'Chill Vibes',
        songCount: 24,
        coverUrl: 'https://picsum.photos/seed/playlist1/400/400',
      ),
      const PlaylistItem(
        title: 'Workout Mix',
        songCount: 15,
        coverUrl: 'https://picsum.photos/seed/playlist2/400/400',
      ),
      const PlaylistItem(
        title: 'Late Night Feel',
        songCount: 32,
        coverUrl: 'https://picsum.photos/seed/playlist3/400/400',
      ),
      const PlaylistItem(
        title: 'Focus Study',
        songCount: 18,
        coverUrl: 'https://picsum.photos/seed/playlist4/400/400',
      ),
    ];

    return Scaffold(
      backgroundColor: effectiveColorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: effectiveColorScheme.primary,
        title: const Text(
          'Playlists',
          style: TextStyle(
            fontFamily: AppType.fontDisplay,
            fontWeight: FontWeight.w700,
            fontSize: AppType.sizeScreenTitle,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: effectiveColorScheme.onSurfaceVariant),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // Neue Playlist FAB-Bereich
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildAddPlaylistButton(context, effectiveColorScheme),
            ),
          ),
          // Playlists Liste
          _buildPlaylistsList(playlists, effectiveColorScheme),
        ],
      ),
    );
  }

  /// Button für neue Playlist
  Widget _buildAddPlaylistButton(
      BuildContext context, ColorScheme effectiveColorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.fromBorderSide(
          BorderSide(color: accentGreen, width: 1),
        ),
      ),
      child: TextButton.icon(
        onPressed: () {
          // Neue Playlist erstellen
        },
        icon: Icon(Icons.add,
            color: accentGreen, size: 24),
        label: Text(
          'New Playlist',
          style: TextStyle(
            color: accentGreen,
            fontFamily: AppType.fontBody,
            fontSize: AppType.sizeBody,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  /// Playlists Liste
  Widget _buildPlaylistsList(
      List<PlaylistItem> playlists, ColorScheme effectiveColorScheme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: playlists.length,
      itemBuilder: (context, index) => _buildPlaylistItem(
          context, effectiveColorScheme, playlists[index]),
    );
  }

  /// Einzelnes Playlist-Item
  Widget _buildPlaylistItem(
      BuildContext context, ColorScheme effectiveColorScheme, PlaylistItem playlist) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: effectiveColorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.fromBorderSide(
          BorderSide(color: glassBorder, width: 1),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              fit: BoxFit.cover,
              image: NetworkImage(playlist.coverUrl),
            ),
          ),
        ),
        title: Text(
          playlist.title,
          style: TextStyle(
            fontFamily: AppType.fontDisplay,
            fontWeight: FontWeight.w500,
            fontSize: AppType.sizeTitleSmall,
            color: effectiveColorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          '${playlist.songCount} songs',
          style: TextStyle(
            fontFamily: AppType.fontBody,
            fontSize: AppType.sizeCaption,
            color: effectiveColorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(Icons.more_vert,
            color: effectiveColorScheme.onSurfaceVariant,
            size: 20),
        onTap: () {
          // Playlist öffnen
        },
      ),
    );
  }
}

/// Playlist-Item-Datenmodell
class PlaylistItem {
  final String title;
  final int songCount;
  final String coverUrl;

  const PlaylistItem({
    required this.title,
    required this.songCount,
    required this.coverUrl,
  });
}