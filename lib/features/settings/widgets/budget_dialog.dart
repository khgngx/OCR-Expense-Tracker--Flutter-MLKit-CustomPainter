import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../l10n/app_localizations.dart';

/// Asks for the monthly budget (VND) and stores it in the settings.
Future<void> showBudgetDialog(BuildContext context) async {
  final settings = AppScope.of(context).settings;
  final result = await showDialog<double?>(
    context: context,
    builder: (_) => _BudgetDialog(
      hasBudget: settings.hasBudget,
      initialText: settings.hasBudget
          ? settings.monthlyBudget.round().toString()
          : '',
    ),
  );
  if (result != null) {
    await settings.setMonthlyBudget(result);
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.hasBudget, required this.initialText});

  final bool hasBudget;
  final String initialText;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) =>
      Navigator.pop(context, CurrencyFormatter.parse(value) ?? 0.0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.budgetDialogTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(CurrencyFormatter.maxDigits),
        ],
        decoration: const InputDecoration(suffixText: 'VND'),
        onSubmitted: _submit,
      ),
      actions: [
        if (widget.hasBudget)
          TextButton(
            onPressed: () => Navigator.pop(context, 0.0),
            child: Text(l10n.budgetClear),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => _submit(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
