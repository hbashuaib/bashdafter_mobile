import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';

import '../models/purchase_model.dart';
import '../../../core/localization/localization_extension.dart';
import '../../../core/localization/app_formatters.dart';
import '../../../core/providers/shop_provider.dart';
import '../../../core/utils/whatsapp_receipt_builder.dart';

class PurchaseDetailScreen extends StatelessWidget {
  final PurchaseModel purchase;
  const PurchaseDetailScreen({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final totalAmount = AppFormatters.parseDouble(purchase.totalAmount);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.purchaseDetails),

        actions: [
          IconButton(
            icon: const Icon(Icons.share),

            onPressed: () {
              SharePlus.instance.share(
                ShareParams(
                  text: WhatsAppReceiptBuilder.purchaseReceipt(
                    context,
                    purchase,
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Card(
            child: ListTile(
              title: Text(context.l10n.purchaseDate),
              subtitle: Text(
                AppFormatters.date(
                  context,
                  DateTime.parse(purchase.purchaseDate),
                ),
              ),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text(context.l10n.receiptNumber),

              subtitle: Text(
                purchase.receiptNumber,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Card(
            child: ListTile(
              title: Text(context.l10n.purchaseTypeLabel),

              subtitle: Container(
                width: 100,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: purchase.purchaseType == 'QUICK'
                      ? Colors.orange.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  purchase.purchaseType == 'QUICK'
                      ? context.l10n.quickPurchase
                      : context.l10n.detailedPurchase,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: purchase.purchaseType == 'QUICK'
                        ? Colors.orange.shade800
                        : Colors.blue.shade800,
                  ),
                ),
              ),
            ),
          ),

          Card(
            child: ListTile(
              title: Text(context.l10n.totalAmount),
              subtitle: Text(
                // 'YER ${currencyFormatter.format(totalAmount)}',
                AppFormatters.currency(
                  context,
                  totalAmount,
                  context.read<ShopProvider>().currency,
                ),
              ),
            ),
          ),

          Card(
            child: ListTile(
              title: Text(context.l10n.notes),
              subtitle: Text(
                purchase.notes.trim().isEmpty
                    ? context.l10n.noNotes
                    : purchase.notes,
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (purchase.items.isNotEmpty) ...[
            Text(
              context.l10n.items,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            ...purchase.items.map((item) {
              final unitPrice = AppFormatters.parseDouble(item.unitPrice);
              final totalPrice = AppFormatters.parseDouble(item.totalPrice);

              return Card(
                child: ListTile(
                  title: Text(item.itemName),
                  subtitle: Text(
                    '${item.quantity} x ${
                    // currencyFormatter.format(unitPrice)
                    AppFormatters.currency(context, unitPrice, context.read<ShopProvider>().currency)}',
                  ),
                  trailing: Text(
                    // currencyFormatter.format(totalPrice),
                    AppFormatters.currency(
                      context,
                      totalPrice,
                      context.read<ShopProvider>().currency,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
