import '../domain/business_profile.dart';
import '../domain/business_transaction.dart';
import 'business_repository.dart';

class DemoBusinessRepository implements BusinessRepository {
  DemoBusinessRepository({DateTime? now})
    : _business = const BusinessProfile(
        name: 'Maya Handmade',
        ownerName: 'Maya',
      ),
      _transactions = _seedTransactions(now ?? DateTime.now());

  final BusinessProfile _business;
  final List<BusinessTransaction> _transactions;

  @override
  BusinessProfile get business => _business;

  @override
  List<BusinessTransaction> get transactions =>
      List<BusinessTransaction>.unmodifiable(_transactions);

  @override
  void addTransaction(BusinessTransaction transaction) {
    _transactions.insert(0, transaction);
  }

  static List<BusinessTransaction> _seedTransactions(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final transactions = <BusinessTransaction>[
      BusinessTransaction(
        id: 'sale-totes',
        type: TransactionType.sale,
        description: 'Canvas tote bags',
        amount: 4000,
        category: 'Handmade goods',
        occurredAt: today.add(const Duration(hours: 15)),
        quantity: 5,
        unit: 'bags',
        unitPrice: 800,
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'sale-2',
        type: TransactionType.sale,
        description: 'Market sale',
        amount: 200,
        category: 'Handmade goods',
        occurredAt: today.add(const Duration(hours: 14)),
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'sale-3',
        type: TransactionType.sale,
        description: 'Market sale',
        amount: 200,
        category: 'Handmade goods',
        occurredAt: today.add(const Duration(hours: 13)),
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'sale-4',
        type: TransactionType.sale,
        description: 'Custom order',
        amount: 200,
        category: 'Custom order',
        occurredAt: today.add(const Duration(hours: 12)),
        paymentMethod: 'Digital wallet',
      ),
      BusinessTransaction(
        id: 'sale-5',
        type: TransactionType.sale,
        description: 'Keychain sale',
        amount: 100,
        category: 'Handmade goods',
        occurredAt: today.add(const Duration(hours: 11)),
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'sale-6',
        type: TransactionType.sale,
        description: 'Gift wrap add-on',
        amount: 100,
        category: 'Packaging',
        occurredAt: today.add(const Duration(hours: 10)),
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'expense-stock',
        type: TransactionType.expense,
        description: 'New stock',
        amount: 800,
        category: 'Materials',
        occurredAt: today.add(const Duration(hours: 9)),
        paymentMethod: 'Cash',
      ),
      BusinessTransaction(
        id: 'expense-supplies',
        type: TransactionType.expense,
        description: 'Packaging supplies',
        amount: 400,
        category: 'Supplies',
        occurredAt: today.add(const Duration(hours: 8)),
        paymentMethod: 'Cash',
      ),
    ];

    // Three completed weeks make the insights screen useful on first launch.
    // The current-day fixtures above continue to drive the dashboard totals.
    final historical = <(int, TransactionType, String, int, String)>[
      (
        21,
        TransactionType.sale,
        'Weekly market sales',
        12000,
        'Handmade goods',
      ),
      (19, TransactionType.sale, 'Custom orders', 10000, 'Custom order'),
      (17, TransactionType.expense, 'Materials restock', 8000, 'Materials'),
      (
        14,
        TransactionType.sale,
        'Weekly market sales',
        14000,
        'Handmade goods',
      ),
      (12, TransactionType.sale, 'Custom orders', 14000, 'Custom order'),
      (10, TransactionType.expense, 'Materials restock', 10000, 'Materials'),
      (7, TransactionType.sale, 'Weekly market sales', 17000, 'Handmade goods'),
      (5, TransactionType.sale, 'Custom orders', 17000, 'Custom order'),
      (3, TransactionType.expense, 'Materials restock', 14000, 'Materials'),
    ];
    for (var index = 0; index < historical.length; index++) {
      final entry = historical[index];
      transactions.add(
        BusinessTransaction(
          id: 'history-$index',
          type: entry.$2,
          description: entry.$3,
          amount: entry.$4,
          category: entry.$5,
          occurredAt: today
              .subtract(Duration(days: entry.$1))
              .add(const Duration(hours: 12)),
          paymentMethod: 'Cash',
        ),
      );
    }
    return transactions;
  }
}
