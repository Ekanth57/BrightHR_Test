import 'package:flutter/material.dart';
import 'package:tech_task/core/localization/l10n.dart';

/// Language selector widget for testing localization
class LanguageSelector extends StatelessWidget {
  final ValueChanged<Locale> onLocaleChanged;
  final Locale currentLocale;

  const LanguageSelector({
    super.key,
    required this.onLocaleChanged,
    required this.currentLocale,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.language_rounded),
      tooltip: 'Change Language',
      onSelected: onLocaleChanged,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: const Locale('en', ''),
          child: Row(
            children: [
              const Text('🇺🇸'),
              const SizedBox(width: 8),
              const Text('English'),
              if (currentLocale.languageCode == 'en')
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check, size: 16),
                ),
            ],
          ),
        ),
        PopupMenuItem(
          value: const Locale('es', ''),
          child: Row(
            children: [
              const Text('🇪🇸'),
              const SizedBox(width: 8),
              const Text('Español'),
              if (currentLocale.languageCode == 'es')
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check, size: 16),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
