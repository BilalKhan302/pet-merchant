import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/appointmentApis/merchant_appointment_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/appointmentModels/merchant_appointments_models.dart';

// 1. State Class
class MerchantAppointmentState {
  final bool isLoading;
  final List<MerchantAppointment> appointments;
  final MerchantAppointment? selectedAppointment; // For Detail View
  final int total;
  final int currentPage;
  final String? error;
  final String? successMsg;

  MerchantAppointmentState({
    this.isLoading = false,
    this.appointments = const [],
    this.selectedAppointment,
    this.total = 0,
    this.currentPage = 1,
    this.error,
    this.successMsg,
  });

  MerchantAppointmentState copyWith({
    bool? isLoading,
    List<MerchantAppointment>? appointments,
    MerchantAppointment? selectedAppointment,
    int? total,
    int? currentPage,
    String? error,
    String? successMsg,
  }) {
    return MerchantAppointmentState(
      isLoading: isLoading ?? this.isLoading,
      appointments: appointments ?? this.appointments,
      selectedAppointment: selectedAppointment ?? this.selectedAppointment,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantAppointmentNotifier extends Notifier<MerchantAppointmentState> {
  late final MerchantAppointmentRepository _repository;

  @override
  MerchantAppointmentState build() {
    _repository = getIt<MerchantAppointmentRepository>();
    Future.microtask(() => fetchAppointments());
    return MerchantAppointmentState(isLoading: true);
  }

  // --- 8.1 Get Appointment List ---
  Future<void> fetchAppointments({
    int? status,
    String? dateRange,
    int page = 1,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getAppointments(
        status: status,
        dateRange: dateRange,
        page: page,
      );

      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          appointments: response.data!.list,
          total: response.data!.total,
          currentPage: response.data!.page,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.2 Get Appointment Details ---
  Future<void> getAppointmentDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getAppointmentDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedAppointment: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.3 Update Appointment Status ---
  Future<void> updateStatus(int id, int status, String remark) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateStatus(id, status, remark);
      if (response.success || response.code == 200) {
        // Optimistic Update
        final updatedList = state.appointments.map((a) {
          return a.id == id ? a.copyWith(status: status, remark: remark) : a;
        }).toList();

        // Also update selected if applicable
        MerchantAppointment? updatedSelected = state.selectedAppointment;
        if (updatedSelected?.id == id) {
          updatedSelected = updatedSelected!.copyWith(
            status: status,
            remark: remark,
          );
        }

        state = state.copyWith(
          isLoading: false,
          appointments: updatedList,
          selectedAppointment: updatedSelected,
          successMsg: "Status Updated Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.4 Confirm Appointment ---
  Future<void> confirmAppointment(int id, int staffId, String remark) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.confirmAppointment(
        id,
        staffId,
        remark,
      );
      if (response.success || response.code == 200) {
        // Optimistic Update (Assuming Status 2 = Confirmed)
        final updatedList = state.appointments.map((a) {
          return a.id == id
              ? a.copyWith(status: 2, staffId: staffId, remark: remark)
              : a;
        }).toList();

        state = state.copyWith(
          isLoading: false,
          appointments: updatedList,
          successMsg: "Appointment Confirmed",
        );

        // Optionally fetch fresh data to get updated staff details if needed
        // await fetchAppointments();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantAppointmentProvider =
    NotifierProvider<MerchantAppointmentNotifier, MerchantAppointmentState>(() {
      return MerchantAppointmentNotifier();
    });
