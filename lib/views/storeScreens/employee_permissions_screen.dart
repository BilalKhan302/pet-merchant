import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/employeeProvider/merchant_employee_providers.dart';
import '../../models/employeeModels/merchant_employee_models.dart';

class EmployeePermissionsScreen extends ConsumerWidget {
  final MerchantStaffMember? initialEmployee;

  const EmployeePermissionsScreen({super.key, this.initialEmployee});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffState = ref.watch(merchantStaffProvider);
    final permState = ref.watch(employeePermissionsProvider);
    final permNotifier = ref.read(employeePermissionsProvider.notifier);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (initialEmployee != null && permState.selectedEmployeeId == null) {
        permNotifier.setSelectedEmployee(
          initialEmployee!.id.toString(),
          staffState.staffList,
        );
      }
    });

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
        title: Text(
          ref.tr('employee_permissions_title'),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: const BackButton(color: Colors.white),
        actions: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 8.h),
            child: ElevatedButton.icon(
              onPressed: () {
                permNotifier.savePermissions(ref);
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.description_outlined,
                size: 16.sp,
                color: AppColors.primary,
              ),
              label: Text(
                ref.tr('employee_permissions_save'),
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.9),
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmployeeSelector(ref, staffState, permState, permNotifier),
            SizedBox(height: 24.h),
            _buildPresetSelector(ref, permState, permNotifier),
            SizedBox(height: 24.h),
            ...permissionCategories.map(
              (cat) =>
                  _buildPermissionCategory(ref, cat, permState, permNotifier),
            ),
            SizedBox(height: 32.h),
            _buildCancelButton(context, ref),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeSelector(
    WidgetRef ref,
    MerchantStaffState staffState,
    EmployeePermissionsState permState,
    EmployeePermissionsNotifier notifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('employee_access_control'),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          ref.tr('employee_select_placeholder'),
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
        ),
        SizedBox(height: 8.h),
        DropdownButtonFormField<String>(
          value: permState.selectedEmployeeId,
          dropdownColor: Colors.white,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 8.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: staffState.staffList.map((e) {
            return DropdownMenuItem(
              value: e.id.toString(),
              child: Text('${e.name} - ${ref.tr(e.position)}'),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null)
              notifier.setSelectedEmployee(val, staffState.staffList);
          },
        ),
      ],
    );
  }

  Widget _buildPresetSelector(
    WidgetRef ref,
    EmployeePermissionsState state,
    EmployeePermissionsNotifier notifier,
  ) {
    final presets = [
      'preset_administrator',
      'preset_store_manager',
      'preset_ordinary_employee',
      'preset_front_desk',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr('employee_preset_title'),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 36.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: presets.length,
            separatorBuilder: (context, index) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final preset = presets[index];
              final isSelected = state.activePreset == preset;
              return GestureDetector(
                onTap: () => notifier.applyPreset(preset),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFE1E1E1),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      ref.tr(preset),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: isSelected ? Colors.white : Colors.grey[600],
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionCategory(
    WidgetRef ref,
    PermissionCategory category,
    EmployeePermissionsState state,
    EmployeePermissionsNotifier notifier,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              ref.tr(category.titleKey),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3436),
              ),
            ),
          ),
          Divider(height: 1, color: Colors.grey[100]),
          ...category.permissions.asMap().entries.map((entry) {
            final permKey = entry.value;
            final isLast = entry.key == category.permissions.length - 1;
            return Column(
              children: [
                SwitchListTile(
                  value: state.permissions[permKey] ?? false,
                  onChanged: (val) => notifier.togglePermission(permKey, val),
                  title: Text(
                    ref.tr(permKey),
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                  ),
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                ),
                if (!isLast)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Divider(height: 1, color: Colors.grey[50]),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          side: BorderSide(color: Colors.grey[300]!),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text(
          ref.tr('btn_cancel'),
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
