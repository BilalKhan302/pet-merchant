import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../constants/colors.dart';
import '../../models/productModels/merchant_product_models.dart';
import '../../viewModels/productProvider/merchant_product_providers.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';

class ProductEditScreen extends ConsumerStatefulWidget {
  final MerchantProduct? product;
  const ProductEditScreen({super.key, this.product});

  @override
  ConsumerState<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends ConsumerState<ProductEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;

  String? _selectedCategory;
  int _selectedStatus = 1;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name);
    _descriptionController = TextEditingController(
      text: widget.product?.description,
    );
    _priceController = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: widget.product?.stock.toString() ?? '',
    );

    if (widget.product != null) {
      _selectedCategory = widget.product!.category;
      _selectedStatus = widget.product!.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(merchantProductProvider.notifier);

      if (widget.product == null) {
        final product = MerchantProduct(
          id: 0,
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.tryParse(_priceController.text) ?? 0.0,
          stock: int.tryParse(_stockController.text) ?? 0,
          category: _selectedCategory ?? '',
          imageUrl: '',
          status: _selectedStatus,
          sortOrder: 0,
        );
        await notifier.createProductWithFile(product, _selectedImage);
      } else {
        final updates = <String, dynamic>{
          'name': _nameController.text,
          'description': _descriptionController.text,
          'price': double.tryParse(_priceController.text),
          'stock': int.tryParse(_stockController.text),
          'category': _selectedCategory,
          'status': _selectedStatus,
        };
        await notifier.updateProductWithFile(
          widget.product!.id,
          updates,
          _selectedImage,
        );
      }

      if (mounted) {
        final error = ref.read(merchantProductProvider).error;
        if (error == null) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red),
          );
          ref.read(merchantProductProvider.notifier).clearMessages();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.primary, Color(0xFFFF8E8E)],
            ),
          ),
        ),
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: Text(
          ref.tr(isEdit ? 'product_edit_title' : 'product_add_title'),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              ref.tr('common_save'),
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          padding: EdgeInsets.all(20.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle(ref.tr('product_name_label')),
                _buildTextField(
                  controller: _nameController,
                  hint: ref.tr('product_name_hint'),
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('product_category_label')),
                _buildCategoryDropdown(),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('product_description_label')),
                _buildTextField(
                  controller: _descriptionController,
                  hint: ref.tr('product_description_hint'),
                  maxLines: 3,
                ),
                SizedBox(height: 20.h),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(ref.tr('product_price_label')),
                          _buildTextField(
                            controller: _priceController,
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                            suffix: Text(
                              '¥',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(ref.tr('product_stock_label')),
                          _buildTextField(
                            controller: _stockController,
                            hint: '0',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('product_image_label')),
                _buildImagePicker(),
                SizedBox(height: 24.h),

                _buildSectionTitle(ref.tr('product_status_label')),
                _buildStatusSelector(),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3436),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13.sp),
        suffixIcon: suffix != null
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [suffix],
                ),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFFBFBFE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
      validator: (val) =>
          val == null || val.isEmpty ? ref.tr('common_required') : null,
    );
  }

  Widget _buildCategoryDropdown() {
    final categories = ref.watch(merchantServiceProvider).categories;
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        hintText: ref.tr('product_category_hint'),
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13.sp),
        filled: true,
        fillColor: const Color(0xFFFBFBFE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
      items: categories.map((c) {
        return DropdownMenuItem(value: c.label, child: Text(c.label));
      }).toList(),
      onChanged: (val) => setState(() => _selectedCategory = val),
      validator: (val) => val == null ? ref.tr('common_required') : null,
    );
  }

  Widget _buildImagePicker() {
    return InkWell(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 160.h,
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFE),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Colors.grey[200]!,
            style: BorderStyle.solid,
          ),
        ),
        child: _selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.file(_selectedImage!, fit: BoxFit.cover),
              )
            : widget.product?.imageUrl != null &&
                  widget.product!.imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  widget.product!.imageUrl,
                  fit: BoxFit.cover,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 40.sp,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    ref.tr('product_image_hint'),
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    ref.tr('product_image_tip'),
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey[400]),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatusSelector() {
    return Row(
      children: [
        _buildStatusOption(1, ref.tr('product_status_available')),
        SizedBox(width: 12.w),
        _buildStatusOption(0, ref.tr('product_status_removed')),
      ],
    );
  }

  Widget _buildStatusOption(int status, String label) {
    final isSelected = _selectedStatus == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = status),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : const Color(0xFFFBFBFE),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey[200]!,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
