import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petmerchant/models/shopModels/merchant_shop_models.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import 'package:petmerchant/viewModels/shopProviders/merchant_shop_providers.dart';
import 'package:petmerchant/viewModels/serviceProvider/merchant_service_provider.dart';

class StoreInfoTab extends ConsumerStatefulWidget {
  const StoreInfoTab({super.key});

  @override
  ConsumerState<StoreInfoTab> createState() => _StoreInfoTabState();
}

class _StoreInfoTabState extends ConsumerState<StoreInfoTab>
    with AutomaticKeepAliveClientMixin {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedBusinessHours;
  List<String> _selectedServiceTypes = [];
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initial data load attempt
    _initializeData();
  }

  @override
  bool get wantKeepAlive => true;

  void _initializeData([ShopInfo? specificInfo]) {
    final info = specificInfo ?? ref.read(merchantShopProvider).shopInfo;
    if (info != null && !_isInitialized) {
      _nameController.text = info.name;
      _phoneController.text = info.phone;
      _addressController.text = info.address;
      _descriptionController.text = info.description;
      _selectedBusinessHours = info.businessHours.split(',').first;
      if (_selectedBusinessHours?.isEmpty ?? true) {
        _selectedBusinessHours = '09:00 - 18:00';
      }
      _selectedServiceTypes = info.serviceTypes.isEmpty
          ? []
          : info.serviceTypes.split(',');
      _isInitialized = true;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final state = ref.watch(merchantShopProvider);
    final notifier = ref.read(merchantShopProvider.notifier);

    // Sync controllers if not initialized and data is available
    if (state.shopInfo != null && !_isInitialized) {
      _initializeData(state.shopInfo);
    }

    // Listen for success or error messages
    ref.listen(merchantShopProvider, (previous, next) {
      // Initialize if data arrived
      if (next.shopInfo != null && !_isInitialized) {
        _initializeData();
      }

      if (next.successMsg != null && next.successMsg != previous?.successMsg) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMsg!),
            backgroundColor: Colors.green,
          ),
        );
        notifier.clearMessages();
        // After success, we might want to "lock in" the new values as the base for change detection
        // but since we are watching the provider, the 'original' in the save button will be the updated one.
      }
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
        notifier.clearMessages();
      }
    });

    if (state.isLoading && state.shopInfo == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOperatingStatus(context, ref, state, notifier),
          SizedBox(height: 24.h),
          _buildBasicInformation(context, ref, state, notifier),
          SizedBox(height: 24.h),
          _buildStoreAlbum(context, ref, state, notifier),
          SizedBox(height: 24.h),
          _buildServiceScope(context, ref, state, notifier),
          SizedBox(height: 32.h),
          _buildSaveButton(context, ref, state, notifier),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildOperatingStatus(
    BuildContext context,
    WidgetRef ref,
    ShopState state,
    MerchantShopNotifier notifier,
  ) {
    final shopInfo = state.shopInfo;
    if (shopInfo == null) return const SizedBox.shrink();
    final isOpen = shopInfo.status == 1;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ref.tr('store_status_label'),
              style: TextStyle(
                fontSize: 15.sp,
                color: const Color(0xFF2D3436),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            ref.tr(isOpen ? 'store_status_open' : 'store_status_closed'),
            style: TextStyle(
              fontSize: 14.sp,
              color: isOpen ? const Color(0xFF2ECC71) : Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.w),
          Switch(
            value: isOpen,
            onChanged: (val) => notifier.updateStatus(val ? 1 : 0),
            activeColor: const Color(0xFF2ECC71),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformation(
    BuildContext context,
    WidgetRef ref,
    ShopState state,
    MerchantShopNotifier notifier,
  ) {
    final shopInfo = state.shopInfo;
    if (shopInfo == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('store_basic_info'),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                ref.tr('store_name_label'),
                _nameController,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildFormField(
                ref.tr('store_phone_label'),
                _phoneController,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _buildFormField(ref.tr('store_address_label'), _addressController),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildHoursDropdown(
                ref,
                ref.tr('store_hours_weekday'),
                _selectedBusinessHours ?? '09:00 - 18:00',
                (val) {
                  if (val != null) {
                    setState(() => _selectedBusinessHours = val);
                  }
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _buildFormField(
          ref.tr('store_intro_label'),
          _descriptionController,
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 12.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: AppColors.primary),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          style: TextStyle(fontSize: 14.sp, color: const Color(0xFF2D3436)),
        ),
      ],
    );
  }

  Widget _buildHoursDropdown(
    WidgetRef ref,
    String label,
    String value,
    void Function(String?) onChanged,
  ) {
    final options = [
      '09:00 - 18:00',
      '09:00 - 20:00',
      '09:00 - 22:00',
      'Any time',
    ];

    // Ensure the current value is in the options, otherwise fallback to first option or add it
    if (!options.contains(value)) {
      options.add(value);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        DropdownButtonFormField<String>(
          dropdownColor: Colors.white,
          value: value,
          items: options.map((opt) {
            return DropdownMenuItem(
              value: opt,
              child: Text(
                opt == 'Any time' ? ref.tr('store_hours_anytime') : opt,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF2D3436),
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 10.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: AppColors.primary),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          icon: Icon(Icons.keyboard_arrow_down, size: 20.sp),
        ),
      ],
    );
  }

  Widget _buildStoreAlbum(
    BuildContext context,
    WidgetRef ref,
    ShopState state,
    MerchantShopNotifier notifier,
  ) {
    final ImagePicker picker = ImagePicker();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('store_album_label'),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 16.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.w,
          children: [
            ...state.photos.asMap().entries.map((entry) {
              final photo = entry.value;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      image: DecorationImage(
                        image: photo.imageUrl.startsWith('http')
                            ? NetworkImage(photo.imageUrl)
                            : FileImage(File(photo.imageUrl)) as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: GestureDetector(
                      onTap: () => notifier.deletePhoto(photo.id),
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            GestureDetector(
              onTap: () async {
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                if (image != null) {
                  notifier.addPhotoWithFile(File(image.path), "album");
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.add, color: Colors.grey[400], size: 32.sp),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServiceScope(
    BuildContext context,
    WidgetRef ref,
    ShopState state,
    MerchantShopNotifier notifier,
  ) {
    if (state.shopInfo == null) return const SizedBox.shrink();

    final categories = ref.watch(merchantServiceProvider).categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('store_scope_label'),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 16.w,
          runSpacing: 8.h,
          children: categories.map((c) {
            final key = c.id.toString();
            final isSelected = _selectedServiceTypes.contains(key);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (_selectedServiceTypes.contains(key)) {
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
      ],
    );
  }

  Widget _buildSaveButton(
    BuildContext context,
    WidgetRef ref,
    ShopState state,
    MerchantShopNotifier notifier,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: state.isLoading
            ? null
            : () {
                final original = state.shopInfo;
                if (original == null) return;

                final currentServiceTypes = _selectedServiceTypes.join(',');

                // Detect changes
                bool hasChanged =
                    _nameController.text != original.name ||
                    _phoneController.text != original.phone ||
                    _addressController.text != original.address ||
                    _descriptionController.text != original.description ||
                    _selectedBusinessHours !=
                        original.businessHours.split(',').first ||
                    currentServiceTypes != original.serviceTypes;

                if (!hasChanged) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ref.tr('no_changes_detected')),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }

                notifier.updateShopInfo(
                  name: _nameController.text,
                  phone: _phoneController.text,
                  address: _addressController.text,
                  description: _descriptionController.text,
                  businessHours: _selectedBusinessHours,
                  serviceTypes: currentServiceTypes,
                );
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: state.isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                ref.tr('store_btn_save'),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
