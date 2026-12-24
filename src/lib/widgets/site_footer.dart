import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../localization/localization.dart';

/// Rodapé: ano, com o que o site é feito e o link para o código-fonte dele,
/// que também é uma amostra de trabalho.
class SiteFooter extends StatelessWidget {
  final AppLocalizations strings;

  const SiteFooter({super.key, required this.strings});

  static final Uri _codigoFonte = Uri.parse('https://github.com/Adrianogba/adrianogba.github.io');

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant, height: 1.6);

    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Divider(color: tema.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text('© ${DateTime.now().year} Adriano Pontes', style: estilo),
              Text('·', style: estilo),
              Text(strings.get('footerMadeWith'), style: estilo),
              Text('·', style: estilo),
              Link(
                uri: _codigoFonte,
                target: LinkTarget.blank,
                builder: (context, abrir) => InkWell(
                  onTap: abrir,
                  borderRadius: BorderRadius.circular(4),
                  child: Text(
                    strings.get('footerSource'),
                    style: estilo?.copyWith(color: tema.colorScheme.primary, decoration: TextDecoration.underline, decorationColor: tema.colorScheme.primary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
