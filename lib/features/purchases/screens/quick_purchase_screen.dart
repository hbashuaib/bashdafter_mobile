import 'package:flutter/material.dart';

import '../services/create_purchase_service.dart';

import '../../../core/localization/localization_extension.dart';
import '../../../core/localization/app_formatters.dart';
import '../../../core/widgets/app_form_field_helper.dart';

class QuickPurchaseScreen extends StatefulWidget {
  final int customerId;

  const QuickPurchaseScreen({super.key, required this.customerId});

  @override
  State<QuickPurchaseScreen> createState() => _QuickPurchaseScreenState();
}

class _QuickPurchaseScreenState extends State<QuickPurchaseScreen> {
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  DateTime purchaseDate = DateTime.now();

  bool isSaving = false;

  @override
  void dispose() {
    amountController.dispose();
    notesController.dispose();

    super.dispose();
  }

  Future<void> save() async {
    final amount = AppFormatters.parseDouble(amountController.text);

    if (amount <= 0) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final purchaseId = await CreatePurchaseService().createPurchase(
        customerId: widget.customerId,
        notes: notesController.text.trim(),
        purchaseType: 'QUICK',
        purchaseDate: purchaseDate.toIso8601String().split('T').first,
        totalAmount: amountController.text,
      );

      debugPrint('QUICK PURCHASE ID: $purchaseId');

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('QUICK PURCHASE ERROR: $e');

      rethrow;
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.quickPurchase)),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          ListTile(
            leading: const Icon(Icons.calendar_month),

            title: Text(AppFormatters.date(context, purchaseDate)),

            onTap: () async {
              final selected = await showDatePicker(
                context: context,

                initialDate: purchaseDate,

                firstDate: DateTime(2020),

                lastDate: DateTime(2100),
              );

              if (selected != null) {
                setState(() {
                  purchaseDate = selected;
                });
              }
            },
          ),

          const SizedBox(height: 16),

          TextField(
            controller: amountController,

            keyboardType: const TextInputType.numberWithOptions(decimal: true),

            decoration: AppFormFieldHelper.decoration(
              context: context,

              label: context.l10n.purchaseAmount,

              required: true,
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: notesController,

            maxLines: 3,

            decoration: AppFormFieldHelper.decoration(
              context: context,

              label: context.l10n.notes,
            ),
          ),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: isSaving ? null : save,

            child: Text(context.l10n.savePurchase),
          ),
        ],
      ),
    );
  }
}
