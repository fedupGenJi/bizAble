import 'package:flutter/foundation.dart';

import '../data/business_repository.dart';
import '../domain/business_profile.dart';
import '../domain/business_summary.dart';
import '../domain/business_transaction.dart';

class AppState extends ChangeNotifier {
  AppState({required BusinessRepository repository}) : _repository = repository;

  final BusinessRepository _repository;
  int _selectedTab = 0;
  double _textScale = 1.0;
  bool _highContrast = false;
  bool _reduceMotion = false;

  int get selectedTab => _selectedTab;
  double get textScale => _textScale;
  bool get highContrast => _highContrast;
  bool get reduceMotion => _reduceMotion;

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

  void setTextScale(double value) {
    final next = value.clamp(1.0, 1.3).toDouble();
    if (next == _textScale) return;
    _textScale = next;
    notifyListeners();
  }

  void setHighContrast(bool value) {
    if (value == _highContrast) return;
    _highContrast = value;
    notifyListeners();
  }

  void setReduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    notifyListeners();
  }

  void resetAccessibilityPreferences() {
    _textScale = 1.0;
    _highContrast = false;
    _reduceMotion = false;
    notifyListeners();
  }
}
