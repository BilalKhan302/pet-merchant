import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/employeeAPis/merchant_employee_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/employeeModels/merchant_employee_models.dart';
import 'package:petmerchant/viewModels/mediaUploadProvider/oss_upload_provider.dart';

// 1. State Class
class MerchantStaffState {
  final bool isLoading;
  final List<MerchantStaffMember> staffList;
  final List<MerchantEmployeeType> staffTypeList;
  final MerchantStaffMember? selectedStaff; // For Detail View
  final String searchQuery;
  final String? filterRole;
  final int? filterStatus;
  final String? error;
  final String? successMsg;

  MerchantStaffState({
    this.isLoading = false,
    this.staffList = const [],
    this.staffTypeList = const [],
    this.selectedStaff,
    this.searchQuery = '',
    this.filterRole,
    this.filterStatus,
    this.error,
    this.successMsg,
  });

  MerchantStaffState copyWith({
    bool? isLoading,
    List<MerchantStaffMember>? staffList,
    List<MerchantEmployeeType>? staffTypeList,
    MerchantStaffMember? selectedStaff,
    String? searchQuery,
    Object? filterRole = sentinel,
    Object? filterStatus = sentinel,
    String? error,
    String? successMsg,
  }) {
    return MerchantStaffState(
      isLoading: isLoading ?? this.isLoading,
      staffList: staffList ?? this.staffList,
      staffTypeList: staffTypeList ?? this.staffTypeList,
      selectedStaff: selectedStaff ?? this.selectedStaff,
      searchQuery: searchQuery ?? this.searchQuery,
      filterRole: filterRole == sentinel
          ? this.filterRole
          : filterRole as String?,
      filterStatus: filterStatus == sentinel
          ? this.filterStatus
          : filterStatus as int?,
      error: error,
      successMsg: successMsg,
    );
  }
}

const sentinel = Object();

// 2. Notifier
class MerchantStaffNotifier extends Notifier<MerchantStaffState> {
  late final MerchantStaffRepository _repository;

  @override
  MerchantStaffState build() {
    _repository = getIt<MerchantStaffRepository>();
    Future.microtask(() {
      fetchStaffList();
      fetchStaffTypes();
    });
    return MerchantStaffState(isLoading: true);
  }

  // --- 7.1 Get List ---
  Future<void> fetchStaffList({String? category}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getStaffList(category: category);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          staffList: response.data ?? [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.7 Staff Type Management ---

  Future<void> fetchStaffTypes() async {
    try {
      final response = await _repository.getStaffTypes();
      if (response.success || response.code == 200) {
        state = state.copyWith(staffTypeList: response.data ?? []);
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createStaffType(MerchantEmployeeType type) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createStaffType(type);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          successMsg: "Employee Type Created Successfully",
        );
        await fetchStaffTypes();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateStaffType(int id, Map<String, dynamic> updates) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateStaffType(id, updates);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          successMsg: "Employee Type Updated Successfully",
        );
        await fetchStaffTypes();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteStaffType(int id) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.deleteStaffType(id);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          successMsg: "Employee Type Deleted Successfully",
          staffTypeList: state.staffTypeList.where((t) => t.id != id).toList(),
        );
        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.2 Create ---
  Future<void> createStaff(MerchantStaffMember staff) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createStaff(staff);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Employee Created Successfully");
        await fetchStaffList(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.2.1 Create Staff with File Certificate/Avatar ---
  Future<void> createStaffWithFile(
    MerchantStaffMember staff,
    File? imageFile,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      String imageUrl = staff.avatar;
      if (imageFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        final url = await uploadNotifier.uploadFile(
          imageFile,
          directory: "staff",
        );
        if (url != null) {
          imageUrl = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await createStaff(staff.copyWith(avatar: imageUrl));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.3 Update Info ---
  Future<void> updateStaff(int id, Map<String, dynamic> updates) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateStaff(id, updates);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Employee Updated Successfully");
        await fetchStaffList(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.3.1 Update Staff with File Certificate/Avatar ---
  Future<void> updateStaffWithFile(
    int id,
    Map<String, dynamic> updates,
    File? imageFile,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      if (imageFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        final url = await uploadNotifier.uploadFile(
          imageFile,
          directory: "staff",
        );
        if (url != null) {
          updates['avatar'] = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await updateStaff(id, updates);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.4 Delete ---
  Future<void> deleteStaff(int id) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.deleteStaff(id);
      if (response.success || response.code == 200) {
        // Optimistic Update
        final updatedList = state.staffList.where((s) => s.id != id).toList();
        state = state.copyWith(
          isLoading: false,
          staffList: updatedList,
          successMsg: "Employee Deleted Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 7.5 Update Status ---
  Future<void> updateStatus(int id, int status) async {
    try {
      final response = await _repository.updateStaffStatus(id, status);
      if (response.success || response.code == 200) {
        // Optimistic Update
        final updatedList = state.staffList.map((s) {
          return s.id == id ? s.copyWith(status: status) : s;
        }).toList();

        state = state.copyWith(
          staffList: updatedList,
          successMsg: "Status Updated",
        );
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // --- 7.6 Get Details ---
  Future<void> getStaffDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getStaffDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, selectedStaff: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterRole(String? role) {
    state = state.copyWith(filterRole: role);
  }

  void setFilterStatus(int? status) {
    state = state.copyWith(filterStatus: status);
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantStaffProvider =
    NotifierProvider<MerchantStaffNotifier, MerchantStaffState>(() {
      return MerchantStaffNotifier();
    });

final filteredMerchantStaffProvider = Provider<List<MerchantStaffMember>>((
  ref,
) {
  final state = ref.watch(merchantStaffProvider);
  return state.staffList.where((staff) {
    final matchesSearch =
        staff.name.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
        staff.phone.contains(state.searchQuery);
    final matchesRole =
        state.filterRole == null ||
        staff.position == state.filterRole; // Using position as role
    final matchesStatus =
        state.filterStatus == null || staff.status == state.filterStatus;
    return matchesSearch && matchesRole && matchesStatus;
  }).toList();
});

// --- Permissions ---

class PermissionCategory {
  final String titleKey;
  final List<String> permissions;
  PermissionCategory({required this.titleKey, required this.permissions});
}

final permissionCategories = [
  PermissionCategory(
    titleKey: 'perm_cat_service',
    permissions: [
      'perm_service_view',
      'perm_service_add',
      'perm_service_edit',
      'perm_service_delete',
    ],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_appointment',
    permissions: [
      'perm_appointment_view',
      'perm_appointment_add',
      'perm_appointment_edit',
      'perm_appointment_cancel',
    ],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_customer',
    permissions: [
      'perm_customer_view',
      'perm_customer_add',
      'perm_customer_edit',
      'perm_customer_delete',
    ],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_employee',
    permissions: [
      'perm_employee_view',
      'perm_employee_add',
      'perm_employee_edit',
      'perm_employee_delete',
      'perm_employee_scheduling',
      'perm_employee_access',
    ],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_inventory',
    permissions: [
      'perm_inventory_view',
      'perm_inventory_add',
      'perm_inventory_edit',
      'perm_inventory_delete',
    ],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_report',
    permissions: ['perm_report_view', 'perm_report_export'],
  ),
  PermissionCategory(
    titleKey: 'perm_cat_setup',
    permissions: [
      'perm_setup_merchant',
      'perm_setup_system',
      'perm_setup_payment',
    ],
  ),
];

class EmployeePermissionsState {
  final String? selectedEmployeeId;
  final Map<String, bool> permissions;
  final String? activePreset;

  EmployeePermissionsState({
    this.selectedEmployeeId,
    required this.permissions,
    this.activePreset,
  });

  EmployeePermissionsState copyWith({
    String? selectedEmployeeId,
    Map<String, bool>? permissions,
    Object? activePreset = sentinel,
  }) {
    return EmployeePermissionsState(
      selectedEmployeeId: selectedEmployeeId ?? this.selectedEmployeeId,
      permissions: permissions ?? this.permissions,
      activePreset: activePreset == sentinel
          ? this.activePreset
          : activePreset as String?,
    );
  }
}

class EmployeePermissionsNotifier extends Notifier<EmployeePermissionsState> {
  @override
  EmployeePermissionsState build() {
    final initialPermissions = <String, bool>{};
    for (var cat in permissionCategories) {
      for (var perm in cat.permissions) {
        initialPermissions[perm] = false;
      }
    }
    return EmployeePermissionsState(permissions: initialPermissions);
  }

  void setSelectedEmployee(String id, List<MerchantStaffMember> employees) {
    state = state.copyWith(selectedEmployeeId: id, activePreset: null);
    // Note: MerchantStaffMember doesn't have a direct permissions map yet.
    // Reset if no permissions saved
    final resetPermissions = Map<String, bool>.from(state.permissions);
    resetPermissions.updateAll((key, value) => false);
    state = state.copyWith(permissions: resetPermissions);
  }

  void togglePermission(String key, bool value) {
    final newPermissions = Map<String, bool>.from(state.permissions);
    newPermissions[key] = value;
    state = state.copyWith(permissions: newPermissions, activePreset: null);
  }

  void applyPreset(String presetKey) {
    final newPermissions = Map<String, bool>.from(state.permissions);
    newPermissions.updateAll((key, value) => false);

    switch (presetKey) {
      case 'preset_administrator':
        newPermissions.updateAll((key, value) => true);
        break;
      case 'preset_store_manager':
        newPermissions.updateAll((key, value) => true);
        newPermissions['perm_setup_system'] = false;
        break;
      case 'preset_ordinary_employee':
        newPermissions['perm_service_view'] = true;
        newPermissions['perm_appointment_view'] = true;
        newPermissions['perm_customer_view'] = true;
        newPermissions['perm_employee_view'] = true;
        break;
      case 'preset_front_desk':
        newPermissions['perm_service_view'] = true;
        newPermissions['perm_appointment_view'] = true;
        newPermissions['perm_appointment_add'] = true;
        newPermissions['perm_appointment_edit'] = true;
        newPermissions['perm_customer_view'] = true;
        newPermissions['perm_customer_add'] = true;
        break;
    }
    state = state.copyWith(
      permissions: newPermissions,
      activePreset: presetKey,
    );
  }

  void savePermissions(WidgetRef ref) {
    if (state.selectedEmployeeId != null) {
      final id = int.parse(state.selectedEmployeeId!);
      ref.read(merchantStaffProvider.notifier).updateStaff(id, {
        'permissions': state.permissions,
      });
    }
  }
}

final employeePermissionsProvider =
    NotifierProvider<EmployeePermissionsNotifier, EmployeePermissionsState>(() {
      return EmployeePermissionsNotifier();
    });

// --- Scheduling ---

class WorkSchedule {
  final String id;
  final String employeeId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String typeKey;
  final String? remark;

  WorkSchedule({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.typeKey,
    this.remark,
  });

  WorkSchedule copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? typeKey,
    String? remark,
  }) {
    return WorkSchedule(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      typeKey: typeKey ?? this.typeKey,
      remark: remark ?? this.remark,
    );
  }
}

class EmployeeSchedulingState {
  final DateTime selectedWeekStart;
  final String? selectedEmployeeId;
  final List<WorkSchedule> schedules;

  EmployeeSchedulingState({
    required this.selectedWeekStart,
    this.selectedEmployeeId,
    required this.schedules,
  });

  EmployeeSchedulingState copyWith({
    DateTime? selectedWeekStart,
    Object? selectedEmployeeId = sentinel,
    List<WorkSchedule>? schedules,
  }) {
    return EmployeeSchedulingState(
      selectedWeekStart: selectedWeekStart ?? this.selectedWeekStart,
      selectedEmployeeId: selectedEmployeeId == sentinel
          ? this.selectedEmployeeId
          : selectedEmployeeId as String?,
      schedules: schedules ?? this.schedules,
    );
  }
}

class EmployeeSchedulingNotifier extends Notifier<EmployeeSchedulingState> {
  @override
  EmployeeSchedulingState build() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    return EmployeeSchedulingState(
      selectedWeekStart: DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day,
      ),
      schedules: [],
    );
  }

  void nextWeek() {
    state = state.copyWith(
      selectedWeekStart: state.selectedWeekStart.add(const Duration(days: 7)),
    );
  }

  void previousWeek() {
    state = state.copyWith(
      selectedWeekStart: state.selectedWeekStart.subtract(
        const Duration(days: 7),
      ),
    );
  }

  void setEmployeeFilter(String? employeeId) {
    state = state.copyWith(selectedEmployeeId: employeeId);
  }

  void updateSchedule(WorkSchedule updated) {
    state = state.copyWith(
      schedules: [
        for (final s in state.schedules)
          if (s.id == updated.id) updated else s,
      ],
    );
  }

  void addSchedule(WorkSchedule newSchedule) {
    state = state.copyWith(schedules: [...state.schedules, newSchedule]);
  }
}

final employeeSchedulingProvider =
    NotifierProvider<EmployeeSchedulingNotifier, EmployeeSchedulingState>(() {
      return EmployeeSchedulingNotifier();
    });
