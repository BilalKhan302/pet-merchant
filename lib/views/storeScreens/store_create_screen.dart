import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/colors.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/shopProviders/merchant_shop_providers.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';

class StoreCreateScreen extends ConsumerStatefulWidget {
  const StoreCreateScreen({super.key});

  @override
  ConsumerState<StoreCreateScreen> createState() => _StoreCreateScreenState();
}

class _StoreCreateScreenState extends ConsumerState<StoreCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _introController = TextEditingController();

  String? _selectedBusinessHours;
  File? _selectedAvatar;
  final List<String> _selectedServiceTypes = [];

  final List<String> _businessHoursOptions = [
    '09:00-18:00',
    '09:00-20:00',
    '09:00-22:00',
    'Any time',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _introController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedAvatar = File(image.path));
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServiceTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.tr('common_required')),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await ref
        .read(merchantShopProvider.notifier)
        .createShopWithFile(
          name: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          latitude: '0',
          longitude: '0',
          businessHours: _selectedBusinessHours ?? '09:00-18:00',
          description: _introController.text,
          serviceTypes: _selectedServiceTypes.join(','),
          avatarFile: _selectedAvatar,
        );

    final state = ref.read(merchantShopProvider);
    if (state.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!), backgroundColor: Colors.red),
        );
      }
    } else if (state.successMsg != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ref.tr('store_create_success')),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shopState = ref.watch(merchantShopProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: Text(
          ref.tr('store_create_title'),
          style: TextStyle(
            color: const Color(0xFF2D3436),
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: shopState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.tr('store_avatar_label'),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3436),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Container(
                          width: 100.w,
                          height: 100.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.3),
                            ),
                            image: _selectedAvatar != null
                                ? DecorationImage(
                                    image: FileImage(_selectedAvatar!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _selectedAvatar == null
                              ? Icon(
                                  Icons.add_a_photo,
                                  size: 32.sp,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _buildInputField(
                      label: ref.tr('store_name_label'),
                      hint: ref.tr('store_name_hint'),
                      controller: _nameController,
                      validator: (v) =>
                          v!.isEmpty ? ref.tr('common_required') : null,
                    ),
                    _buildInputField(
                      label: ref.tr('store_phone_label'),
                      hint: ref.tr('store_phone_hint'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          v!.isEmpty ? ref.tr('common_required') : null,
                    ),
                    _buildInputField(
                      label: ref.tr('store_address_label'),
                      hint: ref.tr('store_address_hint'),
                      controller: _addressController,
                      maxLines: 2,
                      validator: (v) =>
                          v!.isEmpty ? ref.tr('common_required') : null,
                    ),
                    _buildBusinessHoursDropdown(),
                    _buildInputField(
                      label: ref.tr('store_intro_label'),
                      hint: ref.tr('store_intro_hint'),
                      controller: _introController,
                      maxLines: 3,
                    ),
                    _buildServiceTypeSelector(),
                    SizedBox(height: 32.h),
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          ref.tr('store_btn_create'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBusinessHoursDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('store_hours_weekday'),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 8.h),
        DropdownButtonFormField<String>(
          value: _selectedBusinessHours,
          dropdownColor: Colors.white,
          hint: Text(
            ref.tr('store_hours_hint'),
            style: TextStyle(color: Colors.grey, fontSize: 13.sp),
          ),
          items: _businessHoursOptions.map((hour) {
            return DropdownMenuItem(
              value: hour,
              child: Text(
                hour == 'Any time' ? ref.tr('store_hours_anytime') : hour,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF2D3436),
                ),
              ),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedBusinessHours = val),
          validator: (v) => v == null ? ref.tr('common_required') : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildServiceTypeSelector() {
    final categories = ref.watch(merchantServiceProvider).categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('store_service_types_label'),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 16.w,
          runSpacing: 12.h,
          children: categories.map((c) {
            final key = c.id.toString();
            final isSelected = _selectedServiceTypes.contains(key);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedServiceTypes.remove(key);
                  } else {
                    _selectedServiceTypes.add(key);
                  }
                });
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: isSelected ? AppColors.primary : Colors.grey[400],
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    c.label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFF2D3436),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey, fontSize: 13.sp),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}
