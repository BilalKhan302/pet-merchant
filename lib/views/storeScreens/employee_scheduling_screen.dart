import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/employeeProvider/merchant_employee_providers.dart';
import '../../models/employeeModels/merchant_employee_models.dart';

class EmployeeSchedulingScreen extends ConsumerWidget {
  final String? initialEmployeeId;

  const EmployeeSchedulingScreen({super.key, this.initialEmployeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffState = ref.watch(merchantStaffProvider);
    final schedState = ref.watch(employeeSchedulingProvider);
    final schedNotifier = ref.read(employeeSchedulingProvider.notifier);

    // Set initial employee filter if provided
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (initialEmployeeId != null && schedState.selectedEmployeeId == null) {
        schedNotifier.setEmployeeFilter(initialEmployeeId);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F6),
      appBar: AppBar(
        title: Text(
          ref.tr('employee_scheduling_title'),
          style: TextStyle(
            color: const Color(0xFF2D3436),
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildTopControls(ref, schedState, schedNotifier, staffState),
          _buildDayHeader(schedState.selectedWeekStart),
          Expanded(child: _buildScheduleGrid(ref, schedState, staffState)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showAddScheduleDialog(context, ref, schedNotifier, staffState),
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTopControls(
    WidgetRef ref,
    EmployeeSchedulingState state,
    EmployeeSchedulingNotifier notifier,
    MerchantStaffState staffState,
  ) {
    final weekEnd = state.selectedWeekStart.add(const Duration(days: 6));
    final dateRange =
        '${DateFormat('MM/dd').format(state.selectedWeekStart)} - ${DateFormat('MM/dd').format(weekEnd)}';

    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => notifier.previousWeek(),
              ),
              Text(
                dateRange,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3436),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => notifier.nextWeek(),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          DropdownButtonFormField<String>(
            value: state.selectedEmployeeId,
            decoration: InputDecoration(
              hintText: ref.tr('all_employees_filter'),
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            items: [
              DropdownMenuItem<String>(
                value: null,
                child: Text(ref.tr('all_employees_filter')),
              ),
              ...staffState.staffList.map((e) {
                return DropdownMenuItem(
                  value: e.id.toString(),
                  child: Text(e.name),
                );
              }),
            ],
            onChanged: (val) => notifier.setEmployeeFilter(val),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader(DateTime weekStart) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      color: Colors.white,
      child: Row(
        children: List.generate(7, (index) {
          final date = weekStart.add(Duration(days: index));
          final isToday = DateUtils.isSameDay(date, DateTime.now());
          return Expanded(
            child: Column(
              children: [
                Text(
                  days[index],
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
                SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: isToday
                      ? BoxDecoration(
                          color: const Color(0xFF6C5CE7),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: isToday ? Colors.white : const Color(0xFF2D3436),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleGrid(
    WidgetRef ref,
    EmployeeSchedulingState state,
    MerchantStaffState staffState,
  ) {
    final filteredSchedules = state.selectedEmployeeId == null
        ? state.schedules
        : state.schedules
              .where((s) => s.employeeId == state.selectedEmployeeId)
              .toList();

    if (filteredSchedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 48.sp, color: Colors.grey[300]),
            SizedBox(height: 16.h),
            Text(
              ref.tr('no_schedules_found'),
              style: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: filteredSchedules.length,
      itemBuilder: (context, index) {
        final schedule = filteredSchedules[index];
        final employee = staffState.staffList.firstWhere(
          (e) => e.id.toString() == schedule.employeeId,
          orElse: () => MerchantStaffMember(
            id: 0,
            name: 'Unknown',
            phone: '',
            position: '',
            avatar: '',
            skills: '',
            certificates: '',
            workSchedule: '',
            status: 1,
          ),
        );

        return _buildScheduleCard(ref, schedule, employee);
      },
    );
  }

  Widget _buildScheduleCard(
    WidgetRef ref,
    WorkSchedule schedule,
    MerchantStaffMember employee,
  ) {
    Color typeColor;
    switch (schedule.typeKey) {
      case 'shift_type_service':
        typeColor = const Color(0xFF6C5CE7);
        break;
      case 'shift_type_rest':
        typeColor = const Color(0xFF2ECC71);
        break;
      case 'shift_type_training':
        typeColor = const Color(0xFFE67E22);
        break;
      default:
        typeColor = Colors.grey;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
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
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: typeColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      employee.name,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3436),
                      ),
                    ),
                    Text(
                      DateFormat('MM/dd').format(schedule.date),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14.sp,
                      color: Colors.grey[400],
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${schedule.startTime} - ${schedule.endTime}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        ref.tr(schedule.typeKey),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: typeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddScheduleDialog(
    BuildContext context,
    WidgetRef ref,
    EmployeeSchedulingNotifier notifier,
    MerchantStaffState staffState,
  ) {
    // Basic implementation for now as requested
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ref.tr('add_schedule_title')),
        content: const Text('Add schedule functionality would open here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ref.tr('btn_close')),
          ),
        ],
      ),
    );
  }
}
