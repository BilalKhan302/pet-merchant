import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import '../../models/serviceModels/merchant_service_models.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ServiceEditScreen extends ConsumerStatefulWidget {
  final MerchantServiceItem? service;
  const ServiceEditScreen({super.key, this.service});

  @override
  ConsumerState<ServiceEditScreen> createState() => _ServiceEditScreenState();
}

class _ServiceEditScreenState extends ConsumerState<ServiceEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;

  int? _selectedServiceTypeId;
  String? _selectedCategoryName;
  List<String> _selectedPetTypes = [];
  List<String> _selectedTags = [];
  int _selectedStatus = 1;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service?.name);
    _descriptionController = TextEditingController(
      text: widget.service?.description,
    );
    _priceController = TextEditingController(
      text: widget.service?.price.toString(),
    );
    _durationController = TextEditingController(
      text: widget.service?.duration.toString(),
    );

    if (widget.service != null) {
      _selectedServiceTypeId = widget.service!.serviceTypeId;
      _selectedCategoryName = widget.service!.category;
      _selectedPetTypes = widget.service!.petTypes
          .split(',')
          .where((e) => e.trim().isNotEmpty)
          .map((e) => e.trim())
          .toList();
      _selectedTags = widget.service!.tags
          .split(',')
          .where((e) => e.trim().isNotEmpty)
          .map((e) => e.trim())
          .toList();
      _selectedStatus = widget.service!.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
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
      final notifier = ref.read(merchantServiceProvider.notifier);

      if (widget.service == null) {
        final item = MerchantServiceItem(
          id: 0,
          serviceTypeId: _selectedServiceTypeId ?? 0,
          category: _selectedCategoryName ?? '',
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.tryParse(_priceController.text) ?? 0.0,
          duration: int.tryParse(_durationController.text) ?? 0,
          petTypes: _selectedPetTypes.join(','),
          tags: _selectedTags.join(','),
          status: _selectedStatus,
          imageUrl: '',
          sortOrder: 0,
        );
        await notifier.createServiceWithFile(item, _selectedImage);
      } else {
        final updates = <String, dynamic>{
          'category': _selectedCategoryName,
          'service_type_id': _selectedServiceTypeId,
          'name': _nameController.text,
          'description': _descriptionController.text,
          'price': double.tryParse(_priceController.text),
          'duration': int.tryParse(_durationController.text),
          'pet_types': _selectedPetTypes.join(','),
          'tags': _selectedTags.join(','),
          'status': _selectedStatus,
        };
        await notifier.updateServiceWithFile(
          widget.service!.id,
          updates,
          _selectedImage,
        );
      }
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.service != null;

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
          ref.tr(isEdit ? 'service_edit_title' : 'service_add_title'),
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
              ref.tr('service_save_btn'),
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
                _buildSectionTitle(ref.tr('service_name_label')),
                _buildTextField(
                  controller: _nameController,
                  hint: ref.tr('service_name_hint'),
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_category_label')),
                _buildDropdown(),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_description_label')),
                _buildTextField(
                  controller: _descriptionController,
                  hint: ref.tr('service_description_hint'),
                  maxLines: 4,
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_price_label')),
                _buildTextField(
                  controller: _priceController,
                  hint: ref.tr('service_price_hint'),
                  suffix: Text(
                    ref.tr('service_price_currency'),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_duration_label')),
                _buildTextField(
                  controller: _durationController,
                  hint: ref.tr('service_duration_hint'),
                  suffix: Text(
                    ref.tr('service_duration_unit'),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_pet_types_label')),
                _buildPetTypesSelector(),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_tags_label')),
                _buildTagsSelector(),
                SizedBox(height: 20.h),

                _buildSectionTitle(ref.tr('service_image_label')),
                _buildImagePicker(),
                SizedBox(height: 24.h),

                _buildSectionTitle(ref.tr('service_status_label')),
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
              fontSize: 16.sp,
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

  Widget _buildDropdown() {
    final categories = ref.watch(merchantServiceProvider).categories;

    return DropdownButtonFormField<int>(
      value: _selectedServiceTypeId,
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        hintText: ref.tr('service_category_hint'),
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
        return DropdownMenuItem(value: c.id, child: Text(c.label));
      }).toList(),
      onChanged: (val) {
        if (val == null) return;
        final selected = categories.firstWhere((c) => c.id == val);
        setState(() {
          _selectedServiceTypeId = val;
          _selectedCategoryName = selected.label;
        });
      },
      validator: (val) => val == null ? ref.tr('common_required') : null,
    );
  }

  Widget _buildPetTypesSelector() {
    final petTypes = ['small_dog', 'medium_dog', 'large_dog', 'cat', 'other'];
    return Column(
      children: petTypes
          .map(
            (type) => _buildCheckboxItem(
              ref.tr('pet_type_$type'),
              _selectedPetTypes.contains(type),
              (val) {
                setState(() {
                  if (val == true)
                    _selectedPetTypes.add(type);
                  else
                    _selectedPetTypes.remove(type);
                });
              },
            ),
          )
          .toList(),
    );
  }

  Widget _buildTagsSelector() {
    final tags = ['popular', 'recommend', 'new'];
    return Wrap(
      spacing: 12.w,
      children: tags
          .map(
            (tag) => _buildCheckboxItem(
              ref.tr('service_tag_$tag'),
              _selectedTags.contains(tag),
              (val) {
                setState(() {
                  if (val == true)
                    _selectedTags.add(tag);
                  else
                    _selectedTags.remove(tag);
                });
              },
              inWrap: true,
            ),
          )
          .toList(),
    );
  }

  Widget _buildCheckboxItem(
    String label,
    bool isChecked,
    Function(bool?) onChanged, {
    bool inWrap = false,
  }) {
    final widget = InkWell(
      onTap: () => onChanged(!isChecked),
      child: Container(
        margin: EdgeInsets.only(bottom: inWrap ? 0 : 12.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFE),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[100]!),
        ),
        child: Row(
          mainAxisSize: inWrap ? MainAxisSize.min : MainAxisSize.max,
          children: [
            SizedBox(
              width: 20.w,
              height: 20.h,
              child: Checkbox(
                value: isChecked,
                onChanged: onChanged,
                activeColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.r),
                ),
                side: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            SizedBox(width: 8.w),
            Container(width: 2.w, height: 12.h, color: AppColors.primary),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF2D3436)),
            ),
          ],
        ),
      ),
    );
    return inWrap
        ? Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: widget,
          )
        : widget;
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
            : widget.service?.imageUrl != null &&
                  widget.service!.imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  widget.service!.imageUrl,
                  fit: BoxFit.cover,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 48.sp,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    ref.tr('service_image_hint'),
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    ref.tr('service_image_tip'),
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
        _buildStatusOption(1, ref.tr('service_status_available')),
        SizedBox(width: 12.w),
        _buildStatusOption(0, ref.tr('service_status_removed')),
      ],
    );
  }

  Widget _buildStatusOption(int status, String label) {
    final isSelected = _selectedStatus == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = status),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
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
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
