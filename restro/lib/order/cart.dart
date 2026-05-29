// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'menu.dart'; // Access Cart class

// class CartPage extends StatefulWidget {
//   const CartPage({super.key});

//   @override
//   State<CartPage> createState() => _CartPageState();
// }

// class _CartPageState extends State<CartPage> {
//   final User? _user = FirebaseAuth.instance.currentUser;
//   String? _userName;
//   String? _userPhone;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     try {
//       if (_user != null) {
//         // Get Firestore user doc if it exists
//         final userDoc =
//             await FirebaseFirestore.instance.collection('users').doc(_user!.uid).get();

//         if (userDoc.exists) {
//           setState(() {
//             _userName = userDoc.data()?['name'] ?? _user!.displayName ?? 'User';
//             _userPhone = userDoc.data()?['phone'] ?? _user!.phoneNumber ?? 'Not provided';
//           });
//         } else {
//           // fallback if Firestore user doc doesn't exist
//           setState(() {
//             _userName = _user!.displayName ?? 'User';
//             _userPhone = _user!.phoneNumber ?? 'Not provided';
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('Error loading user data: $e');
//     }
//   }

//   void _updateCart() => setState(() {});

//   double _calculateTotal() {
//     double total = 0;
//     for (var item in Cart.items.values) {
//       total += (double.tryParse(item.price) ?? 0) * item.quantity;
//     }
//     return total;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final cartItems = Cart.items.values.toList();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('🛒 Cart'),
//       ),
//       body: cartItems.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.shopping_cart_outlined,
//                     size: 80,
//                     color: theme.colorScheme.primary.withOpacity(0.5),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Your cart is empty',
//                     style: theme.textTheme.titleLarge?.copyWith(
//                       color: theme.colorScheme.onSurfaceVariant,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : Column(
//               children: [
//                 // 🧑‍💼 USER INFO SECTION
//                 Container(
//                   width: double.infinity,
//                   color: theme.colorScheme.surface,
//                   padding: const EdgeInsets.all(16),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       CircleAvatar(
//                         backgroundColor: theme.colorScheme.primary,
//                         radius: 25,
//                         child: const Icon(Icons.person, color: Colors.white),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               _userName ?? 'Loading...',
//                               style: theme.textTheme.titleMedium?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: theme.colorScheme.onSurface,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               'Phone: ${_userPhone ?? 'Loading...'}',
//                               style: theme.textTheme.bodyMedium?.copyWith(
//                                 color: theme.colorScheme.onSurfaceVariant,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Divider(height: 0),

//
//                 Expanded(
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: cartItems.length,
//                     itemBuilder: (context, index) {
//                       final item = cartItems[index];
//                       final itemTotal =
//                           (double.tryParse(item.price) ?? 0) * item.quantity;

//                       return Padding(
//                         padding: const EdgeInsets.only(bottom: 12),
//                         child: Card(
//                           elevation: 2,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(12),
//                             child: Row(
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.circular(8),
//                                   child: item.image.isNotEmpty
//                                       ? Image.network(
//                                           item.image,
//                                           width: 60,
//                                           height: 60,
//                                           fit: BoxFit.cover,
//                                         )
//                                       : Container(
//                                           width: 60,
//                                           height: 60,
//                                           color:
//                                               theme.colorScheme.primaryContainer,
//                                           child: Icon(
//                                             Icons.fastfood,
//                                             color: theme.colorScheme.secondary,
//                                           ),
//                                         ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         item.title,
//                                         style: theme.textTheme.titleMedium
//                                             ?.copyWith(
//                                           fontWeight: FontWeight.w600,
//                                           color: theme.colorScheme.onSurface,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '\$${item.price} each',
//                                         style: theme.textTheme.bodySmall
//                                             ?.copyWith(
//                                           color: theme
//                                               .colorScheme.onSurfaceVariant,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 8),
//                                       Row(
//                                         children: [
//                                           IconButton(
//                                             onPressed: () {
//                                               Cart.removeItem(item.id);
//                                               _updateCart();
//                                             },
//                                             icon: const Icon(
//                                                 Icons.remove_circle),
//                                             color:
//                                                 theme.colorScheme.primary,
//                                             iconSize: 28,
//                                           ),
//                                           Text(
//                                             '${item.quantity}',
//                                             style: theme.textTheme.titleMedium
//                                                 ?.copyWith(
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                           IconButton(
//                                             onPressed: () {
//                                               Cart.addItem(
//                                                   item.id,
//                                                   item.title,
//                                                   item.price,
//                                                   item.image);
//                                               _updateCart();
//                                             },
//                                             icon:
//                                                 const Icon(Icons.add_circle),
//                                             color:
//                                                 theme.colorScheme.primary,
//                                             iconSize: 28,
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Text(
//                                   '\$${itemTotal.toStringAsFixed(2)}',
//                                   style: theme.textTheme.titleMedium?.copyWith(
//                                     fontWeight: FontWeight.bold,
//                                     color: theme.colorScheme.primary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),

//                 // 💰 TOTAL + CHECKOUT
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color:
//                         theme.cardTheme.color ?? theme.colorScheme.surface,
//                     boxShadow: [
//                       BoxShadow(
//                         color: theme.shadowColor.withOpacity(0.1),
//                         blurRadius: 8,
//                         offset: const Offset(0, -2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       Row(
//                         mainAxisAlignment:
//                             MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             'Total:',
//                             style: theme.textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             '\$${_calculateTotal().toStringAsFixed(2)}',
//                             style: theme.textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                               color: theme.colorScheme.primary,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           onPressed: () {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(
//                                   'Checkout functionality coming soon!',
//                                 ),
//                               ),
//                             );
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: theme.colorScheme.primary,
//                             foregroundColor: Colors.white,
//                             padding:
//                                 const EdgeInsets.symmetric(vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           child: const Text(
//                             'Checkout',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }
// }
