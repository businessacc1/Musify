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
import 'package:material_ui/material_ui.dart';
import 'package:musify/extensions/l10n.dart';
import 'package:musify/theme/app_typography.dart';
import 'package:musify/theme/liquid_glass.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    this.confirmationMessage,
    required this.submitMessage,
    required this.onCancel,
    required this.onSubmit,
    this.isDangerous = false,
  });
  final String? confirmationMessage;
  final String submitMessage;
  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;
  final bool isDangerous;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: LiquidGlassContainer(
        radius: 24,
        opacity: 1.0, // fully opaque dialog
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDangerous
                  ? FluentIcons.warning_24_regular
                  : FluentIcons.question_circle_24_regular,
              color: isDangerous ? colorScheme.error : accentGreen,
              size: 32,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n!.confirmation,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: AppType.sizeTitleMedium,
              ),
            ),
            if (confirmationMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                confirmationMessage!,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                LiquidGlassContainer(
                  radius: 12,
                  opacity: 0.06,
                  padding: EdgeInsets.zero,
                  child: TextButton(
                    onPressed: onCancel,
                    style: AppButtons.text(
                      foregroundColor: colorScheme.onSurface,
                    ),
                    child: Text(
                      context.l10n!.cancel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                LiquidGlassAccentCard(
                  radius: 12,
                  padding: EdgeInsets.zero,
                  child: TextButton(
                    onPressed: onSubmit,
                    style: AppButtons.text(
                      foregroundColor: isDangerous
                          ? colorScheme.error
                          : ultraDark,
                    ),
                    child: Text(
                      submitMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
