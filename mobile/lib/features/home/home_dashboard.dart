import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_summary.dart';
import '../../domain/business_transaction.dart';
import '../insights/business_insights_screen.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayRecords =
        appState.transactions
            .where((transaction) => _isSameDay(transaction.occurredAt, today))
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final summary = BusinessSummary.fromTransactions(todayRecords);
    final salesCount = todayRecords
        .where((transaction) => transaction.type == TransactionType.sale)
        .length;
    final expenseCount = todayRecords
        .where((transaction) => transaction.type == TransactionType.expense)
        .length;
    final recentRecords = todayRecords.take(4).toList();
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(today);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page * 2 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Overview of your business',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: BizAbleColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        Text(
          '${_greeting(today.hour)}, ${appState.business.ownerName}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: BizAbleColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${appState.business.name}  ·  $dateLabel',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: BizAbleColors.muted),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Text(
          'Today at a glance',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: BizAbleSpacing.unit * 1.5),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth =
                (constraints.maxWidth - BizAbleSpacing.unit * 1.5) / 2;
            return Wrap(
              spacing: BizAbleSpacing.unit * 1.5,
              runSpacing: BizAbleSpacing.unit * 1.5,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    title: 'Sales today',
                    amount: summary.sales,
                    currencySymbol: appState.business.currencySymbol,
                    caption: '$salesCount sales recorded',
                    icon: Icons.trending_up,
                    background: BizAbleColors.blue,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    title: 'Expenses today',
                    amount: summary.expenses,
                    currencySymbol: appState.business.currencySymbol,
                    caption: '$expenseCount expenses recorded',
                    icon: Icons.trending_down,
                    background: Colors.white,
                  ),
                ),
                SizedBox(
                  width: constraints.maxWidth,
                  child: _NetCard(amount: summary.net),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent activity',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => appState.selectTab(1),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        if (recentRecords.isEmpty)
          const _EmptyActivity()
        else
          for (var index = 0; index < recentRecords.length; index++) ...[
            _ActivityRow(
              transaction: recentRecords[index],
              currencySymbol: appState.business.currencySymbol,
            ),
            if (index < recentRecords.length - 1)
              const Divider(height: BizAbleSpacing.unit * 3),
          ],
        const SizedBox(height: BizAbleSpacing.page),
        _InsightsLink(appState: appState),
        const SizedBox(height: BizAbleSpacing.page),
        const _DemoDataNote(),
      ],
    );
  }

  static bool _isSameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  static String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _InsightsLink extends StatelessWidget {
  const _InsightsLink({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Business insights. View weekly sales and expense summaries.',
    child: Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BusinessInsightsScreen(appState: appState),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(BizAbleSpacing.unit * 2),
          child: Row(
            children: [
              Icon(Icons.insights, color: BizAbleColors.teal),
              SizedBox(width: BizAbleSpacing.unit * 1.5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business insights',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text('See how sales and expenses change over time'),
                  ],
                ),
              ),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.amount,
    required this.currencySymbol,
    required this.caption,
    required this.icon,
    required this.background,
  });

  final String title;
  final int amount;
  final String currencySymbol;
  final String caption;
  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final label = '$title, $currencySymbol ${_formatAmount(amount)}, $caption';

    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 144),
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 2),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
            border: Border.all(color: const Color(0xFFD3E0E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: BizAbleColors.teal, size: 24),
              const SizedBox(height: BizAbleSpacing.unit),
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                '$currencySymbol ${_formatAmount(amount)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: BizAbleColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(caption, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetCard extends StatelessWidget {
  const _NetCard({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Net today, Rs ${_formatAmount(amount)}. Sales minus expenses.',
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(
            horizontal: BizAbleSpacing.unit * 2,
            vertical: BizAbleSpacing.unit * 1.5,
          ),
          decoration: BoxDecoration(
            color: BizAbleColors.tealSurface,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: BizAbleColors.teal,
              ),
              const SizedBox(width: BizAbleSpacing.unit * 1.5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Net today',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Sales minus expenses',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BizAbleSpacing.unit),
              Text(
                'Rs ${_formatAmount(amount)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: BizAbleColors.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.transaction, required this.currencySymbol});

  final BusinessTransaction transaction;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final isSale = transaction.type == TransactionType.sale;
    final amountPrefix = isSale ? '+' : '-';
    final time = TimeOfDay.fromDateTime(transaction.occurredAt).format(context);
    final title = transaction.description;
    final detail = '${transaction.category} · $time';

    return Semantics(
      container: true,
      label:
          '$title. $detail. $amountPrefix$currencySymbol '
          '${_formatAmount(transaction.amount)}',
      child: ExcludeSemantics(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: BizAbleSpacing.unit,
          leading: CircleAvatar(
            backgroundColor: isSale
                ? BizAbleColors.tealSurface
                : BizAbleColors.blue,
            child: Icon(
              isSale ? Icons.north_east : Icons.south_west,
              color: BizAbleColors.teal,
              size: 20,
            ),
          ),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(
            '$amountPrefix$currencySymbol ${_formatAmount(transaction.amount)}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: isSale ? BizAbleColors.success : BizAbleColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(BizAbleSpacing.page),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
        border: Border.all(color: const Color(0xFFD3E0E1)),
      ),
      child: const Text(
        'No activity today. Your new entries will appear here.',
      ),
    );
  }
}

class _DemoDataNote extends StatelessWidget {
  const _DemoDataNote();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Demo business data. This is sample information, not a real account.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
            border: Border.all(color: const Color(0xFFD3E0E1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: BizAbleColors.teal),
              const SizedBox(width: BizAbleSpacing.unit),
              Expanded(
                child: Text(
                  'Demo business data. This is a sample, not a real account.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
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
