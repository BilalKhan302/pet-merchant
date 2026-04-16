import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/employeeProvider/merchant_employee_providers.dart';
import '../../models/employeeModels/merchant_employee_models.dart';

class EmployeeEditScreen extends ConsumerStatefulWidget {
  final MerchantStaffMember? employee;
  const EmployeeEditScreen({super.key, this.employee});

  @override
  ConsumerState<EmployeeEditScreen> createState() => _EmployeeEditScreenState();
}

class _EmployeeEditScreenState extends ConsumerState<EmployeeEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _gender;
  late int? _age;
  late String _phoneNumber;
  late String? _email;
  late String _roleKey;
  late String?
  _startDate; // Changed to String as per new model if needed, or kept as DateTime
  late int _status;
  late List<String> _skillTags;
  late String? _workExperience;
  late String? _certificatePath;

  @override
  void initState() {
    super.initState();
    final e = widget.employee;
    _name = e?.name ?? '';
    _gender = 'gender_secret'; // Not in new model
    _age = null; // Not in new model
    _phoneNumber = e?.phone ?? '';
    _email = null; // Not in new model
    _roleKey = e?.position ?? ''; // Default to empty if new employee
    _startDate = e?.workSchedule; // Using as placeholder for now
    _status = e?.status ?? 1;
    _skillTags = e?.skills.split(',').where((s) => s.isNotEmpty).toList() ?? [];
    _workExperience = null; // Not in new model
    _certificatePath = e?.certificates;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, Color(0xFFFF8E8E)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          ref.tr('employee_edit_title'),
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Center(
              child: SizedBox(
                height: 32.h,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: Icon(Icons.save, size: 16.sp),
                  label: Text(
                    ref.tr('employee_btn_save'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(ref.tr('employee_info_section')),
              SizedBox(height: 12.h),
              _buildFormContainer([
                _buildSubSectionTitle(ref.tr('employee_basic_info')),
                SizedBox(height: 16.h),
                _buildLabel(ref.tr('employee_name_label')),
                _buildTextField(
                  initialValue: _name,
                  hintText: ref.tr('employee_name_hint'),
                  onChanged: (val) => _name = val,
                ),
                SizedBox(height: 20.h),
                _buildLabel(ref.tr('employee_gender_label')),
                _buildDropdown<String>(
                  value: _gender,
                  hintText: ref.tr('employee_gender_hint'),
                  items: ['gender_male', 'gender_female', 'gender_secret'],
                  onChanged: (val) => setState(() => _gender = val!),
                ),
                SizedBox(height: 20.h),
                _buildLabel(ref.tr('employee_age_label')),
                _buildTextField(
                  initialValue: _age?.toString() ?? '',
                  hintText: ref.tr('employee_age_hint'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _age = int.tryParse(val),
                ),
                SizedBox(height: 24.h),
                _buildSubSectionTitle(ref.tr('employee_contact_info')),
                SizedBox(height: 16.h),
                _buildLabel(ref.tr('employee_phone_label')),
                _buildTextField(
                  initialValue: _phoneNumber,
                  hintText: ref.tr('employee_phone_hint'),
                  keyboardType: TextInputType.phone,
                  onChanged: (val) => _phoneNumber = val,
                ),
                SizedBox(height: 20.h),
                _buildLabel(ref.tr('employee_email_label')),
                _buildTextField(
                  initialValue: _email ?? '',
                  hintText: ref.tr('employee_email_hint'),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (val) => _email = val,
                ),
                SizedBox(height: 24.h),
                _buildSubSectionTitle(ref.tr('employee_career_info')),
                SizedBox(height: 16.h),
                _buildLabel(ref.tr('employee_role_label')),
                _buildDynamicRoleDropdown(),
                SizedBox(height: 20.h),
                _buildLabel(ref.tr('employee_start_date_label')),
                _buildDatePicker(),
                SizedBox(height: 20.h),
                _buildLabel(ref.tr('employee_status_label')),
                _buildDropdown<int>(
                  value: _status,
                  items: [
                    {'key': 'employee_status_on_job', 'value': 1},
                    {'key': 'employee_status_leave', 'value': 0},
                  ],
                  onChanged: (val) => setState(() => _status = val!),
                ),
                SizedBox(height: 24.h),
                _buildLabel(ref.tr('employee_skills_label')),
                _buildSkillTags(),
                SizedBox(height: 24.h),
                _buildLabel(ref.tr('employee_experience_label')),
                _buildTextField(
                  initialValue: _workExperience ?? '',
                  hintText: ref.tr('employee_experience_hint'),
                  maxLines: 4,
                  onChanged: (val) => _workExperience = val,
                ),
                SizedBox(height: 24.h),
                _buildLabel(ref.tr('employee_cert_label')),
                _buildCertificateUpload(),
              ]),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF2D3436),
      ),
    );
  }

  Widget _buildSubSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: Colors.grey[500],
      ),
    );
  }

  Widget _buildFormContainer(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14.sp,
          color: const Color(0xFF2D3436),
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String initialValue,
    required String hintText,
    required void Function(String) onChanged,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(fontSize: 14.sp),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.primary),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildDynamicRoleDropdown() {
    final staffState = ref.watch(merchantStaffProvider);
    final apiRoles = staffState.staffTypeList;

    // Provide default roles if the API doesn't return any
    final List<MerchantEmployeeType> roles = apiRoles.isNotEmpty
        ? apiRoles
        : [
            MerchantEmployeeType(
              id: -1,
              typeName: 'Beautician',
              description: 'Default Role',
              status: 1,
            ),
            MerchantEmployeeType(
              id: -2,
              typeName: 'Manager',
              description: 'Default Role',
              status: 1,
            ),
            MerchantEmployeeType(
              id: -3,
              typeName: 'Assistant',
              description: 'Default Role',
              status: 1,
            ),
            MerchantEmployeeType(
              id: -4,
              typeName: 'Receptionist',
              description: 'Default Role',
              status: 1,
            ),
          ];

    // Ensure _roleKey exists in current roles, if not, pick the first one or keep empty if it was empty
    String? currentRoleValue;
    if (_roleKey.isNotEmpty && roles.any((r) => r.typeName == _roleKey)) {
      currentRoleValue = _roleKey;
    } else if (roles.isNotEmpty && _roleKey.isEmpty) {
      // For new employee, default to first role if available
      currentRoleValue = roles.first.typeName;
      // Also update _roleKey so it's ready for saving
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _roleKey.isEmpty) {
          setState(() => _roleKey = currentRoleValue!);
        }
      });
    } else if (roles.isNotEmpty) {
      // If _roleKey is not in list but not empty, maybe it's an old value?
      // Show it anyway or pick first. Let's pick first if it's not in the list.
      currentRoleValue = roles.first.typeName;
    }

    return _buildDropdown<String>(
      value: currentRoleValue ?? roles.first.typeName,
      hintText: ref.tr('employee_role_hint'),
      items: roles
          .map(
            (r) => {'key': r.typeName, 'value': r.typeName, 'isDynamic': true},
          )
          .toList(),
      onChanged: (val) => setState(() => _roleKey = val!),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    String? hintText,
    required List<dynamic> items,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      onChanged: onChanged,
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.primary),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
      items: items.map<DropdownMenuItem<T>>((opt) {
        if (opt is Map) {
          final T val = opt['value'] as T;
          final String key = (opt['key'] ?? '').toString();
          final bool isDynamic = opt['isDynamic'] == true;
          return DropdownMenuItem<T>(
            value: val,
            child: Text(
              isDynamic ? key : ref.tr(key),
              style: TextStyle(fontSize: 14.sp),
            ),
          );
        }
        return DropdownMenuItem<T>(
          value: opt as T,
          child: Text(
            ref.tr(opt.toString()),
            style: TextStyle(fontSize: 14.sp),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _startDate ?? 'mm/dd/yyyy',
            style: TextStyle(
              fontSize: 14.sp,
              color: _startDate == null
                  ? Colors.grey[400]
                  : const Color(0xFF2D3436),
            ),
          ),
          Icon(Icons.calendar_today, size: 20.sp, color: Colors.grey[600]),
        ],
      ),
    );
  }

  Widget _buildSkillTags() {
    final availableTags = [
      'skill_senior_beautician',
      'skill_intermediate_beautician',
      'skill_cat_expert',
      'skill_large_dog_expert',
      'skill_senior_dog_trainer',
      'skill_behavior_correction',
      'skill_experienced',
      'skill_patient_meticulous',
      'skill_financial_exp',
      'skill_warm_service',
    ];

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: availableTags.map((tag) {
        final isSelected = _skillTags.contains(tag);
        return FilterChip(
          label: Text(ref.tr(tag)),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _skillTags.add(tag);
              } else {
                _skillTags.remove(tag);
              }
            });
          },
          selectedColor: AppColors.primary.withOpacity(0.1),
          checkmarkColor: AppColors.primary,
          labelStyle: TextStyle(
            fontSize: 12.sp,
            color: isSelected ? AppColors.primary : Colors.grey[600],
          ),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(
              color: isSelected ? AppColors.primary : Colors.grey[200]!,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCertificateUpload() {
    return GestureDetector(
      onTap: () async {
        final ImagePicker picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: ImageSource.gallery,
        );
        if (image != null) {
          setState(() => _certificatePath = image.path);
        }
      },
      child: Container(
        height: 120.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Colors.grey[300]!,
            style: BorderStyle.solid,
          ),
        ),
        child: _certificatePath == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload,
                    size: 40.sp,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    ref.tr('employee_cert_hint'),
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.file(File(_certificatePath!), fit: BoxFit.cover),
              ),
      ),
    );
  }

  void _save() {
    if (_name.isEmpty || _phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in required fields.')),
      );
      return;
    }

    final employee = MerchantStaffMember(
      id: widget.employee?.id ?? 0,
      name: _name,
      phone: _phoneNumber,
      position: _roleKey,
      avatar: widget.employee?.avatar ?? '',
      skills: _skillTags.join(','),
      certificates: _certificatePath ?? '',
      workSchedule: _startDate ?? '',
      status: _status,
    );

    if (widget.employee == null) {
      ref
          .read(merchantStaffProvider.notifier)
          .createStaffWithFile(
            employee,
            _certificatePath != null ? File(_certificatePath!) : null,
          );
    } else {
      final updates = employee.toJson();
      ref
          .read(merchantStaffProvider.notifier)
          .updateStaffWithFile(
            employee.id,
            updates,
            _certificatePath != null &&
                    _certificatePath != widget.employee!.certificates
                ? File(_certificatePath!)
                : null,
          );
    }

    Navigator.pop(context);
  }
}
