import 'business_transaction.dart';

class BusinessSummary {
  const BusinessSummary({required this.sales, required this.expenses});

  final int sales;
  final int expenses;

  int get net => sales - expenses;

  factory BusinessSummary.fromTransactions(
    Iterable<BusinessTransaction> transactions,
  ) {
    var sales = 0;
    var expenses = 0;

    for (final transaction in transactions) {
      switch (transaction.type) {
        case TransactionType.sale:
          sales += transaction.amount;
          break;
        case TransactionType.expense:
          expenses += transaction.amount;
          break;
      }
    }

    return BusinessSummary(sales: sales, expenses: expenses);
  }
}
