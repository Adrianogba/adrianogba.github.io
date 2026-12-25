import 'package:flutter/material.dart';

import '../localization/localization.dart';

/// Rodapé com o ano e o nome.
class SiteFooter extends StatelessWidget {
  final AppLocalizations strings;

  const SiteFooter({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Divider(color: tema.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text('© ${DateTime.now().year} Adriano Pontes', style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
