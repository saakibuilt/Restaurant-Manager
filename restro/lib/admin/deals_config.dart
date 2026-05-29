// @author Saksham Nirula
// lib/deals_config_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DealsConfigPage extends StatefulWidget {
  const DealsConfigPage({super.key});

  @override
  State<DealsConfigPage> createState() => _DealsConfigPageState();
}

class _DealsConfigPageState extends State<DealsConfigPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();

  String _selectedType = 'percent'; // default type


  Future<void> _saveDeal() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final valText = _valueController.text.trim();

    if (title.isEmpty || desc.isEmpty || valText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final value = double.tryParse(valText) ?? 0.0;

    await _firestore.collection('deals').add({
      'title': title,
      'description': desc,
      'value': value,
      'type': _selectedType,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _descController.clear();
    _valueController.clear();
    setState(() => _selectedType = 'percent');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Successfully completed: Deal added successfully')),
    );
  }


  void _showAddDealDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF5), // 🍦 creamy background
        title: const Text(
          'Add New Deal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black, // 🖤 consistent with theme1 titles
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Deal Title',
                  hintText: 'e.g., Weekend Offer',
                  labelStyle: TextStyle(color: Colors.black),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g., 20% off on all desserts',
                  labelStyle: TextStyle(color: Colors.black),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _valueController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Deal Value',
                  hintText: 'e.g., 20 or 5.99',
                  labelStyle: TextStyle(color: Colors.black),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _selectedType,
                dropdownColor: const Color(0xFFFFFBF5),
                decoration: const InputDecoration(
                  labelText: 'Deal Type',
                  labelStyle: TextStyle(color: Colors.black),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'percent',
                      child: Text('% Off', style: TextStyle(color: Colors.black))),
                  DropdownMenuItem(
                      value: 'amount',
                      child: Text('\$ Off', style: TextStyle(color: Colors.black))),
                  DropdownMenuItem(
                      value: 'promo',
                      child: Text('Promo', style: TextStyle(color: Colors.black))),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _titleController.clear();
              _descController.clear();
              _valueController.clear();
              setState(() => _selectedType = 'percent');
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.black),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8C42), // 🍊 coral orange
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _saveDeal();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5), // 🍦 theme background
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF8C42), // 🍊 coral orange
        elevation: 2,
        title: const Text(
          'Deals Configuration',
          style: TextStyle(
            color: Colors.white, // 🧁 white title on orange
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            tooltip: 'Add Deal',
            onPressed: _showAddDealDialog,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('deals')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No deals available.\nTap + to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black87),
              ),
            );
          }

          final deals = snapshot.data!.docs;

          return ListView.builder(
            itemCount: deals.length,
            itemBuilder: (context, index) {
              final data = deals[index].data() as Map<String, dynamic>;
              final title = data['title'] ?? 'Untitled';
              final desc = data['description'] ?? '';
              final value = data['value'] ?? 0;
              final type = data['type'] ?? '';
              final typeLabel = type == 'percent'
                  ? '% Off'
                  : type == 'amount'
                      ? '\$ Off'
                      : 'Promo';

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Icon(
                    type == 'promo'
                        ? Icons.card_giftcard
                        : type == 'amount'
                            ? Icons.attach_money
                            : Icons.percent,
                    color: const Color(0xFFFF8C42), // 🍊 orange accent
                    size: 32,
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black, // 🖤 black title
                    ),
                  ),
                  subtitle: Text(
                    desc,
                    style: const TextStyle(
                      color: Colors.black87, // 🩶 description color
                    ),
                  ),
                  trailing: Text(
                    type == 'promo'
                        ? '🎁'
                        : type == 'percent'
                            ? '$value%'
                            : '\$$value',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF8C42), // 🍊 orange amount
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
