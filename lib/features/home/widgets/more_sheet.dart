import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/widgets/budget_dialog.dart';

/// Bottom sheet behind the "More" quick action.
Future<void> showMoreSheet(BuildContext context) {
  final deps = AppScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ListenableBuilder(
        listenable: deps.settings,
        builder: (builderContext, _) {
          final l10n = AppLocalizations.of(builderContext);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: Text(l10n.monthlyBudget),
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (context.mounted) {
                    showBudgetDialog(context);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l10n.language),
                trailing: Text(
                  deps.settings.locale.languageCode == 'vi'
                      ? 'Tiếng Việt'
                      : 'English',
                ),
                onTap: deps.settings.toggleLocale,
              ),
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: Text(l10n.loadDemo),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  try {
                    final n = await deps.seedDemoData();
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.demoLoaded(n))),
                      );
                    }
                  } on Exception catch (e) {
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.demoFailed('$e'))),
                      );
                    }
                  }
                },
              ),
            ],
          );
        },
      ),
    ),
  );
}
