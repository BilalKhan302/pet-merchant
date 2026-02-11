import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:petmerchant/viewModels/employeeProvider/merchant_employee_providers.dart';
import '../../viewModels/languageProvider/language_provider.dart';

class EditingScheduleDialog extends ConsumerStatefulWidget {
  final WorkSchedule schedule;

  const EditingScheduleDialog({super.key, required this.schedule});

  @override
  ConsumerState<EditingScheduleDialog> createState() =>
      _EditingScheduleDialogState();
}

class _EditingScheduleDialogState extends ConsumerState<EditingScheduleDialog> {
  late DateTime _selectedDate;
  late String _selectedStartTime;
  late String _selectedEndTime;
  late String _selectedType;
  late TextEditingController _remarkController;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.schedule.date;
    _selectedStartTime = widget.schedule.startTime;
    _selectedEndTime = widget.schedule.endTime;
    _selectedType = widget.schedule.typeKey;
    _remarkController = TextEditingController(text: widget.schedule.remark);
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Container(
        padding: EdgeInsets.all(20.w),
        width: 350.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ref.tr('schedule_edit_title'),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3436),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildLabel(ref.tr('schedule_date')),
            _buildEditableField(
              DateFormat(
                'MMM d, yyyy',
                (ref.watch(languageProvider) == Language.en
                    ? 'en_US'
                    : 'zh_CN'),
              ).format(_selectedDate),
              Icons.calendar_month_outlined,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AppColors.primary,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            SizedBox(height: 16.h),
            _buildLabel(ref.tr('schedule_start_time')),
            _buildEditableField(
              _selectedStartTime,
              Icons.access_time,
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.parse(_selectedStartTime.split(':')[0]),
                    minute: int.parse(_selectedStartTime.split(':')[1]),
                  ),
                );
                if (time != null) {
                  setState(
                    () => _selectedStartTime =
                        "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}",
                  );
                }
              },
            ),
            SizedBox(height: 16.h),
            _buildLabel(ref.tr('schedule_end_time')),
            _buildEditableField(
              _selectedEndTime,
              Icons.access_time,
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.parse(_selectedEndTime.split(':')[0]),
                    minute: int.parse(_selectedEndTime.split(':')[1]),
                  ),
                );
                if (time != null) {
                  setState(
                    () => _selectedEndTime =
                        "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}",
                  );
                }
              },
            ),
            SizedBox(height: 16.h),
            _buildLabel(ref.tr('schedule_shift_types')),
            DropdownButtonFormField<String>(
              value: _selectedType,
              dropdownColor: Colors.white,
              decoration: _inputDecoration(),
              items:
                  [
                        'shift_type_service',
                        'shift_type_rest',
                        'shift_type_training',
                      ]
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(ref.tr(type)),
                        ),
                      )
                      .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            SizedBox(height: 16.h),
            _buildLabel(ref.tr('schedule_remark')),
            TextField(
              controller: _remarkController,
              decoration: _inputDecoration(
                hint: ref.tr('schedule_remark_hint'),
              ),
              maxLines: 2,
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F2F6),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    ref.tr('employee_btn_cancel'),
                    style: TextStyle(
                      color: const Color(0xFF636E72),
                      fontSize: 13.sp,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                ElevatedButton(
                  onPressed: () {
                    final updated = widget.schedule.copyWith(
                      date: _selectedDate,
                      startTime: _selectedStartTime,
                      endTime: _selectedEndTime,
                      typeKey: _selectedType,
                      remark: _remarkController.text,
                    );
                    ref
                        .read(employeeSchedulingProvider.notifier)
                        .updateSchedule(updated);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    ref.tr('schedule_save'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        label,
        style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildEditableField(
    String value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF2D3436)),
            ),
            Icon(icon, size: 16.sp, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13.sp),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
    );
  }
}
