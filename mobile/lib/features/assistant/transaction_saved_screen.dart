import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_transaction.dart';

class TransactionSavedScreen extends StatelessWidget {
  const TransactionSavedScreen({
    super.key,
    required this.appState,
    required this.transaction,
  });

  final AppState appState;
  final BusinessTransaction transaction;

  void _returnToTab(BuildContext context, int tabIndex) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    appState.selectTab(tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isSale = transaction.type == TransactionType.sale;
    final currency = appState.business.currencySymbol;
    return Scaffold(
      appBar: AppBar(title: const Text('Entry recorded')),
      body: ListView(
        padding: const EdgeInsets.all(BizAbleSpacing.page),
        children: [
          const Icon(
            Icons.check_circle,
            color: BizAbleColors.success,
            size: 64,
          ),
          const SizedBox(height: BizAbleSpacing.unit * 1.5),
          Text(
            isSale ? 'Sale recorded' : 'Expense recorded',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          Text(
            'Added to this demo session. Entries are held in memory and reset '
            'when the app restarts.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: BizAbleSpacing.page),
          Card(
            color: BizAbleColors.tealSurface,
            child: Padding(
              padding: const EdgeInsets.all(BizAbleSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: BizAbleSpacing.unit),
                  Text(transaction.category),
                  if (transaction.quantity != null &&
                      transaction.unitPrice != null) ...[
                    const SizedBox(height: BizAbleSpacing.unit),
                    Text(
                      '${transaction.quantity} ${transaction.unit} · '
                      '$currency ${_formatAmount(transaction.unitPrice!)} each',
                    ),
                  ],
                  const SizedBox(height: BizAbleSpacing.unit),
                  Text(
                    '$currency ${_formatAmount(transaction.amount)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: BizAbleColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (transaction.paymentMethod != null) ...[
                    const SizedBox(height: BizAbleSpacing.unit),
                    Text(transaction.paymentMethod!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: BizAbleSpacing.page),
          FilledButton(
            onPressed: () => _returnToTab(context, 0),
            child: const Text('Return to home'),
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          OutlinedButton(
            onPressed: () => _returnToTab(context, 1),
            child: const Text('View transactions'),
          ),
        ],
      ),
    );
  }
}

String _formatAmount(int amount) {
  final digits = amount.toString();
  final grouped = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) grouped.write(',');
    grouped.write(digits[index]);
  }
  return grouped.toString();
}
