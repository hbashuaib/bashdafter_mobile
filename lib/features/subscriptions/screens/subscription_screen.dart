import 'package:flutter/material.dart';

import 'subscription_plans_screen.dart';

import '../models/subscription_model.dart';
import '../services/subscription_service.dart';

import '../../../core/localization/localization_extension.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  SubscriptionModel? subscription;

  bool isLoading = true;

  Future<void> loadSubscription() async {
    try {
      final data = await SubscriptionService().getSubscription();

      if (!mounted) return;

      setState(() {
        subscription = data;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToLoadSubscription)),
      );

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    loadSubscription();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.subscription)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (subscription == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.subscription)),
        body: Center(child: Text(context.l10n.failedToLoadSubscription)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.subscription)),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          if (subscription!.daysRemaining != null &&
              subscription!.daysRemaining! <= 3 &&
              subscription!.daysRemaining! > 0)
            Card(
              color: Colors.orange.shade100,

              child: ListTile(
                leading: const Icon(Icons.warning_amber, color: Colors.orange),

                title: Text(context.l10n.subscriptionExpiresSoon),

                subtitle: Text(
                  '${subscription!.daysRemaining} '
                  '${context.l10n.daysRemaining}',
                ),
              ),
            ),

          if (subscription!.isExpired)
            Card(
              color: Colors.red.shade100,

              child: ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),

                title: Text(context.l10n.subscriptionExpired),
              ),
            ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: Colors.amber),
              title: Text(context.l10n.subscriptionPlan),

              subtitle: Text(switch (subscription!.plan) {
                'FREE' => context.l10n.freeTrial,
                'ADMIN' => context.l10n.adminPlan,
                _ => subscription!.plan,
              }),
            ),
          ),

          Card(
            child: ListTile(
              leading: Icon(
                subscription!.isActive ? Icons.check_circle : Icons.cancel,

                color: subscription!.isActive ? Colors.green : Colors.red,
              ),

              title: Text(context.l10n.subscriptionStatus),

              subtitle: Row(
                children: [
                  Icon(
                    subscription!.isActive ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: subscription!.isActive ? Colors.green : Colors.red,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    subscription!.isActive
                        ? context.l10n.active
                        : context.l10n.inactive,
                  ),
                ],
              ),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.timer, color: Colors.orange),

              title: Text(context.l10n.daysRemaining),

              subtitle: Text(
                subscription!.daysRemaining == null
                    ? context.l10n.unlimited
                    : subscription!.isExpired
                    ? context.l10n.expired
                    : subscription!.daysRemaining == 1
                    ? '1 ${context.l10n.day}'
                    : '${subscription!.daysRemaining} ${context.l10n.days}',
              ),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.event),

              title: Text(context.l10n.startDate),

              subtitle: Text(subscription!.startDate),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.event_busy),

              title: Text(context.l10n.endDate),

              subtitle: Text(
                subscription!.endDate ?? context.l10n.noExpiration,
              ),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            icon: const Icon(Icons.workspace_premium),
            label: Text(context.l10n.availablePlans),

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SubscriptionPlansScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
