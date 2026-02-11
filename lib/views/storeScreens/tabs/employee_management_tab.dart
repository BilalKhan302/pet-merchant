import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/employeeProvider/merchant_employee_providers.dart';
import '../../../models/employeeModels/merchant_employee_models.dart';
import '../../storeScreens/employee_edit_screen.dart';
import '../../storeScreens/employee_permissions_screen.dart';
import '../../storeScreens/employee_scheduling_screen.dart';

class EmployeeManagementTab extends ConsumerWidget {
  const EmployeeManagementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(merchantStaffProvider);
    final filteredEmployees = ref.watch(filteredMerchantStaffProvider);
    final notifier = ref.read(merchantStaffProvider.notifier);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref),
          SizedBox(height: 20.h),
          _buildFilters(ref, state, notifier),
          SizedBox(height: 20.h),
          _buildEmployeeTable(context, ref, filteredEmployees, notifier),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          ref.tr('store_employee_list'),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EmployeeEditScreen(),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Text(
            ref.tr('store_btn_add_employee'),
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(
    WidgetRef ref,
    MerchantStaffState state,
    MerchantStaffNotifier notifier,
  ) {
    return Column(
      children: [
        TextField(
          onChanged: (val) => notifier.setSearchQuery(val),
          decoration: InputDecoration(
            hintText: ref.tr('employee_search_placeholder'),
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13.sp),
            prefixIcon: Icon(
              Icons.search,
              color: Colors.grey[400],
              size: 20.sp,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 0.h),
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
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildFilterDropdown<String>(
                ref: ref,
                value: state.filterRole,
                hint: ref.tr('employee_all_positions'),
                items: [
                  'store_role_manager',
                  'store_role_beautician',
                  'store_role_trainer',
                  'store_role_caregiver',
                  'store_role_cashier',
                ],
                onChanged: (val) => notifier.setFilterRole(val),
              ),
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: _buildFilterDropdown<int>(
                ref: ref,
                value: state.filterStatus,
                hint: ref.tr('employee_all_states'),
                items: [
                  {'key': 'employee_status_on_job', 'value': 1},
                  {'key': 'employee_status_leave', 'value': 0},
                ],
                onChanged: (val) => notifier.setFilterStatus(val),
              ),
            ),
            SizedBox(width: 6.w),
            SizedBox(
              height: 40.h,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3498DB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  minimumSize: Size(40.w, 40.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  ref.tr('employee_btn_filter'),
                  style: TextStyle(fontSize: 11.sp),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterDropdown<T>({
    required WidgetRef ref,
    required T? value,
    required String hint,
    required List<dynamic> items,
    required void Function(T?) onChanged,
  }) {
    return SizedBox(
      height: 40.h,
      child: DropdownButtonFormField<T>(
        value: value,
        onChanged: onChanged,
        dropdownColor: Colors.white,
        style: TextStyle(fontSize: 12.sp, color: const Color(0xFF2D3436)),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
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
        hint: Text(hint, style: TextStyle(color: Colors.grey[400])),
        icon: Icon(Icons.keyboard_arrow_down, size: 18.sp),
        items: [
          DropdownMenuItem<T>(value: null, child: Text(hint)),
          ...items.map((opt) {
            if (opt is String) {
              return DropdownMenuItem<T>(
                value: opt as T,
                child: Text(ref.tr(opt)),
              );
            } else {
              return DropdownMenuItem<T>(
                value: opt['value'] as T,
                child: Text(ref.tr(opt['key'] as String)),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildEmployeeTable(
    BuildContext context,
    WidgetRef ref,
    List<MerchantStaffMember> employees,
    MerchantStaffNotifier notifier,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24.w,
          horizontalMargin: 16.w,
          headingRowColor: MaterialStateProperty.all(const Color(0xFFFBFBFE)),
          columns: [
            DataColumn(label: _buildColTitle(ref.tr('employee_col_info'))),
            DataColumn(label: _buildColTitle(ref.tr('employee_col_post'))),
            DataColumn(label: _buildColTitle(ref.tr('employee_col_contact'))),
            DataColumn(label: _buildColTitle(ref.tr('employee_col_tags'))),
            DataColumn(label: _buildColTitle(ref.tr('employee_col_state'))),
            DataColumn(label: _buildColTitle(ref.tr('employee_col_operate'))),
          ],
          rows: employees.map((employee) {
            return DataRow(
              cells: [
                DataCell(_buildEmployeeInfoCell(employee)),
                DataCell(
                  Text(
                    ref.tr(employee.position),
                    style: TextStyle(fontSize: 13.sp),
                  ),
                ),
                DataCell(
                  Text(
                    employee.phone,
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
                  ),
                ),
                DataCell(_buildSkillTagsCell(ref, employee.skills.split(','))),
                DataCell(_buildStatusCell(ref, employee.status)),
                DataCell(_buildOperateCell(context, ref, employee, notifier)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildColTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: Colors.grey[700],
      ),
    );
  }

  Widget _buildEmployeeInfoCell(MerchantStaffMember employee) {
    return Row(
      children: [
        if (employee.avatar.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.network(
              employee.avatar,
              width: 32.w,
              height: 32.w,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            width: 32.w,
            height: 32.w,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F2F6),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                employee.name.isNotEmpty
                    ? employee.name.substring(0, 1).toUpperCase()
                    : "?",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        SizedBox(width: 12.w),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              employee.name,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D3436),
              ),
            ),
            Text(
              employee.phone,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[400]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSkillTagsCell(WidgetRef ref, List<String> tags) {
    if (tags.isEmpty) return const Text('-');
    return Wrap(
      spacing: 4.w,
      children: tags.take(2).map((tag) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F4FD),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: Text(
            ref.tr(tag),
            style: TextStyle(fontSize: 10.sp, color: const Color(0xFF3498DB)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatusCell(WidgetRef ref, int status) {
    final isOnJob = status == 1;
    final statusKey = isOnJob
        ? 'employee_status_on_job'
        : 'employee_status_leave';
    return Text(
      ref.tr(statusKey),
      style: TextStyle(
        fontSize: 13.sp,
        color: isOnJob ? const Color(0xFF2ECC71) : Colors.grey[400],
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildOperateCell(
    BuildContext context,
    WidgetRef ref,
    MerchantStaffMember employee,
    MerchantStaffNotifier notifier,
  ) {
    return Row(
      children: [
        _buildTableAction(
          label: ref.tr('store_btn_edit'),
          color: const Color(0xFF3498DB),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmployeeEditScreen(employee: employee),
              ),
            );
          },
        ),
        SizedBox(width: 8.w),
        _buildTableAction(
          label: ref.tr('store_btn_scheduling'),
          color: const Color(0xFF3498DB),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmployeeSchedulingScreen(
                  initialEmployeeId: employee.id.toString(),
                ),
              ),
            );
          },
        ),
        SizedBox(width: 8.w),
        _buildTableAction(
          label: ref.tr('employee_btn_permissions'),
          color: const Color(0xFF3498DB),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    EmployeePermissionsScreen(initialEmployee: employee),
              ),
            );
          },
        ),
        SizedBox(width: 8.w),
        _buildTableAction(
          label: ref.tr('employee_btn_delete'),
          color: Colors.red[300]!,
          onPressed: () => notifier.deleteStaff(employee.id),
          isOutline: false,
          bgColor: Colors.red[50]!,
        ),
      ],
    );
  }

  Widget _buildTableAction({
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isOutline = true,
    Color? bgColor,
  }) {
    return SizedBox(
      height: 28.h,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor ?? Colors.transparent,
          side: isOutline ? BorderSide(color: color) : BorderSide.none,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
