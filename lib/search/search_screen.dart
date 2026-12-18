import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/theme/app_typography.dart';

/// Search Screen für Spotifree v4.0.0
/// Liquid Glass Design mit Suchleiste und Filter-Chips
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColorScheme = liquidGlassColorScheme(
      Theme.of(context).colorScheme,
      Theme.of(context).brightness,
    );

    return Scaffold(
      backgroundColor: effectiveColorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: effectiveColorScheme.primary,
        title: const Text(
          'Search',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Suchleiste mit Liquid Glass Effekt
            _buildSearchBar(context, effectiveColorScheme),

            const SizedBox(height: 32),

            // Filter-Chips als Pillen
            _buildFilterChips(context, effectiveColorScheme),

            const SizedBox(height: 32),

            // Suchergebnisse
            _buildSearchResults(context, effectiveColorScheme),
          ],
        ),
      ),
    );
  }

  /// Suchleiste mit Glas-Effekt
  Widget _buildSearchBar(
      BuildContext context, ColorScheme effectiveColorScheme) {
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
                hintText: 'Search',
                hintStyle: TextStyle(
                  color: placeholderTextColor,
                  fontFamily: AppType.fontBody,
                  fontSize: AppType.sizeTitleSmall,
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

  /// Filter-Chips als Pillen
  Widget _buildFilterChips(
      BuildContext context, ColorScheme effectiveColorScheme) {
    final List<String> filters = ['All', 'Songs', 'Albums', 'Playlists'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(filters.length, (index) {
          final isSelected = index == 0; // Standardmäßig 'All' selektiert
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                filters[index],
                style: TextStyle(
                  color: isSelected ? accentGreen : effectiveColorScheme.onSurfaceVariant,
                  fontFamily: AppType.fontBody,
                  fontSize: AppType.sizeCaption,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: accentGreen.withValues(alpha: 0.15),
              color: WidgetStateProperty.all(effectiveColorScheme.surfaceContainerLow),
              side: BorderSide(
                color: isSelected ? accentGreen : glassBorder,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (selected) {
                // Filter-Logik
              },
            ),
          );
        }),
      ),
    );
  }

  /// Suchergebnisse in Glas-Karten
  Widget _buildSearchResults(
      BuildContext context, ColorScheme effectiveColorScheme) {
    // Dummy-Daten für Suchergebnisse
    final List<SearchResult> results = [
      const SearchResult(
        title: 'Blinding Lights',
        artist: 'The Weeknd',
        album: 'After Hours',
        duration: '3:35',
        coverUrl:
            'https://picsum.photos/seed/music1/400/400',
      ),
      const SearchResult(
        title: 'Bad Guy',
        artist: 'Billie Eilish',
        album: 'When We All Fall Asleep, Where Do We Go?',
        duration: '3:14',
        coverUrl:
            'https://picsum.photos/seed/music2/400/400',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: results
          .map((result) => _buildSearchResultCard(context, effectiveColorScheme, result))
          .toList(),
    );
  }

  /// Einzelnes Suchergebnis-Karte
  Widget _buildSearchResultCard(
      BuildContext context, ColorScheme effectiveColorScheme, SearchResult result) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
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
              // Cover-Image mit Glas-Effekt
              image: DecorationImage(
                fit: BoxFit.cover,
                image: NetworkImage(result.coverUrl),
              ),
            ),
          ),
          title: Text(
            result.title,
            style: TextStyle(
              fontFamily: AppType.fontDisplay,
              fontWeight: FontWeight.w600,
              fontSize: AppType.sizeTitleSmall,
              color: effectiveColorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            result.artist,
            style: TextStyle(
              fontFamily: AppType.fontBody,
              fontSize: AppType.sizeCaption,
              color: effectiveColorScheme.onSurfaceVariant,
            ),
          ),
          trailing: Text(
            result.duration,
            style: TextStyle(
              fontFamily: AppType.fontBody,
              fontSize: AppType.sizeCaption,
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

/// Suchergebnis-Datenmodell
class SearchResult {
  final String title;
  final String artist;
  final String album;
  final String duration;
  final String coverUrl;

  const SearchResult({
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.coverUrl,
  });
}