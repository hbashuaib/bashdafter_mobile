import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/reports_service.dart';
import '../models/recent_transaction_model.dart';
import '../../../core/widgets/app_loading_scaffold.dart';
import '../../../core/widgets/app_refreshable_empty_state.dart';
import '../../../core/localization/localization_extension.dart';
import '../../../core/localization/app_formatters.dart';
import '../../../core/providers/shop_provider.dart';
import '../../../core/widgets/app_search_field.dart';

class RecentTransactionsScreen extends StatefulWidget {
  const RecentTransactionsScreen({super.key});

  @override
  State<RecentTransactionsScreen> createState() =>
      _RecentTransactionsScreenState();
}

class _RecentTransactionsScreenState extends State<RecentTransactionsScreen> {
  final searchController = TextEditingController();
  String selectedFilter = 'ALL';
  String selectedPeriod = 'all';
  List<RecentTransactionModel> transactions = [];
  List<RecentTransactionModel> filteredTransactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      setState(() {
        isLoading = true;
      });

      final data = await ReportsService().getRecentTransactions(
        period: selectedPeriod,
      );

      if (!mounted) return;

      setState(() {
        transactions = data;
        applyFilters();
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToLoadTransactions)),
      );

      setState(() {
        isLoading = false;
      });
    }
  }

  void searchTransactions(String value) {
    setState(() {
      applyFilters();
    });
  }

  void applyFilters() {
    final query = searchController.text.toLowerCase().trim();

    filteredTransactions = transactions.where((item) {
      final customer = item.customer.toLowerCase();

      final type = item.type.toLowerCase();

      final date = item.date.toLowerCase();

      final amount = item.amount.toString().toLowerCase();

      final matchesSearch =
          customer.contains(query) ||
          type.contains(query) ||
          date.contains(query) ||
          amount.contains(query);

      bool matchesFilter = true;

      switch (selectedFilter) {
        case 'PURCHASES':
          matchesFilter = item.type == 'purchase';
          break;

        case 'PAYMENTS':
          matchesFilter = item.type == 'payment';
          break;

        case 'QUICK':
          matchesFilter =
              item.type == 'purchase' && item.purchaseType == 'QUICK';
          break;

        case 'DETAILED':
          matchesFilter =
              item.type == 'purchase' && item.purchaseType == 'DETAILED';
          break;
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  String getTransactionTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'purchase':
        return context.l10n.purchase;

      case 'payment':
        return context.l10n.payment;

      default:
        return type;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  int get purchaseCount =>
      transactions.where((t) => t.type.toLowerCase() == 'purchase').length;

  int get paymentCount =>
      transactions.where((t) => t.type.toLowerCase() == 'payment').length;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return AppLoadingScaffold(
        message: context.l10n.loadingRecentTransactions,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.recentTransactions)),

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
                      Text(context.l10n.transactions),

                      Text(
                        // transactions.length.toString(),
                        AppFormatters.number(context, transactions.length),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(context.l10n.purchases),

                      Text(
                        AppFormatters.number(context, purchaseCount),

                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(context.l10n.payments),

                      Text(
                        AppFormatters.number(context, paymentCount),

                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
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
              hintText: context.l10n.searchTransactions,

              onChanged: searchTransactions,

              onClear: () {
                searchController.clear();
                searchTransactions('');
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
                  label: Text(context.l10n.today),
                  selected: selectedPeriod == 'today',

                  onSelected: (_) {
                    setState(() {
                      selectedPeriod = 'today';
                    });

                    loadData();
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.thisWeek),
                  selected: selectedPeriod == 'week',

                  onSelected: (_) {
                    setState(() {
                      selectedPeriod = 'week';
                    });

                    loadData();
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.thisMonth),
                  selected: selectedPeriod == 'month',

                  onSelected: (_) {
                    setState(() {
                      selectedPeriod = 'month';
                    });

                    loadData();
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.allTime),
                  selected: selectedPeriod == 'all',

                  onSelected: (_) {
                    setState(() {
                      selectedPeriod = 'all';
                    });

                    loadData();
                  },
                ),
              ],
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
                  selected: selectedFilter == 'ALL',

                  onSelected: (_) {
                    setState(() {
                      selectedFilter = 'ALL';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.purchaseFilter),
                  selected: selectedFilter == 'PURCHASES',

                  onSelected: (_) {
                    setState(() {
                      selectedFilter = 'PURCHASES';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.paymentFilter),
                  selected: selectedFilter == 'PAYMENTS',

                  onSelected: (_) {
                    setState(() {
                      selectedFilter = 'PAYMENTS';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.quickPurchaseFilter),
                  selected: selectedFilter == 'QUICK',

                  onSelected: (_) {
                    setState(() {
                      selectedFilter = 'QUICK';
                      applyFilters();
                    });
                  },
                ),

                FilterChip(
                  label: Text(context.l10n.detailedPurchaseFilter),
                  selected: selectedFilter == 'DETAILED',

                  onSelected: (_) {
                    setState(() {
                      selectedFilter = 'DETAILED';
                      applyFilters();
                    });
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),

            child: Center(
              child: Text(
                '${context.l10n.showing} '
                '${AppFormatters.number(context, filteredTransactions.length)} '
                '${context.l10n.outOf} '
                '${AppFormatters.number(context, transactions.length)} '
                '${context.l10n.transactions}',

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: filteredTransactions.isEmpty
                ? AppRefreshableEmptyState(
                    message: context.l10n.noTransactionsFound,
                    icon: Icons.receipt_long_outlined,
                    onRefresh: loadData,
                  )
                : RefreshIndicator(
                    onRefresh: loadData,

                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: filteredTransactions.length,

                      itemBuilder: (context, index) {
                        final item = filteredTransactions[index];
                        final purchase = item.type.toLowerCase() == 'purchase';

                        return Card(
                          child: ListTile(
                            title: Text(
                              item.customer.isEmpty
                                  ? context.l10n.unknownCustomer
                                  : item.customer,
                            ),

                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppFormatters.date(
                                    context,
                                    DateTime.parse(item.date),
                                  ),
                                ),

                                const SizedBox(height: 4),

                                if (purchase)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.purchaseType == 'QUICK'
                                          ? Colors.orange.shade100
                                          : Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.purchaseType == 'QUICK'
                                          ? context.l10n.quickPurchase
                                          : context.l10n.detailedPurchase,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: item.purchaseType == 'QUICK'
                                            ? Colors.orange.shade800
                                            : Colors.blue.shade800,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      context.l10n.payment,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            trailing: Text(
                              '${purchase ? '+' : '-'}'
                              '${AppFormatters.currency(context, item.amount.toDouble(), context.read<ShopProvider>().currency)}',

                              style: TextStyle(
                                color: purchase ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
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
