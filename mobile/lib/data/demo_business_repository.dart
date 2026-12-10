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
    return [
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
  }
}
