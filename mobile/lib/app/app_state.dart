import 'package:flutter/foundation.dart';

import '../data/business_repository.dart';
import '../domain/business_summary.dart';
import '../domain/business_transaction.dart';

class AppState extends ChangeNotifier {
  AppState({required BusinessRepository repository}) : _repository = repository;

  final BusinessRepository _repository;
  int _selectedTab = 0;

  int get selectedTab => _selectedTab;

  BusinessProfile get business => _repository.business;

  List<BusinessTransaction> get transactions => _repository.transactions;

  BusinessSummary get summary =>
      BusinessSummary.fromTransactions(_repository.transactions);

  void selectTab(int index) {
    if (index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
  }

  void addTransaction(BusinessTransaction transaction) {
    _repository.addTransaction(transaction);
    notifyListeners();
  }
}
