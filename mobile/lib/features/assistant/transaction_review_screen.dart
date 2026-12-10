import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_transaction.dart';
import '../../domain/transaction_draft.dart';
import 'transaction_saved_screen.dart';

class TransactionReviewScreen extends StatefulWidget {
  const TransactionReviewScreen({
    super.key,
    required this.appState,
    required this.draft,
  });

  final AppState appState;
  final TransactionDraft draft;

  @override
  State<TransactionReviewScreen> createState() =>
      _TransactionReviewScreenState();
}

class _TransactionReviewScreenState extends State<TransactionReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _paymentMethodController;

  bool get _isSale => widget.draft.type == TransactionType.sale;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.draft.description,
    );
    _categoryController = TextEditingController(text: widget.draft.category);
    _amountController = TextEditingController(
      text: widget.draft.amount == 0 ? '' : widget.draft.amount.toString(),
    );
    _quantityController = TextEditingController(
      text: widget.draft.quantity?.toString() ?? '',
    );
    _unitController = TextEditingController(text: widget.draft.unit ?? '');
    _unitPriceController = TextEditingController(
      text: widget.draft.unitPrice?.toString() ?? '',
    );
    _paymentMethodController = TextEditingController(
      text: widget.draft.paymentMethod ?? '',
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _unitPriceController.dispose();
    _paymentMethodController.dispose();
    super.dispose();
  }

  void _updateSaleTotal(String _) {
    final quantity = int.tryParse(_quantityController.text.trim());
    final unitPrice = int.tryParse(_unitPriceController.text.trim());
    if (quantity == null || unitPrice == null) return;
    _amountController.text = (quantity * unitPrice).toString();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    final quantity = _isSale
        ? int.tryParse(_quantityController.text.trim())
        : null;
    final unitPrice = _isSale
        ? int.tryParse(_unitPriceController.text.trim())
        : null;
    final transaction = BusinessTransaction(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      type: widget.draft.type,
      description: _descriptionController.text.trim(),
      amount: amount,
      category: _categoryController.text.trim(),
      occurredAt: DateTime.now(),
      quantity: quantity,
      unit: _isSale ? _unitController.text.trim() : null,
      unitPrice: unitPrice,
      paymentMethod: _paymentMethodController.text.trim().isEmpty
          ? null
          : _paymentMethodController.text.trim(),
    );

    widget.appState.addTransaction(transaction);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TransactionSavedScreen(
          appState: widget.appState,
          transaction: transaction,
        ),
      ),
    );
  }

  String? _requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Enter $label.';
    return null;
  }

  String? _positiveInteger(String? value, String label) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a whole number above zero.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final typeLabel = _isSale ? 'Sale' : 'Expense';
    final unit = _unitController.text.trim().toLowerCase();
    final priceUnit = unit.endsWith('s')
        ? unit.substring(0, unit.length - 1)
        : unit;
    return Scaffold(
      appBar: AppBar(title: Text('Check your ${typeLabel.toLowerCase()}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(BizAbleSpacing.page),
          children: [
            _NotSavedBanner(typeLabel: typeLabel),
            const SizedBox(height: BizAbleSpacing.page),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) => _requiredField(value, 'a description'),
            ),
            const SizedBox(height: BizAbleSpacing.unit * 1.5),
            if (_isSale) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      onChanged: _updateSaleTotal,
                      validator: (value) => _positiveInteger(value, 'quantity'),
                    ),
                  ),
                  const SizedBox(width: BizAbleSpacing.unit * 1.5),
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _unitController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      onChanged: (_) => setState(() {}),
                      validator: (value) => _requiredField(value, 'a unit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BizAbleSpacing.unit * 1.5),
              TextFormField(
                controller: _unitPriceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      'Price per ${priceUnit.isEmpty ? 'unit' : priceUnit}',
                  prefixText: '${widget.appState.business.currencySymbol} ',
                ),
                onChanged: _updateSaleTotal,
                validator: (value) => _positiveInteger(value, 'price'),
              ),
              const SizedBox(height: BizAbleSpacing.unit * 1.5),
              TextFormField(
                controller: _amountController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Total sale',
                  prefixText: '${widget.appState.business.currencySymbol} ',
                ),
                validator: (value) => _positiveInteger(value, 'sale total'),
              ),
            ] else
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '${widget.appState.business.currencySymbol} ',
                ),
                validator: (value) => _positiveInteger(value, 'an amount'),
              ),
            const SizedBox(height: BizAbleSpacing.unit * 1.5),
            TextFormField(
              controller: _categoryController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Category'),
              validator: (value) => _requiredField(value, 'a category'),
            ),
            const SizedBox(height: BizAbleSpacing.unit * 1.5),
            TextFormField(
              controller: _paymentMethodController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Payment method (optional)',
              ),
            ),
            const SizedBox(height: BizAbleSpacing.page),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Confirm and save $typeLabel'),
            ),
            const SizedBox(height: BizAbleSpacing.unit),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotSavedBanner extends StatelessWidget {
  const _NotSavedBanner({required this.typeLabel});

  final String typeLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '$typeLabel draft. Not saved. Review the details below.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
          decoration: BoxDecoration(
            color: BizAbleColors.blue,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          ),
          child: Row(
            children: [
              const Icon(Icons.fact_check_outlined, color: BizAbleColors.teal),
              const SizedBox(width: BizAbleSpacing.unit),
              Expanded(
                child: Text(
                  '$typeLabel preview · not saved',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
