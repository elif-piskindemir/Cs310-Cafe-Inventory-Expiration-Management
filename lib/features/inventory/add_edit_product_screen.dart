
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cafe_provider.dart';
import '../../providers/stock_provider.dart';
import '../../services/product_service.dart';
import '../stock/stock_data.dart';
import 'product_info.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductInfo? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final formKey = GlobalKey<FormState>();
  final ProductService _productService = ProductService();

  late TextEditingController nameController;
  late TextEditingController minimumStockController;

  final List<String> categories = [
    'Dairy',
    'Bakery',
    'Beverages',
    'Produce',
    'Meat',
    'Other',
  ];

  final List<String> units = [
    'L',
    'ml',
    'kg',
    'g',
    'pcs',
  ];

  final List<String> storageLocations = [
    'Refrigerator',
    'Freezer',
    'Shelf',
  ];

  late String selectedCategory;
  late String selectedUnit;
  late String selectedStorage;

  bool isSaving = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.product?.name ?? '',
    );

    minimumStockController = TextEditingController(
      text: widget.product?.minimumStock.toString() ?? '6',
    );

    selectedCategory = widget.product?.category ?? 'Dairy';
    selectedUnit = widget.product?.unit ?? 'L';
    selectedStorage =
        widget.product?.storageLocation ?? 'Refrigerator';
  }

  @override
  void dispose() {
    nameController.dispose();
    minimumStockController.dispose();
    super.dispose();
  }

  Future<void> saveProduct() async {
    if (!formKey.currentState!.validate()) return;

    final cafeId = context.read<CafeProvider>().activeCafeId;

    if (cafeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No cafe selected.')),
      );
      return;
    }

    final name = nameController.text.trim();
    final minimumStock =
    double.parse(minimumStockController.text.trim());

    final stock = context.read<StockProvider>();
    final oldProduct = widget.product;

    if (isEditing && name != oldProduct!.name) {
      final hasBatches =
          stock.batchesFor(oldProduct.name).isNotEmpty;

      final hasHistory = stock.history().any(
            (transaction) => transaction.productName == oldProduct.name,
      );

      if (hasBatches || hasHistory) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cannot rename a product with existing stock history.',
            ),
          ),
        );
        return;
      }
    }

    setState(() {
      isSaving = true;
    });

    try {
      final duplicate = await _productService.nameExists(
        cafeId,
        name,
        excludeId: oldProduct?.id,
      );

      if (duplicate) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This product already exists.'),
          ),
        );
        return;
      }

      final product = ProductInfo(
        id: oldProduct?.id,
        name: name,
        category: selectedCategory,
        unit: selectedUnit,
        storageLocation: selectedStorage,
        minimumStock: minimumStock,
      );

      if (isEditing) {
        await _productService.updateProduct(cafeId, product);
      } else {
        await _productService.addProduct(cafeId, product);
      }

      if (!mounted) return;

      Navigator.pop(context, product);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save product: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: 24,
            ),
            children: [
              Text(
                'S07 • Product Management',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Product name',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 9),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter product name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a product name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Unit',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: selectedUnit,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: units.map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedUnit = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Storage location',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: selectedStorage,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: storageLocations.map((location) {
                  return DropdownMenuItem(
                    value: location,
                    child: Text(location),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStorage = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Minimum stock level',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 9),
              TextFormField(
                controller: minimumStockController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Enter minimum quantity',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = double.tryParse(
                    value?.trim() ?? '',
                  );

                  if (number == null || number < 0) {
                    return 'Enter a valid non-negative number.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: isSaving ? null : saveProduct,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : Text(
                    isEditing ? 'Save Changes' : 'Add Product',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
