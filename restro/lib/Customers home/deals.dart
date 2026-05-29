// lib/deals_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DealsPage extends StatelessWidget {
  const DealsPage({super.key});

  Future<void> _applyDeal(
    BuildContext context, {
    required String title,
    required String type,
    required num value,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Save deal info in local cache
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
              await _applyDeal(context, title: title, type: type, value: value);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('deals')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: theme.colorScheme.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 80,
                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'No active deals right now',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        final deals = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: deals.length,
          itemBuilder: (context, index) {
            final data = deals[index].data() as Map<String, dynamic>;
            final title = data['title'] ?? 'Untitled Deal';
            final description = data['description'] ?? '';
            final value = data['value'] ?? 0;
            final type = data['type'] ?? 'promo';

            String displayValue;
            IconData dealIcon;

            if (type == 'percent') {
              displayValue = '$value%';
              dealIcon = Icons.percent_rounded;
            } else if (type == 'amount') {
              displayValue = '\$$value';
              dealIcon = Icons.attach_money_rounded;
            } else {
              displayValue = 'PROMO';
              dealIcon = Icons.card_giftcard_rounded;
            }

            return _DealCard(
              theme: theme,
              title: title,
              description: description,
              displayValue: displayValue,
              dealIcon: dealIcon,
              index: index,
              onTap: () => _showDealDialog(context, data),
            );
          },
        );
      },
    );
  }
}

class _DealCard extends StatefulWidget {
  final ThemeData theme;
  final String title;
  final String description;
  final String displayValue;
  final IconData dealIcon;
  final int index;
  final VoidCallback onTap;

  const _DealCard({
    required this.theme,
    required this.title,
    required this.description,
    required this.displayValue,
    required this.dealIcon,
    required this.index,
    required this.onTap,
  });

  @override
  State<_DealCard> createState() => _DealCardState();
}

class _DealCardState extends State<_DealCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 400 + (widget.index * 100)),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: widget.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.theme.colorScheme.primary.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Icon Box
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            widget.theme.colorScheme.primary,
                            widget.theme.colorScheme.primary.withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        widget.dealIcon,
                        color: widget.theme.colorScheme.onPrimary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Title + Desc
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: widget.theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: widget.theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.description,
                            style: widget.theme.textTheme.bodyMedium?.copyWith(
                              color: widget.theme.colorScheme.surfaceContainer,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Value Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: widget.theme.colorScheme.tertiary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: widget.theme.colorScheme.tertiary.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        widget.displayValue,
                        style: widget.theme.textTheme.titleMedium?.copyWith(
                          color: widget.theme.colorScheme.onTertiary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
