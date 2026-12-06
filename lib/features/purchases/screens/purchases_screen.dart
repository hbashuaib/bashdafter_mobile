import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/purchase_service.dart';
import '../models/purchase_model.dart';
import '../../../core/widgets/app_loading_scaffold.dart';
import '../../../core/widgets/app_refreshable_empty_state.dart';
import '../../../core/localization/localization_extension.dart';
import '../../../core/localization/app_formatters.dart';
import '../../../core/providers/shop_provider.dart';
import '../../../core/widgets/app_search_field.dart';

import 'purchase_detail_screen.dart';

class PurchasesScreen extends StatefulWidget {
  final int customerId;

  const PurchasesScreen({super.key, required this.customerId});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  final searchController = TextEditingController();
  String selectedPurchaseFilter = 'ALL';
  List<PurchaseModel> purchases = [];
  List<PurchaseModel> filteredPurchases = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPurchases();
  }

  Future<void> loadPurchases() async {
    try {
      final data = await PurchaseService().getPurchases();
      final customerPurchases = data
          .where((purchase) => purchase.customer == widget.customerId)
          .toList();

      if (!mounted) return;

      setState(() {
        purchases = customerPurchases;
        filteredPurchases = customerPurchases;

        applyFilters();
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToLoadPurchases)),
      );

      setState(() {
        isLoading = false;
      });
    }
  }

  void searchPurchases(String value) {
    setState(() {
      applyFilters();
    });
  }

  void applyFilters() {
    final query = searchController.text.toLowerCase().trim();

    filteredPurchases = purchases.where((purchase) {
      final matchesSearch =
          purchase.notes.toLowerCase().contains(query) ||
          purchase.purchaseDate.toLowerCase().contains(query) ||
          purchase.totalAmount.toLowerCase().contains(query) ||
          purchase.receiptNumber.toLowerCase().contains(query);

      final matchesType =
          selectedPurchaseFilter == 'ALL' ||
          purchase.purchaseType == selectedPurchaseFilter;

      return matchesSearch && matchesType;
    }).toList();
  }

  double get averagePurchase {
    if (purchases.isEmpty) {
      return 0;
    }

    final total = purchases.fold(
      0.0,
      (sum, purchase) => sum + AppFormatters.parseDouble(purchase.totalAmount),
    );

    return total / purchases.length;
  }

  double get totalPurchasesAmount {
    return purchases.fold(
      0.0,
      (sum, purchase) => sum + AppFormatters.parseDouble(purchase.totalAmount),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return AppLoadingScaffold(message: context.l10n.loadingPurchases);
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.purchases)),

      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),

            child: Padding(
              padding: const EdgeInsets.all(12),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,

                children: [
                  Column(
                    children: [
                      Text(context.l10n.purchases),
                      Text(
                        AppFormatters.number(context, purchases.length),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(context.l10n.total),
                      Text(
                        // 'YER ${currencyFormatter.format(totalPurchasesAmount)}',
                        AppFormatters.currency(
                          context,
                          totalPurchasesAmount,
                          context.read<ShopProvider>().currency,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(context.l10n.average),

                      Text(
                        // 'YER ${currencyFormatter.format(averagePurchase)}',
                        AppFormatters.currency(
                          context,
                          averagePurchase,
                          context.read<ShopProvider>().currency,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),

            child: AppSearchField(
              controller: searchController,
              hintText: context.l10n.searchPurchases,

              onChanged: searchPurchases,

              onClear: () {
                searchController.clear();
                searchPurchases('');
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),

            child: Wrap(
              spacing: 8,
              runSpacing: 8,

              children: [
                FilterChip(
                  label: Text(context.l10n.all),
                  selected: selectedPurchaseFilter == 'ALL',

                  onSelected: (_) {
                    setState(() {
                      selectedPurchaseFilter = 'ALL';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.quickPurchaseFilter),
                  selected: selectedPurchaseFilter == 'QUICK',

                  onSelected: (_) {
                    setState(() {
                      selectedPurchaseFilter = 'QUICK';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.detailedPurchaseFilter),
                  selected: selectedPurchaseFilter == 'DETAILED',

                  onSelected: (_) {
                    setState(() {
                      selectedPurchaseFilter = 'DETAILED';
                      applyFilters();
                    });
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),

            child: Center(
              child: Text(
                '${context.l10n.showing} '
                '${AppFormatters.number(context, filteredPurchases.length)} '
                '${context.l10n.outOf} '
                '${AppFormatters.number(context, purchases.length)} '
                '${context.l10n.showingPurchases}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: filteredPurchases.isEmpty
                ? AppRefreshableEmptyState(
                    message: context.l10n.noPurchasesFound,
                    icon: Icons.shopping_cart_outlined,
                    onRefresh: loadPurchases,
                  )
                : RefreshIndicator(
                    onRefresh: loadPurchases,

                    child: ListView.builder(
                      padding: const EdgeInsets.only(
                        left: 8,
                        right: 8,
                        top: 8,
                        bottom: 100,
                      ),

                      itemCount: filteredPurchases.length,

                      itemBuilder: (context, index) {
                        final purchase = filteredPurchases[index];
                        final totalAmount = AppFormatters.parseDouble(
                          purchase.totalAmount,
                        );

                        return Card(
                          child: ListTile(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PurchaseDetailScreen(purchase: purchase),
                                ),
                              );

                              if (mounted) {
                                loadPurchases();
                              }
                            },
                            title: Text(
                              // 'YER ${currencyFormatter.format(totalAmount)}',
                              AppFormatters.currency(
                                context,
                                totalAmount,
                                context.read<ShopProvider>().currency,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(purchase.purchaseDate),

                                const SizedBox(height: 2),

                                Text(
                                  purchase.receiptNumber,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),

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

                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: purchase.purchaseType == 'QUICK'
                                          ? Colors.orange.shade800
                                          : Colors.blue.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
