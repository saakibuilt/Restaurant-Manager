// @author Saksham Nirula - Menu management
// lib/menu.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../order/checkout.dart';

class CartItem {
  final String id;
  final String title;
  final String price;
  final String image;
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'price': price,
        'image': image,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        id: map['id'],
        title: map['title'],
        price: map['price'],
        image: map['image'],
        quantity: map['quantity'] ?? 1,
      );
}

class Cart {
  static final Map<String, CartItem> _items = {};

  static Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final orderPlaced = prefs.getBool('orderPlaced') ?? false;

    if (orderPlaced) {
      await clearCart();
      debugPrint('Receipt: Previous order placed — clearing cart');
      return;
    }

    final cartJson = prefs.getString('cart');
    if (cartJson != null) {
      final Map<String, dynamic> map = jsonDecode(cartJson);
      _items
        ..clear()
        ..addAll(map.map((k, v) => MapEntry(k, CartItem.fromMap(v))));
      debugPrint('🛒 Cart loaded from local memory (${_items.length} items)');
    }
  }

  static Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartMap = _items.map((k, v) => MapEntry(k, v.toMap()));
    await prefs.setString('cart', jsonEncode(cartMap));
    await prefs.setBool('orderPlaced', false);
  }

  static void addItem(String id, String title, String price, String image) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
    } else {
      _items[id] = CartItem(id: id, title: title, price: price, image: image);
    }
    _saveCart();
  }

  static void removeItem(String id) {
    if (!_items.containsKey(id)) return;
    if (_items[id]!.quantity > 1) {
      _items[id]!.quantity--;
    } else {
      _items.remove(id);
    }
    _saveCart();
  }

  static Future<void> clearCart() async {
    _items.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('cart');
    await prefs.setBool('orderPlaced', true);
    debugPrint('Successfully completed: Cart cleared after order');
  }

  static Future<void> resetOrderFlag() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('orderPlaced', false);
  }

  static Map<String, CartItem> get items => _items;
  static int get totalItems =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  static double get totalPrice => _items.values.fold(
      0.0,
      (sum, item) =>
          sum + (double.tryParse(item.price) ?? 0) * item.quantity);
}

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  bool _isInitialized = false;
  late Future<List<Map<String, dynamic>>> _menuFuture;
  final Set<String> _expandedCategories = {};

  /// SAFE setState wrapper (fixes your crash!)
  void _safeSetState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    _menuFuture = _fetchMenuData();
  }

  Future<List<Map<String, dynamic>>> _fetchMenuData() async {
    await Cart.loadCart();

    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    final categorySnapshot = await FirebaseFirestore.instance
        .collection('menu')
        .orderBy('createdAt', descending: false)
        .get();

    final categories = <Map<String, dynamic>>[];

    for (final categoryDoc in categorySnapshot.docs) {
      final categoryId = categoryDoc.id;
      final categoryData = categoryDoc.data();

      final itemSnapshot = await FirebaseFirestore.instance
          .collection('menu')
          .doc(categoryId)
          .collection('items')
          .orderBy('createdAt', descending: true)
          .get();

      categories.add({
        'id': categoryId,
        'name': categoryData['name'] ?? categoryId,
        'items': itemSnapshot.docs,
      });
    }

    _isInitialized = true;
    return categories;
  }

  void _updateCart() => _safeSetState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('🍽 Menu')),
      floatingActionButton: Cart.totalItems > 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CheckoutPage()),
                );
                _updateCart();
              },
              icon: const Icon(Icons.shopping_cart_rounded),
              label: Text('Cart (${Cart.totalItems})'),
            )
          : null,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _menuFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final categories = snapshot.data!;
          if (categories.isEmpty) {
            return Center(
              child: Text('No menu items found 🍴',
                  style: theme.textTheme.titleMedium),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final categoryName = category['name'] as String;
              final List<DocumentSnapshot> items =
                  category['items'] as List<DocumentSnapshot>;
              final isExpanded =
                  _expandedCategories.contains(category['id']);

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primaryContainer,
                      theme.colorScheme.secondaryContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary
                          .withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Theme(
                    data: theme.copyWith(
                        dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: PageStorageKey(category['id']),
                      initiallyExpanded: isExpanded,

                      /// FIXED: SAFE STATE UPDATE
                      onExpansionChanged: (expanded) {
                        if (expanded) {
                          _expandedCategories.add(category['id']);
                        } else {
                          _expandedCategories
                              .remove(category['id']);
                        }
                        _safeSetState();
                      },

                      tilePadding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(
                              16, 0, 16, 16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withOpacity(0.1),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      title: Text(
                        categoryName,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme
                              .onSecondaryContainer,
                        ),
                      ),
                      trailing: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration:
                            const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: theme.colorScheme
                              .onPrimaryContainer,
                          size: 28,
                        ),
                      ),

                      children: items.isEmpty
                          ? [
                              Padding(
                                padding:
                                    const EdgeInsets.all(16),
                                child: Text(
                                  'No items in this category 😔',
                                  style: theme.textTheme
                                      .bodyMedium,
                                ),
                              )
                            ]
                          : items.map((item) {
                              final data = item.data()
                                  as Map<String, dynamic>;
                              final imageUrl =
                                  data['image'] ?? '';
                              final title =
                                  data['title'] ?? 'Untitled';
                              final description =
                                  data['description'] ??
                                      'No description';
                              final price =
                                  data['price']?.toString() ??
                                      '0.00';
                              final itemId = item.id;
                              final inCart =
                                  Cart.items.containsKey(
                                      itemId);
                              final quantity = Cart
                                      .items[itemId]
                                      ?.quantity ??
                                  0;

                              return Container(
                                margin:
                                    const EdgeInsets.only(
                                        bottom: 12),
                                padding:
                                    const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: inCart
                                      ? theme.colorScheme
                                          .primary
                                          .withOpacity(0.12)
                                      : theme.colorScheme
                                          .surface,
                                  borderRadius:
                                      BorderRadius.circular(
                                          16),
                                  border: Border.all(
                                    color: inCart
                                        ? theme.colorScheme
                                            .primary
                                            .withOpacity(
                                                0.3)
                                        : theme.colorScheme
                                            .outline
                                            .withOpacity(
                                                0.1),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    ClipRRect(
                                      borderRadius:
                                          BorderRadius
                                              .circular(12),
                                      child: imageUrl
                                              .isNotEmpty
                                          ? Image.network(
                                              imageUrl,
                                              width: 80,
                                              height: 80,
                                              fit:
                                                  BoxFit.cover,
                                            )
                                          : Container(
                                              width: 80,
                                              height: 80,
                                              color: theme
                                                  .colorScheme
                                                  .primary
                                                  .withOpacity(
                                                      0.1),
                                              child: Icon(
                                                Icons
                                                    .fastfood_rounded,
                                                color: theme
                                                    .colorScheme
                                                    .primary,
                                                size: 40,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(
                                        width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                        children: [
                                          Text(
                                            title,
                                            style: theme
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                              fontWeight:
                                                  FontWeight
                                                      .w600,
                                            ),
                                          ),
                                          const SizedBox(
                                              height: 4),
                                          Text(
                                            description,
                                            maxLines: 2,
                                            overflow: TextOverflow
                                                .ellipsis,
                                            style: theme
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(
                                              height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                            children: [
                                              Text(
                                                '\$$price',
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                  fontWeight:
                                                      FontWeight
                                                          .bold,
                                                  color: theme
                                                      .colorScheme
                                                      .primary,
                                                ),
                                              ),

                                              /// FIXED BUTTONS
                                              inCart
                                                  ? Container(
                                                      decoration:
                                                          BoxDecoration(
                                                        color: theme
                                                            .colorScheme
                                                            .primary,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                12),
                                                      ),
                                                      child:
                                                          Row(
                                                        children: [
                                                          IconButton(
                                                            icon: Icon(
                                                              Icons.remove_rounded,
                                                              size: 20,
                                                              color: theme.colorScheme.onPrimary,
                                                            ),
                                                            onPressed: () {
                                                              Cart.removeItem(itemId);
                                                              _updateCart();
                                                            },
                                                          ),
                                                          Text(
                                                            '$quantity',
                                                            style: theme.textTheme.titleMedium?.copyWith(
                                                              fontWeight: FontWeight.bold,
                                                              color: theme.colorScheme.onPrimary,
                                                            ),
                                                          ),
                                                          IconButton(
                                                            icon: Icon(
                                                              Icons.add_rounded,
                                                              size: 20,
                                                              color: theme.colorScheme.onPrimary,
                                                            ),
                                                            onPressed: () {
                                                              Cart.addItem(itemId, title, price, imageUrl);
                                                              _updateCart();
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : FilledButton.icon(
                                                      onPressed:
                                                          () {
                                                        Cart.addItem(itemId, title, price, imageUrl);
                                                        _updateCart();
                                                      },
                                                      icon: const Icon(
                                                        Icons.add_shopping_cart_rounded,
                                                        size: 18,
                                                      ),
                                                      label: const Text('Add'),
                                                    ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
