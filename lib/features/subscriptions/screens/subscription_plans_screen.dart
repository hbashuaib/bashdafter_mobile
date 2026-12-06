import 'package:flutter/material.dart';

import '../../../core/localization/localization_extension.dart';

class SubscriptionPlansScreen extends StatelessWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.availablePlans)),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          _PlanCard(
            title: context.l10n.freeTrial,
            price: context.l10n.trialPeriod,
            icon: Icons.card_giftcard,
            color: Colors.green,
          ),

          const SizedBox(height: 12),

          _PlanCard(
            title: context.l10n.monthlyPlan,
            price: '\$3',
            icon: Icons.calendar_view_month,
            color: Colors.blue,
          ),

          const SizedBox(height: 12),

          _PlanCard(
            title: context.l10n.quarterlyPlan,
            price: '\$8',
            icon: Icons.date_range,
            color: Colors.orange,
          ),

          const SizedBox(height: 12),

          _PlanCard(
            title: context.l10n.halfYearPlan,
            price: '\$15',
            icon: Icons.event_note,
            color: Colors.purple,
          ),

          const SizedBox(height: 12),

          _PlanCard(
            title: context.l10n.yearlyPlan,
            price: '\$25',
            icon: Icons.workspace_premium,
            color: Colors.amber,
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final IconData icon;
  final Color color;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),

        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),

        subtitle: Text(price),
      ),
    );
  }
}
