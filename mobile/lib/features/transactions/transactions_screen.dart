import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_summary.dart';
import '../../domain/business_transaction.dart';

enum _TransactionFilter { all, sales, expenses }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  _TransactionFilter _filter = _TransactionFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = widget.appState.transactions.toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    if (allTransactions.isEmpty) {
      return _EmptyBusinessState(
        onAddRecord: () => widget.appState.selectTab(3),
      );
    }
    final today = DateTime.now();
    final todayTransactions = allTransactions
        .where((item) => _sameDay(item.occurredAt, today))
        .toList();
    final todaySummary = BusinessSummary.fromTransactions(todayTransactions);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = allTransactions.where((transaction) {
      final matchesType = switch (_filter) {
        _TransactionFilter.all => true,
        _TransactionFilter.sales => transaction.type == TransactionType.sale,
        _TransactionFilter.expenses =>
          transaction.type == TransactionType.expense,
      };
      final matchesQuery =
          query.isEmpty ||
          transaction.description.toLowerCase().contains(query) ||
          transaction.category.toLowerCase().contains(query) ||
          transaction.amount.toString().contains(query);
      return matchesType && matchesQuery;
    }).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page * 2 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Your business records',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        Text(
          'Review sales and expenses saved in this demo session.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: BizAbleColors.muted),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        _TodaySummary(summary: todaySummary),
        const SizedBox(height: BizAbleSpacing.page),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Search records',
            hintText: 'Description, category, or amount',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: BizAbleSpacing.unit * 1.5),
        SegmentedButton<_TransactionFilter>(
          segments: const [
            ButtonSegment(value: _TransactionFilter.all, label: Text('All')),
            ButtonSegment(
              value: _TransactionFilter.sales,
              label: Text('Sales'),
            ),
            ButtonSegment(
              value: _TransactionFilter.expenses,
              label: Text('Expenses'),
            ),
          ],
          selected: {_filter},
          onSelectionChanged: (selected) =>
              setState(() => _filter = selected.first),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Text(
          '${filtered.length} ${filtered.length == 1 ? 'record' : 'records'}',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        if (filtered.isEmpty)
          const _EmptyResults()
        else
          for (var index = 0; index < filtered.length; index++) ...[
            _TransactionTile(
              transaction: filtered[index],
              currencySymbol: widget.appState.business.currencySymbol,
            ),
            if (index < filtered.length - 1) const Divider(height: 1),
          ],
        const SizedBox(height: BizAbleSpacing.page),
        const _DemoNote(),
      ],
    );
  }

  static bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({required this.summary});

  final BusinessSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(BizAbleSpacing.unit * 2),
      decoration: BoxDecoration(
        color: BizAbleColors.tealSurface,
        borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
      ),
      child: Semantics(
        label:
            'Today: sales Rs ${_money(summary.sales)}, expenses Rs ${_money(summary.expenses)}, net Rs ${_money(summary.net)}',
        child: ExcludeSemantics(
          child: Row(
            children: [
              Expanded(
                child: _SummaryValue(label: 'Sales', amount: summary.sales),
              ),
              Expanded(
                child: _SummaryValue(
                  label: 'Expenses',
                  amount: summary.expenses,
                ),
              ),
              Expanded(
                child: _SummaryValue(label: 'Net', amount: summary.net),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => Column(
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
  );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.currencySymbol,
  });

  final BusinessTransaction transaction;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final isSale = transaction.type == TransactionType.sale;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(transaction.occurredAt);
    final time = TimeOfDay.fromDateTime(transaction.occurredAt).format(context);
    final sign = isSale ? '+' : '−';
    return Semantics(
      container: true,
      label:
          '${isSale ? 'Sale' : 'Expense'}: ${transaction.description}, ${transaction.category}, $date at $time, $sign$currencySymbol ${_money(transaction.amount)}',
      child: ExcludeSemantics(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          leading: CircleAvatar(
            backgroundColor: isSale
                ? BizAbleColors.blue
                : const Color(0xFFF4E8DB),
            child: Icon(
              isSale ? Icons.arrow_upward : Icons.arrow_downward,
              color: BizAbleColors.teal,
            ),
          ),
          title: Text(
            transaction.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text('${transaction.category} · $date · $time'),
          trailing: Text(
            '$sign$currencySymbol ${_money(transaction.amount)}',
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

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(BizAbleSpacing.page),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
      border: Border.all(color: const Color(0xFFD3E0E1)),
    ),
    child: const Column(
      children: [
        Icon(Icons.search_off, size: 32, color: BizAbleColors.muted),
        SizedBox(height: BizAbleSpacing.unit),
        Text('No matching records'),
        Text('Try a different search or filter.'),
      ],
    ),
  );
}

class _EmptyBusinessState extends StatelessWidget {
  const _EmptyBusinessState({required this.onAddRecord});

  final VoidCallback onAddRecord;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(BizAbleSpacing.page),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 48),
          const SizedBox(height: BizAbleSpacing.unit * 2),
          Text('No records yet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: BizAbleSpacing.unit),
          const Text(
            'Add your first sale or expense to start a business record.',
          ),
          const SizedBox(height: BizAbleSpacing.unit * 2),
          FilledButton.icon(
            onPressed: onAddRecord,
            icon: const Icon(Icons.add),
            label: const Text('Add a record'),
          ),
        ],
      ),
    ),
  );
}

class _DemoNote extends StatelessWidget {
  const _DemoNote();

  @override
  Widget build(BuildContext context) => const Text(
    'Sample records are stored in memory for this demo session and reset when the app restarts.',
    style: TextStyle(color: BizAbleColors.muted),
  );
}

String _money(int amount) => amount.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (match) => ',',
);
