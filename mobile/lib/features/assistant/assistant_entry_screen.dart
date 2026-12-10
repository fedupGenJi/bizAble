import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/biz_able_theme.dart';
import '../../domain/business_transaction.dart';
import '../../domain/transaction_draft.dart';
import 'demo_entry_interpreter.dart';
import 'transaction_review_screen.dart';

class AssistantEntryScreen extends StatefulWidget {
  const AssistantEntryScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<AssistantEntryScreen> createState() => _AssistantEntryScreenState();
}

class _AssistantEntryScreenState extends State<AssistantEntryScreen> {
  final _phraseController = TextEditingController();
  String? _errorMessage;

  static const _saleExample = 'Sold 5 canvas tote bags for Rs 800 each';
  static const _expenseExample = 'Spent Rs 800 on new stock';

  @override
  void dispose() {
    _phraseController.dispose();
    super.dispose();
  }

  void _reviewPhrase() {
    final draft = DemoEntryInterpreter.interpret(_phraseController.text);
    if (draft == null) {
      setState(() {
        _errorMessage =
            'Try one of the examples, or enter a sale or expense manually.';
      });
      return;
    }
    _openReview(draft);
  }

  void _openReview(TransactionDraft draft) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            TransactionReviewScreen(appState: widget.appState, draft: draft),
      ),
    );
  }

  void _startManualEntry(TransactionType type) {
    _openReview(
      TransactionDraft(
        type: type,
        description: '',
        category: type == TransactionType.sale ? 'Sales' : 'Other expenses',
        amount: 0,
        quantity: type == TransactionType.sale ? 1 : null,
        unit: type == TransactionType.sale ? 'items' : null,
        unitPrice: type == TransactionType.sale ? 0 : null,
      ),
    );
  }

  void _useExample(String phrase) {
    setState(() {
      _phraseController.text = phrase;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page,
        BizAbleSpacing.page + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Tell BizAble what happened',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        Text(
          'Describe a sale or expense. You can review and edit the details '
          'before anything is saved.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: BizAbleSpacing.page),
        TextField(
          controller: _phraseController,
          minLines: 3,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'Sale or expense',
            hintText: 'For example, Sold 5 bags for Rs 800 each',
            errorText: _errorMessage,
            alignLabelWithHint: true,
          ),
          onChanged: (_) {
            if (_errorMessage != null) setState(() => _errorMessage = null);
          },
        ),
        const SizedBox(height: BizAbleSpacing.unit * 1.5),
        FilledButton.icon(
          onPressed: _reviewPhrase,
          icon: const Icon(Icons.fact_check_outlined),
          label: const Text('Review entry'),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Text(
          'Try a demo phrase',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        _ExamplePhrase(
          phrase: _saleExample,
          onTap: () => _useExample(_saleExample),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        _ExamplePhrase(
          phrase: _expenseExample,
          onTap: () => _useExample(_expenseExample),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        Text(
          'Enter manually',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        OutlinedButton.icon(
          onPressed: () => _startManualEntry(TransactionType.sale),
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Add a sale'),
        ),
        const SizedBox(height: BizAbleSpacing.unit),
        OutlinedButton.icon(
          onPressed: () => _startManualEntry(TransactionType.expense),
          icon: const Icon(Icons.remove_circle_outline),
          label: const Text('Add an expense'),
        ),
        const SizedBox(height: BizAbleSpacing.page),
        const _LocalDemoNotice(),
      ],
    );
  }
}

class _ExamplePhrase extends StatelessWidget {
  const _ExamplePhrase({required this.phrase, required this.onTap});

  final String phrase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(
          horizontal: BizAbleSpacing.unit * 1.5,
          vertical: BizAbleSpacing.unit,
        ),
      ),
      child: Text(phrase),
    );
  }
}

class _LocalDemoNotice extends StatelessWidget {
  const _LocalDemoNotice();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Demo text entry recognizes a few English examples on this device. '
          'Voice recognition and AI services are not connected.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(BizAbleSpacing.unit * 1.5),
          decoration: BoxDecoration(
            color: BizAbleColors.blue,
            borderRadius: BorderRadius.circular(BizAbleSpacing.cardRadius),
          ),
          child: const Text(
            'This demo recognizes a few English phrases on this device. '
            'Voice recognition and AI services are not connected.',
          ),
        ),
      ),
    );
  }
}
