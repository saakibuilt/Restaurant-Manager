// @author Saksham Nirula
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class MenuConfigPage extends StatefulWidget {
  const MenuConfigPage({super.key});

  @override
  State<MenuConfigPage> createState() => _MenuConfigPageState();
}

class _MenuConfigPageState extends State<MenuConfigPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String? _selectedCategory;
  bool _isSaving = false;
  XFile? _selectedImageFile;
  String? _uploadedImageUrl;

  // ---------------- ADD CATEGORY ----------------
  Future<void> _addCategory() async {
    final name = _categoryController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final docRef = _firestore.collection('menu').doc(name);

      // prevent overwriting if category already exists
      final docSnap = await docRef.get();
      if (!docSnap.exists) {
        await docRef.set({
          'name': name,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      _categoryController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully completed: Category "$name" added successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // ---------------- EDIT CATEGORY ----------------
  Future<void> _editCategory(String oldName) async {
    _categoryController.text = oldName;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Category'),
        content: TextField(
          controller: _categoryController,
          decoration: const InputDecoration(labelText: 'Category Name'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _categoryController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = _categoryController.text.trim();
              if (newName.isEmpty || newName == oldName) {
                Navigator.pop(context);
                return;
              }
              Navigator.pop(context);
              
              // Copy to new category and delete old
              final oldDoc = await _firestore.collection('menu').doc(oldName).get();
              await _firestore.collection('menu').doc(newName).set(oldDoc.data()!);
              
              final items = await _firestore.collection('menu').doc(oldName).collection('items').get();
              for (var item in items.docs) {
                await _firestore.collection('menu').doc(newName).collection('items').add(item.data());
              }
              
              await _firestore.collection('menu').doc(oldName).delete();
              _categoryController.clear();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Successfully completed: Category renamed to "$newName"')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- DELETE CATEGORY ----------------
  Future<void> _deleteCategory(String catName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "$catName" and all its items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final items = await _firestore.collection('menu').doc(catName).collection('items').get();
      for (var item in items.docs) {
        await item.reference.delete();
      }
      await _firestore.collection('menu').doc(catName).delete();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('🗑️ Category "$catName" deleted')),
        );
      }
    }
  }

  // ---------------- EDIT ITEM ----------------
  Future<void> _editItem(String catName, DocumentSnapshot itemDoc) async {
    final data = itemDoc.data() as Map<String, dynamic>;
    _titleController.text = data['title'] ?? '';
    _descController.text = data['description'] ?? '';
    _priceController.text = data['price']?.toString() ?? '';
    _uploadedImageUrl = data['image'];
    _selectedCategory = catName;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Item'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Item Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text("Camera"),
                      onPressed: () => _pickImage(ImageSource.camera, setDialogState),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.photo_library),
                      label: const Text("Gallery"),
                      onPressed: () => _pickImage(ImageSource.gallery, setDialogState),
                    ),
                  ],
                ),
                if (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Image.network(_uploadedImageUrl!, height: 120, fit: BoxFit.cover),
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
                _priceController.clear();
                _uploadedImageUrl = null;
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await itemDoc.reference.update({
                  'title': _titleController.text.trim(),
                  'description': _descController.text.trim(),
                  'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
                  'image': _uploadedImageUrl ?? '',
                  'updatedAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
                _titleController.clear();
                _descController.clear();
                _priceController.clear();
                _uploadedImageUrl = null;
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Successfully completed: Item updated')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- DELETE ITEM ----------------
  Future<void> _deleteItem(DocumentSnapshot itemDoc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await itemDoc.reference.delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🗑️ Item deleted')),
        );
      }
    }
  }

  // ---------------- IMAGE PICK & UPLOAD ----------------
  Future<void> _pickImage(ImageSource source, StateSetter setDialogState) async {
    try {
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 75);
      if (pickedFile == null) return;

      setDialogState(() {
        _selectedImageFile = pickedFile;
        _isSaving = true;
        _uploadedImageUrl = null;
      });

      final fileName = 'menu_images/${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';
      final ref = _storage.ref().child(fileName);

      UploadTask uploadTask;
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        uploadTask = ref.putData(bytes);
      } else {
        uploadTask = ref.putFile(File(pickedFile.path));
      }

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();

      setDialogState(() {
        _uploadedImageUrl = url;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully completed: Image uploaded successfully!')),
        );
      }
    } catch (e) {
      setDialogState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    }
  }

  // ---------------- ADD ITEM ----------------
  Future<void> _addItem() async {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a category first')));
      return;
    }

    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final priceText = _priceController.text.trim();

    if (title.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title and price are required')));
      return;
    }

    final price = double.tryParse(priceText) ?? 0.0;

    setState(() => _isSaving = true);
    try {
      await _firestore
          .collection('menu')
          .doc(_selectedCategory)
          .collection('items')
          .add({
        'title': title,
        'description': desc,
        'price': price,
        'image': _uploadedImageUrl ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _titleController.clear();
      _descController.clear();
      _priceController.clear();
      _selectedImageFile = null;
      _uploadedImageUrl = null;

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Successfully completed: Item "$title" added successfully')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // ---------------- CATEGORY DIALOG ----------------
  void _showAddCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Category'),
        content: TextField(
          controller: _categoryController,
          decoration: const InputDecoration(labelText: 'Category Name'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _categoryController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addCategory();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ---------------- ITEM DIALOG ----------------
  void _showAddItemDialog() async {
    final categoriesSnapshot = await _firestore.collection('menu').get();
    if (categoriesSnapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add a category first')));
      return;
    }

    final categoryNames = categoriesSnapshot.docs
        .map((doc) => doc.id)
        .toList();

    _selectedCategory ??= categoryNames.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Item'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: categoryNames
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => _selectedCategory = val),
                  decoration: const InputDecoration(labelText: 'Select Category'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Item Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text("Camera"),
                      onPressed: () =>
                          _pickImage(ImageSource.camera, setDialogState),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.photo_library),
                      label: const Text("Gallery"),
                      onPressed: () =>
                          _pickImage(ImageSource.gallery, setDialogState),
                    ),
                  ],
                ),
                if (_selectedImageFile != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: kIsWeb
                          ? FutureBuilder<Uint8List>(
                              future: _selectedImageFile!.readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(snapshot.data!,
                                      height: 120, fit: BoxFit.cover);
                                }
                                return const SizedBox(
                                  height: 120,
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                );
                              },
                            )
                          : Image.file(File(_selectedImageFile!.path),
                              height: 120, fit: BoxFit.cover),
                    ),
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
                _priceController.clear();
                _selectedImageFile = null;
                _uploadedImageUrl = null;
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _addItem();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Configuration'),
        actions: [
          IconButton(
            tooltip: 'Add Category',
            icon: const Icon(Icons.add_box_outlined),
            onPressed: _showAddCategoryDialog,
          ),
          IconButton(
            tooltip: 'Add Item',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _showAddItemDialog,
          ),
        ],
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('menu').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text('No categories yet. Tap "+" to add one.'));
                }

                final categories = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final catName = cat.id;

                    return Slidable(
                      key: ValueKey(catName),
                      endActionPane: ActionPane(
                        motion: const ScrollMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) => _editCategory(catName),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            icon: Icons.edit,
                            label: 'Edit',
                          ),
                          SlidableAction(
                            onPressed: (_) => _deleteCategory(catName),
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            icon: Icons.delete,
                            label: 'Delete',
                          ),
                        ],
                      ),
                      child: ExpansionTile(
                        title: Text(
                          catName,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        children: [
                          StreamBuilder<QuerySnapshot>(
                            stream: _firestore
                                .collection('menu')
                                .doc(catName)
                                .collection('items')
                                .orderBy('createdAt', descending: true)
                                .snapshots(),
                            builder: (context, itemsSnap) {
                              if (!itemsSnap.hasData ||
                                  itemsSnap.data!.docs.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text('No items yet in this category.'),
                                );
                              }

                              final items = itemsSnap.data!.docs;
                              return Column(
                                children: items.map((itemDoc) {
                                  final data =
                                      itemDoc.data() as Map<String, dynamic>;
                                  return Slidable(
                                    key: ValueKey(itemDoc.id),
                                    endActionPane: ActionPane(
                                      motion: const ScrollMotion(),
                                      children: [
                                        SlidableAction(
                                          onPressed: (_) => _editItem(catName, itemDoc),
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          icon: Icons.edit,
                                          label: 'Edit',
                                        ),
                                        SlidableAction(
                                          onPressed: (_) => _deleteItem(itemDoc),
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          icon: Icons.delete,
                                          label: 'Delete',
                                        ),
                                      ],
                                    ),
                                    child: ListTile(
                                      leading: (data['image'] != null &&
                                              (data['image'] as String).isNotEmpty)
                                          ? Image.network(data['image'],
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover)
                                          : const Icon(Icons.fastfood),
                                      title: Text(data['title'] ?? ''),
                                      subtitle: Text(data['description'] ?? ''),
                                      trailing: Text(
                                        '\$${data['price']?.toString() ?? '0.00'}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}