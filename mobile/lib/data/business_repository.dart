import '../domain/business_profile.dart';
import '../domain/business_transaction.dart';

abstract interface class BusinessRepository {
  BusinessProfile get business;

  List<BusinessTransaction> get transactions;

  void addTransaction(BusinessTransaction transaction);
}
