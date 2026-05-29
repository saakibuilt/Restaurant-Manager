// @author Saksham Nirula - Customer home screen
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // -----------------------------
  // Apply Deal (same logic reused)
  // -----------------------------
  Future<void> _applyDeal(
    BuildContext context, {
    required String title,
    required String type,
    required num value,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final deal = {'title': title, 'type': type, 'value': value};

    await prefs.setString('activeDeal', jsonEncode(deal));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully completed: "$title" applied to next order!'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  // -----------------------------
  // Deal Confirmation Dialog
  // -----------------------------
  Future<void> _showDealDialog(BuildContext context, Map<String, dynamic> data) async {
    final theme = Theme.of(context);
    final title = data['title'] ?? 'Untitled Deal';
    final type = data['type'] ?? 'promo';
    final value = data['value'] ?? 0;

    String valueDisplay = type == 'percent'
        ? '$value%'
        : type == 'amount'
            ? '\$$value'
            : 'Promo';

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: theme.colorScheme.surface,
        title: Row(
          children: [
            const Icon(Icons.local_offer_rounded, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Apply this deal?',
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
          ],
        ),
        content: Text(
          'Would you like to apply the "$title" deal ($valueDisplay) to your next order?',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _applyDeal(
                context,
                title: title,
                type: type,
                value: value,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            child: const Text('Yes, Apply'),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // Deals Carousel Widget
  // -----------------------------
  Widget _dealsCarousel(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "🔥 Hot Deals",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 170,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('deals')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final deals = snapshot.data!.docs;

              if (deals.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "No deals available",
                    style: theme.textTheme.bodyLarge,
                  ),
                );
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: deals.length,
                itemBuilder: (context, index) {
                  final data = deals[index].data() as Map<String, dynamic>;
                  final title = data['title'] ?? 'Deal';
                  final desc = data['description'] ?? '';
                  final type = data['type'] ?? 'promo';
                  final value = data['value'] ?? 0;

                  String displayValue = type == 'percent'
                      ? '$value%'
                      : type == 'amount'
                          ? '\$$value'
                          : 'Promo';

                  return GestureDetector(
                    onTap: () => _showDealDialog(context, data),
                    child: Container(
                      width: 240,
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.15),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Description
                          Text(
                            desc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),

                          const Spacer(),

                          // Deal badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              displayValue,
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        )
      ],
    );
  }

  // -----------------------------
  // Build Home Page
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🏠 Home Page"),
      ),
      body: ListView(
        children: [
          _dealsCarousel(context),

          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Welcome to your food app!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}
