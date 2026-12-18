import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/theme/app_typography.dart';

/// Library Screen für Spotifree v4.0.0
/// Liquid Glass Design mit Tab-Navigation: Songs, Alben, Künstler, Playlists
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColorScheme = liquidGlassColorScheme(
      Theme.of(context).colorScheme,
      Theme.of(context).brightness,
    );

    // Library Tabs
    final List<LibraryTab> tabs = const [
      LibraryTab(icon: Icons.music_note, label: 'Songs', route: '/library/songs'),
      LibraryTab(icon: Icons.album, label: 'Albums', route: '/library/albums'),
      LibraryTab(icon: Icons.people, label: 'Artists', route: '/library/artists'),
      LibraryTab(icon: Icons.playlist_play, label: 'Playlists', route: '/library/playlists'),
    ];

    return Scaffold(
      backgroundColor: effectiveColorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: effectiveColorScheme.primary,
        title: const Text(
          'Library',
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
        actions: [
          IconButton(
            icon: Icon(Icons.tune,
                color: effectiveColorScheme.onSurfaceVariant),
            tooltip: 'Sortieren',
            onPressed: () {
              // Sortier-Logik
            },
          ),
          IconButton(
            icon: Icon(Icons.filter_list,
                color: effectiveColorScheme.onSurfaceVariant),
            tooltip: 'Filter',
            onPressed: () {
              // Filter-Logik
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: tabs.length,
        child: Column(
          children: [
            // Tab-Leiste mit Liquid Glass Stil
            Container(
              color: effectiveColorScheme.surfaceContainerLow,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: accentGreen,
                      width: 2,
                    ),
                  ),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(20),
                    right: Radius.circular(20),
                  ),
                ),
                labelColor: accentGreen,
                unselectedLabelColor: effectiveColorScheme.onSurfaceVariant,
                labelStyle: TextStyle(
                  fontFamily: AppType.fontBody,
                  fontSize: AppType.sizeBody,
                  fontWeight: FontWeight.w600,
                ),
                tabs: tabs.map((tab) => _buildTab(tab, effectiveColorScheme)).toList(),
              ),
            ),
            const Divider(
              height: 1,
              color: glassBorder,
            ),
            // Tab-Inhalt
            Expanded(
              child: TabBarView(
                children: tabs.map((tab) => _buildTabContent(context, tab, effectiveColorScheme)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Einzelnen Tab bauen
  Widget _buildTab(LibraryTab tab, ColorScheme effectiveColorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tab.icon,
              color: tab.route == '/library/playlists' ? accentGreen : effectiveColorScheme.onSurfaceVariant,
              size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Tab-Inhalt bauen
  Widget _buildTabContent(BuildContext context, LibraryTab tab, ColorScheme effectiveColorScheme) {
    switch (tab.route) {
      case '/library/songs':
        return _buildSongsGrid(context, effectiveColorScheme);
      case '/library/albums':
        return _buildSongsGrid(context, effectiveColorScheme);
      case '/library/artists':
        return _buildSongsGrid(context, effectiveColorScheme);
      case '/library/playlists':
        return const Center(child: Text('Playlists'));
      default:
        return const Center(child: Text('Library Content'));
    }
  }

  /// Songs Grid anzeigen
  Widget _buildSongsGrid(BuildContext context, ColorScheme effectiveColorScheme) {
    return CustomScrollView(
      slivers: [
        // Suchleiste innerhalb Library
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildSearchBar(context, effectiveColorScheme),
          ),
        ),
        // Songs Liste
        _buildSongList(context, effectiveColorScheme),
      ],
    );
  }

  /// Suchleiste für Library
  Widget _buildSearchBar(BuildContext context, ColorScheme effectiveColorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: searchFieldBackground,
        borderRadius: BorderRadius.circular(30),
        border: Border.fromBorderSide(
          BorderSide(color: glassBorder, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 56,
      child: Row(
        children: [
          Icon(Icons.search,
              color: searchIconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search in Library',
                hintStyle: TextStyle(
                  color: placeholderTextColor,
                  fontFamily: AppType.fontBody,
                  fontSize: AppType.sizeBody,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  /// Songs Liste
  Widget _buildSongList(BuildContext context, ColorScheme effectiveColorScheme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10, // Dummy-Daten
      itemBuilder: (context, index) => _buildSongListItem(context, effectiveColorScheme, index),
    );
  }

  /// Einzelnes Songs List-Item
  Widget _buildSongListItem(BuildContext context, ColorScheme effectiveColorScheme, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: effectiveColorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(
            BorderSide(color: glassBorder, width: 1),
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey[800],
            ),
          ),
          title: Text(
            'Song ${index + 1}',
            style: TextStyle(
              fontFamily: AppType.fontDisplay,
              fontWeight: FontWeight.w500,
              fontSize: AppType.sizeBody,
              color: effectiveColorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            'Artist Name',
            style: TextStyle(
              fontFamily: AppType.fontBody,
              fontSize: AppType.sizeCaptionSmall,
              color: effectiveColorScheme.onSurfaceVariant,
            ),
          ),
          trailing: Text(
            '3:45',
            style: TextStyle(
              fontFamily: AppType.fontBody,
              fontSize: AppType.sizeCaptionSmall,
              color: effectiveColorScheme.onSurfaceVariant,
            ),
          ),
          onTap: () {
            // Song abspielen
          },
        ),
      ),
    );
  }
}

/// Library Tab Datenmodell
class LibraryTab {
  final IconData icon;
  final String label;
  final String route;

  const LibraryTab({
    required this.icon,
    required this.label,
    required this.route,
  });
}