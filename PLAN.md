# Musify Runde 2: Funktionen & Redesign - Fortschrittsplan

## Update-Sicherheit des Forks

Dieser Branch (`businessacc1-features-runde-2-funktionen`) enthaelt alle Aenderungen der "Runde 2". Um kuenftige Upstream-Updates (gokadzev/Musify) sauber einzuspielen:

```bash
# 1. Upstream remote hinzufuegen (einmalig)
git remote add upstream https://github.com/gokadzev/Musify.git

# 2. Upstream-Updates auf master holen
git fetch upstream
git checkout master
git merge upstream/master

# 3. Feature-Branch aktualisieren
git checkout businessacc1-features-runde-2-funktionen
git rebase master
# (oder: git merge master)
```

Falls ein Upstream-Update Konflikte verursacht, die nicht automatisch loesbar sind, wird das ausdruecklich gemeldet.

---

## Abschnitt A: Funktionen

### A1. Crossfade mit adaptiver Ueberlappung (10s / 35s) - ERLEDIGT
- [x] Einstellung `crossfadeEnabled` + `crossfadeDurationSeconds` in settings_manager.dart
- [x] Crossfade-Logik in audio_service.dart (zweiter AudioPlayer fuer naechsten Song, Volume-Fading)
- [x] UI in settings_page.dart (Switch + Dauer +/- Buttons)
- [x] l10n Strings in app_en.arb

### A2. Preloading naechste 2 Songs - BEREITS VORHANDEN
- [x] `_preloadUpcomingSongs()` mit `_queueLookahead = 3` existiert bereits
- [ ] Auf 2 Songs reduzieren falls gewuenscht

### A3. Einfacher EQ - BEREITS VORHANDEN
- [x] equalizer_page.dart mit 7 Presets (Balanced, Bass Boost, Treble Boost, Vocal, Rock, Pop, Electronic)
- [x] Enable/Disable + einzelne Band-Slider mit dB-Anzeige
- [x] AndroidEqualizer in audio_service.dart verdrahtet

### A4. Streichgesten - ERLEDIGT
- [x] oben->unten minimiert Song (now_playing_page.dart: GestureDetector onVerticalDragEnd -> Navigator.pop)
- [x] rechts->links loescht aus Playlist (playlist_page.dart: Dismissible endToStart mit Delete-Icon)

### A5. Playlists bearbeiten / Songs umbenennen
- [ ] Vorhanden: rename_song_dialog.dart, edit_playlist_dialog.dart

### A6. Queue per Drag&Drop - BEREITS VORHANDEN
- [x] ReorderableListView mit ReorderableDragStartListener in queue_list_view.dart
- [x] reorderQueueById im audio_service

### A7. Homescreen-Widgets
- [ ] Android Widget in android/

### A5. Playlists bearbeiten / Songs umbenennen - BEREITS VORHANDEN
- [x] RenameSongDialog (song_bar.dart) + renameSongInPlaylist/renameSongInLikedSongs
- [x] EditPlaylistDialog (playlist_page.dart)

### A8. Shuffle/Repeat-Verbesserungen - BEREITS VORHANDEN
- [x] Shuffle-Button + Repeat-Button (none/one/all) in now_playing_controls.dart
- [x] shuffleNotifier / repeatNotifier in settings_manager.dart persistiert

### A9. Beatmatching/DJ-Transition (optional, API-Key noetig)
- [ ] Spaeter

### A10. Akkuschonung (Battery Saver) - ERLEDIGT
- [x] settings_manager.dart: batterySaverEnabled (Hive-persistiert)
- [x] audio_service.dart: Preloading-Lookahead 3 -> 1 bei aktivem Schoner (Preloading bleibt aktiv)
- [x] now_playing_page.dart: reines Schwarz (#000000) bei aktivem Schoner (OLED)
- [x] settings_page.dart + app_en.arb: Schalter + Strings
- [x] `batterySaverEnabled` Schalter in settings_manager.dart + settings_page.dart
- [x] Preloading-Lookahead wird bei aktivem Akku-Schoner von 3 auf 1 reduziert (Funktion bleibt aktiv, weniger Netzwerk)
- [x] Now-Playing-Hintergrund wird bei aktivem Akku-Schoner auf reines Schwarz (#000000) gesetzt (OLED-sparend)
- [x] Alle Wiedergabe-Features (Crossfade, EQ, Preloading) bleiben voll aktiv
- [x] l10n Strings batterySaver / batterySaverDescription

---

## Abschnitt B: Einstellungen - ERLEDIGT (Commit 2dfa6773)
- [x] Show audio quality badge entfernt (nur UI; Notifier in settings_manager bleibt fuer now_playing_artwork)
- [x] Use proxy entfernt
- [x] Show lokal files entfernt
- [x] Neue Sektion "Statistiken" (Jahresgesamt-Minuten + Top 3 Songs des Jahres)

## Abschnitt C: Now-Playing-Leiste - ERLEDIGT (Commit 70a48d54)

## Abschnitt D: Visuelles Redesign - IN ARBEIT
- [x] Ultra-Dark #09090B als Dark-Hintergrund (app_themes.dart)
- [x] Gold/Bernstein Default-Akzent (0xFFFFB300) in settings_manager.dart
- [x] Inter (Display) / Plus Jakarta Sans (Body) als fontFamily im Theme
- [x] Startseite: "Spotifake by Lars" im AppBar
- [x] Schwebende Nav-Pille (bottom_navigation_page.dart: Padding + ClipRRect 28px, halbtransparente NavBar)
- [x] Glassmorphism Mini-Player (mini_player.dart: BackdropFilter blur + halbtransparente Oberflaeche)
- [x] Hero-Banner (home_page.dart: Gold-Rot-Verlauf mit Spotifake by Lars)
- [x] Rot als sekundaerer Akzent (0xFFE53935 im Hero-Banner)
- [x] Keine Stern-Icons (nirgends im lib/ vorhanden)
- [x] Dekorative Stern-/Blob-Formen entfernt (Design-Korrektur): StarBorder um Play-Button in now_playing_controls.dart jetzt Kreis; Cookie-/Clover-Formen in custom_bar.dart, playlist_bar.dart, radio_station_card.dart, wrapped_page.dart durch schlichte runde Container ersetzt; StarBorder-ClipPaths in playlist_hero_artwork.dart + playlist_folder_page.dart durch abgerundete Rechtecke ersetzt; ungenutzte Dateien lib/widgets/shapes/* geloescht
- [x] AUSNAHME: wellige Fortschrittsanzeige (_WavyProgressPainter) im Mini-Player BLEIBT erhalten
- [ ] Karussells (horizontale Listen existieren bereits als Karussell-artige Reihen)
- [ ] Hero-Banner + Karussells
- [ ] Keine Stern-Icons
- [x] Like-Button entfernt (bottom_actions_row.dart inkl. State/Listener)
- [x] Sleep-Timer entfernt (Button + Dialog + Hilfsfunktion)
- [x] Add-to-playlist jetzt Plus-Icon (add_24_regular)
- [x] Download-Icon vereinfacht (arrow_download / arrow_down)
- [x] Queue-Button jetzt immer sichtbar (auch LargeScreen)
- [x] Show audio quality badge entfernt (settings_page.dart; Notifier bleibt in settings_manager + now_playing_artwork bestehen, nur UI entfernt)
- [x] Use proxy entfernt (settings_page.dart)
- [x] Show lokal files entfernt (settings_page.dart)
- [x] Neue Sektion "Statistiken" via listening_stats_service (Jahresgesamt-Minuten + Top 3 Songs des Jahres)

## Abschnitt C: Now-Playing-Leiste
- [ ] Like weg
- [ ] Queue ueberarbeiten
- [ ] Add-to-playlist = Plus-Icon
- [ ] Sleep-Timer weg
- [ ] Download-Icon einfacher

## Abschnitt D-F: Visuelles Redesign
- [ ] Ultra-Dark #09090B
- [ ] Gold/Bernstein+Rot Akzente
- [ ] Glassmorphism
- [ ] Schwebende Nav-Pille
- [ ] Hero-Banner, Karussells
- [ ] "Spotifake" + "by Lars"
- [ ] Inter/Plus Jakarta Sans

---

## Letzte Aenderungen
- 2026-12-14: Akku-Schoner implementiert (settings_manager.dart, audio_service.dart Preloading-Drosselung, now_playing_page.dart schwarzer Hintergrund, settings_page.dart Schalter)
- 2026-12-14: Queue-Drag&Drop geprueft - bereits vorhanden (ReorderableListView)
- 2026-12-14: Streichgesten implementiert (now_playing_page.dart Swipe-down, playlist_page.dart Dismissible)
- 2026-12-14: EQ geprueft - bereits vollstaendig vorhanden (Presets + Slider)
- 2026-12-14: Crossfade implementiert (settings_manager.dart, audio_service.dart, settings_page.dart, app_en.arb)
- Branch erstellt: `businessacc1-features-runde-2-funktionen`
- PLAN.md initialisiert
