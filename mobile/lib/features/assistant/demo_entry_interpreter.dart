import '../../domain/transaction_draft.dart';
import '../../domain/business_transaction.dart';

class DemoEntryInterpreter {
  const DemoEntryInterpreter._();

  static TransactionDraft? interpret(String phrase) {
    final input = phrase.trim();
    if (input.isEmpty) return null;

    final itemizedSale = RegExp(
      r'^sold\s+(\d+)\s+(.+?)\s+for\s+(?:rs\s*)?(\d+)\s+(?:each|per\s+\w+)\.?$',
      caseSensitive: false,
    ).firstMatch(input);
    if (itemizedSale != null) {
      final quantity = int.tryParse(itemizedSale.group(1)!);
      final unitPrice = int.tryParse(itemizedSale.group(3)!);
      if (quantity == null || unitPrice == null) return null;
      final description = _sentenceCase(itemizedSale.group(2)!);
      return TransactionDraft(
        type: TransactionType.sale,
        description: description,
        category: 'Sales',
        quantity: quantity,
        unit: _unitFromDescription(description),
        unitPrice: unitPrice,
        amount: quantity * unitPrice,
        paymentMethod: 'Cash',
      );
    }

    final simpleSale = RegExp(
      r'^sold\s+(.+?)\s+for\s+(?:rs\s*)?(\d+)\.?$',
      caseSensitive: false,
    ).firstMatch(input);
    if (simpleSale != null) {
      final amount = int.tryParse(simpleSale.group(2)!);
      if (amount == null) return null;
      return TransactionDraft(
        type: TransactionType.sale,
        description: _sentenceCase(simpleSale.group(1)!),
        category: 'Sales',
        quantity: 1,
        unit: 'item',
        unitPrice: amount,
        amount: amount,
        paymentMethod: 'Cash',
      );
    }

    final spending = RegExp(
      r'^(?:spent|paid)\s+(?:rs\s*)?(\d+)\s+(?:on|for)\s+(.+?)\.?$',
      caseSensitive: false,
    ).firstMatch(input);
    if (spending != null) {
      final amount = int.tryParse(spending.group(1)!);
      if (amount == null) return null;
      return _expense(
        description: _sentenceCase(spending.group(2)!),
        amount: amount,
      );
    }

    final purchase = RegExp(
      r'^(?:bought|purchased)\s+(.+?)\s+for\s+(?:rs\s*)?(\d+)\.?$',
      caseSensitive: false,
    ).firstMatch(input);
    if (purchase != null) {
      final amount = int.tryParse(purchase.group(2)!);
      if (amount == null) return null;
      return _expense(
        description: _sentenceCase(purchase.group(1)!),
        amount: amount,
      );
    }

    return null;
  }

  static TransactionDraft _expense({
    required String description,
    required int amount,
  }) {
    final category =
        RegExp(
          r'(stock|fabric|material|supply|packaging)',
          caseSensitive: false,
        ).hasMatch(description)
        ? 'Materials'
        : 'Other expenses';
    return TransactionDraft(
      type: TransactionType.expense,
      description: description,
      category: category,
      amount: amount,
      paymentMethod: 'Cash',
    );
  }

  static String _sentenceCase(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  static String _unitFromDescription(String description) {
    final lastWord = description
        .trim()
        .split(RegExp(r'\s+'))
        .last
        .toLowerCase();
    if (lastWord.endsWith('ies') && lastWord.length > 3) {
      return '${lastWord.substring(0, lastWord.length - 3)}y';
    }
    if (lastWord.endsWith('xes') ||
        lastWord.endsWith('ches') ||
        lastWord.endsWith('shes')) {
      return lastWord.substring(0, lastWord.length - 2);
    }
    if (lastWord.endsWith('s') && lastWord.length > 2) {
      return lastWord.substring(0, lastWord.length - 1);
    }
    return lastWord.isEmpty ? 'item' : lastWord;
  }
}
