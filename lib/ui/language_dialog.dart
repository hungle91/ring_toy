import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/settings.dart';
import 'components/app_dialog.dart';
import 'components/app_row.dart';
import 'tokens.dart';

/// The name of the language of [locale], or of following the phone for `null`.
String languageName(Locale? locale, AppLocalizations l10n) =>
    switch (locale?.languageCode) {
      'vi' => l10n.languageVi,
      'en' => l10n.languageEn,
      _ => l10n.languageSystem,
    };

/// Opens the list of languages. A tap on one sets it and closes the list.
Future<void> showLanguageDialog(BuildContext context, Settings settings) =>
    showAppDialog<void>(
      context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final current = settings.locale;
        return AppDialog(
          title: l10n.language,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final locale in const [null, Locale('vi'), Locale('en')])
                AppRow(
                  label: languageName(locale, l10n),
                  selected: locale == current,
                  trailing: locale == current
                      ? const Icon(
                          Icons.check_rounded,
                          size: AppSize.icon,
                          color: AppColors.action,
                        )
                      : const SizedBox.square(dimension: AppSize.icon),
                  onPressed: () {
                    Navigator.pop(context);
                    settings.locale = locale;
                  },
                ),
            ],
          ),
        );
      },
    );
