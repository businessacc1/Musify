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
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/constants/app_constants.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/main.dart';
import 'package:musify/services/settings_manager.dart';
import 'package:musify/theme/app_typography.dart';
import 'package:musify/widgets/mini_player_bottom_space.dart';

/// Standalone page wrapper around [EqualizerSection]. The settings page
/// embeds the section directly; this stays for any direct navigation.
class EqualizerPage extends StatelessWidget {
  const EqualizerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(context.l10n!.equalizer),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: const SingleChildScrollView(
        padding: commonSingleChildScrollViewPadding,
        child: Column(
          children: [EqualizerSection(), MiniPlayerBottomSpace()],
        ),
      ),
    );
  }
}

/// Equalizer controls without their own scaffold or scroll view, so they
/// can sit inside the settings list. Clean rows only, no boxes/cards.
class EqualizerSection extends StatefulWidget {
  const EqualizerSection({super.key});

  @override
  State<EqualizerSection> createState() => _EqualizerSectionState();
}

class _EqualizerSectionState extends State<EqualizerSection> {
  AndroidEqualizerParameters? _params;
  List<double> _gains = [];
  bool _enabled = equalizerEnabled.value;
  bool _isLoading = true;
  String? _activePreset;

  static const List<String> _presetIds = [
    'balanced',
    'bassBoost',
    'trebleBoost',
    'vocal',
    'rock',
    'pop',
    'electronic',
  ];

  String _getPresetLocalizedName(BuildContext context, String presetId) {
    switch (presetId) {
      case 'balanced':
        return context.l10n!.equalizerPresetBalanced;
      case 'bassBoost':
        return context.l10n!.equalizerPresetBassBoost;
      case 'trebleBoost':
        return context.l10n!.equalizerPresetTrebleBoost;
      case 'vocal':
        return context.l10n!.equalizerPresetVocal;
      case 'rock':
        return context.l10n!.equalizerPresetRock;
      case 'pop':
        return context.l10n!.equalizerPresetPop;
      case 'electronic':
        return context.l10n!.equalizerPresetElectronic;
      default:
        return presetId;
    }
  }

  // Get preset gains for the current number of bands, clamped to
  // the device range so UI state and label never exceed it (A10).
  List<double> _getPresetGains(String preset) {
    final params = _params;
    final bandCount = params?.bands.length ?? 0;
    if (params == null || bandCount == 0) return [];

    // Normalize band index to 0-1 range for frequency distribution
    return List<double>.generate(bandCount, (i) {
      final position = bandCount > 1 ? i / (bandCount - 1) : 0.0;

      switch (preset) {
        case 'balanced':
          return 0.0;
        case 'bassBoost':
          if (position < 0.33) return 8.0;
          if (position < 0.66) return 3.0;
          return -2.0;
        case 'trebleBoost':
          if (position < 0.33) return -2.0;
          if (position < 0.66) return 2.0;
          return 8.0;
        case 'vocal':
          if (position < 0.2) return 2.0;
          if (position < 0.5) return 6.0;
          if (position < 0.8) return 4.0;
          return 1.0;
        case 'rock':
          if (position < 0.25) return 7.0;
          if (position < 0.5) return 2.0;
          if (position < 0.75) return 4.0;
          return 6.0;
        case 'pop':
          if (position < 0.3) return 3.0;
          if (position < 0.6) return 4.0;
          return 2.0;
        case 'electronic':
          if (position < 0.2) return 9.0;
          if (position < 0.5) return -1.0;
          if (position < 0.8) return 3.0;
          return 7.0;
        default:
          return 0.0;
      }
    }).map((gain) => gain.clamp(params.minDecibels, params.maxDecibels)).toList();
  }

  Future<void> _applyPreset(String preset) async {
    final presetGains = _getPresetGains(preset);
    if (presetGains.isEmpty) return;
    for (var i = 0; i < presetGains.length; i++) {
      await audioHandler.setEqualizerBandGain(i, presetGains[i]);
    }
    if (!mounted) return;
    setState(() {
      _gains = presetGains;
      _activePreset = preset;
    });
  }

  Future<void> _resetBands() async {
    final params = _params;
    if (params == null) return;
    await audioHandler.resetEqualizerBands();
    if (!mounted) return;
    setState(() {
      _gains = List<double>.filled(params.bands.length, 0);
      _activePreset = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadEqualizer();
  }

  Future<void> _loadEqualizer() async {
    try {
      final params = await audioHandler.getEqualizerParameters();
      if (!mounted) return;
      setState(() {
        _params = params;
        _gains = params == null
            ? <double>[]
            : params.bands
                  .map(
                    (band) =>
                        band.gain.clamp(params.minDecibels, params.maxDecibels),
                  )
                  .toList();
        _enabled = equalizerEnabled.value;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      logger.log(
        'Failed to load equalizer',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _retryLoad() {
    setState(() => _isLoading = true);
    _loadEqualizer();
  }

  String _formatFrequency(double hz) {
    if (hz >= 1000) {
      return hz >= 10000
          ? '${(hz / 1000).toStringAsFixed(0)} kHz'
          : '${(hz / 1000).toStringAsFixed(1)} kHz';
    }
    return '${hz.round()} Hz';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 72,
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    final params = _params;
    if (params == null || params.bands.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n!.equalizerInitFailed,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: _retryLoad,
              child: Text(context.l10n!.retry),
            ),
          ],
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final subLabelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Enable row, same clean style as the other settings rows.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              // Aligns the label with the other settings row labels
              // (icon 28 + gap 14) without repeating the header icon.
              const SizedBox(width: 42),
              Expanded(
                child: Text(
                  context.l10n!.equalizerEnable,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppType.sizeListTitle,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  FluentIcons.arrow_clockwise_24_regular,
                  size: 20,
                ),
                tooltip: context.l10n!.equalizerResetBands,
                visualDensity: VisualDensity.compact,
                onPressed: _resetBands,
              ),
              Switch(
                value: _enabled,
                onChanged: (value) async {
                  await audioHandler.setEqualizerEnabled(value);
                  if (!mounted) return;
                  setState(() => _enabled = value);
                },
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 0.6,
          indent: 46,
          color: colorScheme.outline.withValues(alpha: 0.18),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(context.l10n!.equalizerPresets, style: subLabelStyle),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetIds.map((presetId) {
              final isActive = _activePreset == presetId;
              return ChoiceChip(
                label: Text(
                  _getPresetLocalizedName(context, presetId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                selected: isActive,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                selectedColor: const Color(0xFF02CD41),
                side: BorderSide(
                  color: isActive
                      ? Colors.transparent
                      : colorScheme.outline.withValues(alpha: 0.25),
                ),
                labelStyle: TextStyle(
                  fontSize: AppType.sizeBodySmall,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.black : colorScheme.onSurface,
                ),
                onSelected: (_) => _applyPreset(presetId),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(context.l10n!.equalizerBands, style: subLabelStyle),
        ),
        const SizedBox(height: 4),
        // Compact band rows: frequency, slider, gain. The slider theme is
        // pinned here so the taller settings sliders do not blow this up.
        SliderTheme(
          data: Theme.of(context).sliderTheme.copyWith(
            trackHeight: 4,
            thumbSize: WidgetStateProperty.all(const Size(10, 26)),
          ),
          child: Column(
            children: List.generate(params.bands.length, (index) {
              final band = params.bands[index];
              final gain = index < _gains.length
                  ? _gains[index]
                  : band.gain;
              final min = params.minDecibels;
              final max = params.maxDecibels;
              final safeGain = max > min ? gain.clamp(min, max) : min;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      child: Text(
                        _formatFrequency(band.centerFrequency),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppType.sizeBodySmall,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: safeGain,
                        min: min,
                        max: max,
                        // divisions-Guard: ungueltiger Bereich darf
                        // nicht asserten (A10).
                        divisions: max > min
                            ? ((max - min) * 2).round().clamp(1, 200)
                            : null,
                        onChanged: max > min
                            ? (value) {
                                setState(() {
                                  if (index < _gains.length) {
                                    _gains[index] = value;
                                  }
                                  _activePreset = null;
                                });
                              }
                            : null,
                        label: '${safeGain.toStringAsFixed(1)} dB',
                        onChangeEnd: (value) =>
                            audioHandler.setEqualizerBandGain(index, value),
                      ),
                    ),
                    SizedBox(
                      width: 58,
                      child: Text(
                        '${safeGain.toStringAsFixed(1)} dB',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: AppType.sizeCaption,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
