import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_summary.dart';
import '../../domain/business_transaction.dart';

class BusinessInsightsScreen extends StatelessWidget {
  const BusinessInsightsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final transactions = appState.transactions;
    final weeks = List.generate(3, (index) {
      final start = startOfToday.subtract(Duration(days: 21 - index * 7));
      final end = start.add(const Duration(days: 7));
      final records = transactions.where((transaction) {
        return !transaction.occurredAt.isBefore(start) &&
            transaction.occurredAt.isBefore(end);
      });
      return _WeekInsight(
        label: switch (index) {
          0 => '3 weeks ago',
          1 => '2 weeks ago',
          _ => 'Last week',
        },
        summary: BusinessSummary.fromTransactions(records),
      );
    });
    final total = BusinessSummary.fromTransactions(
      transactions.where((transaction) {
        return !transaction.occurredAt.isBefore(
              startOfToday.subtract(const Duration(days: 21)),
            ) &&
            transaction.occurredAt.isBefore(startOfToday);
      }),
    );
    final bestWeek = weeks.reduce(
      (first, second) =>
          first.summary.sales >= second.summary.sales ? first : second,
    );
    final maxSales = weeks.fold<int>(
      1,
      (maximum, week) =>
          week.summary.sales > maximum ? week.summary.sales : maximum,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Business insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          BizAbleSpacing.page,
          0,
          BizAbleSpacing.page,
          BizAbleSpacing.page * 2,
        ),
        children: [
          Text(
            'A simple view of recent business activity',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: BizAbleColors.muted),
          ),
          const SizedBox(height: BizAbleSpacing.page),
          _TotalsCard(summary: total),
          const SizedBox(height: BizAbleSpacing.page),
          Text(
            'Sales by week',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          _WeeklyChart(weeks: weeks, maxSales: maxSales),
          const SizedBox(height: BizAbleSpacing.page),
          Text(
            'What stands out',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          _ObservationCard(
            icon: Icons.trending_up,
            text:
                '${bestWeek.label} had the most sales: Rs ${_money(bestWeek.summary.sales)}.',
          ),
          const SizedBox(height: BizAbleSpacing.unit),
          _ObservationCard(
            icon: Icons.account_balance_wallet_outlined,
            text:
                'Across these three weeks, sales were Rs ${_money(total.sales)} and expenses were Rs ${_money(total.expenses)}.',
          ),
          const SizedBox(height: BizAbleSpacing.page),
          const _DemoNotice(),
        ],
      ),
    );
  }
}

class _WeekInsight {
  const _WeekInsight({required this.label, required this.summary});

  final String label;
  final BusinessSummary summary;
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.summary});

  final BusinessSummary summary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(BizAbleSpacing.unit * 2),
    decoration: BoxDecoration(
      color: BizAbleColors.tealSurface,
      borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 3 completed weeks',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: BizAbleSpacing.unit * 1.5),
        Row(
          children: [
            Expanded(
              child: _Amount(label: 'Sales', amount: summary.sales),
            ),
            Expanded(
              child: _Amount(label: 'Expenses', amount: summary.expenses),
            ),
            Expanded(
              child: _Amount(label: 'Net', amount: summary.net),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, Rs ${_money(amount)}',
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            'Rs ${_money(amount)}',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.weeks, required this.maxSales});

  final List<_WeekInsight> weeks;
  final int maxSales;

  @override
  Widget build(BuildContext context) {
    final accessibleSummary = weeks
        .map(
          (week) => '${week.label}: Rs ${_money(week.summary.sales)} in sales',
        )
        .join('. ');
    return Semantics(
      container: true,
      label: 'Weekly sales chart. $accessibleSummary.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
            border: Border.all(color: const Color(0xFFD3E0E1)),
          ),
          child: Column(
            children: [
              for (final week in weeks) ...[
                Row(
                  children: [
                    SizedBox(width: 92, child: Text(week.label)),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          minHeight: 16,
                          value: week.summary.sales / maxSales,
                          backgroundColor: BizAbleColors.blue,
                          color: BizAbleColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(width: BizAbleSpacing.unit),
                    Text('Rs ${_money(week.summary.sales)}'),
                  ],
                ),
                if (week != weeks.last)
                  const SizedBox(height: BizAbleSpacing.unit * 1.5),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ObservationCard extends StatelessWidget {
  const _ObservationCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
      border: Border.all(color: const Color(0xFFD3E0E1)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: BizAbleColors.teal),
        const SizedBox(width: BizAbleSpacing.unit),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7DC),
      borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
    ),
    child: const Text(
      'These insights use sample records from this demo session. They are simple summaries, not forecasts.',
    ),
  );
}

String _money(int amount) => amount.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (match) => ',',
);
