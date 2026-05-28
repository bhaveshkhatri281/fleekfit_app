import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../features/home/models/product_model.dart';

class AdminProductEditor extends StatefulWidget {
  final ProductModel? product;

  const AdminProductEditor({super.key, this.product});

  @override
  State<AdminProductEditor> createState() => _AdminProductEditorState();
}

class _AdminProductEditorState extends State<AdminProductEditor> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;

  bool _isFeatured = false;
  bool _isTrending = false;
  bool _isNewArrival = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _stockController = TextEditingController(text: p?.stockQuantity.toString() ?? '0');

    if (p != null) {
      _isFeatured = p.isFeatured;
      _isTrending = p.isTrending;
      _isNewArrival = p.isNewArrival;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;
    
    // In a real scenario, we would collect the data, create a ProductModel
    // and pass it to ProductRepository.createProduct or updateProduct.
    // We would also upload any picked images via StorageService.
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Product saved successfully', style: TextStyle(color: AppColors.softWhite)),
        backgroundColor: AppColors.matteBlack,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      appBar: AppBar(
        backgroundColor: AppColors.softWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.matteBlack),
        title: Text(
          widget.product == null ? 'Create Product' : 'Edit Product',
          style: AppTypography.heading.copyWith(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: _saveProduct,
            child: Text(
              'SAVE',
              style: AppTypography.label.copyWith(color: AppColors.matteBlack, letterSpacing: 2.0),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Basic Details', style: AppTypography.heading.copyWith(fontSize: 20)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price (\$)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Initial Stock', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Text('Categorization & Flags', style: AppTypography.heading.copyWith(fontSize: 20)),
              const SizedBox(height: 24),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Featured Product'),
                value: _isFeatured,
                onChanged: (v) => setState(() => _isFeatured = v ?? false),
                activeColor: AppColors.matteBlack,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Trending'),
                value: _isTrending,
                onChanged: (v) => setState(() => _isTrending = v ?? false),
                activeColor: AppColors.matteBlack,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('New Arrival'),
                value: _isNewArrival,
                onChanged: (v) => setState(() => _isNewArrival = v ?? false),
                activeColor: AppColors.matteBlack,
              ),
              const SizedBox(height: 48),
              Text('Media', style: AppTypography.heading.copyWith(fontSize: 20)),
              const SizedBox(height: 16),
              Container(
                width: 120,
                height: 160,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                  color: AppColors.softWhite,
                ),
                child: const Center(
                  child: Icon(Icons.add_a_photo_outlined, color: AppColors.mutedNeutral),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
