import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/boardingRecordApis/boarding_record_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/boardingRecordModels/boarding_record_models.dart';

// 1. State Class
class MerchantBoardingState {
  final bool isLoading;
  final String? error;
  final String? successMsg;

  MerchantBoardingState({this.isLoading = false, this.error, this.successMsg});

  MerchantBoardingState copyWith({
    bool? isLoading,
    String? error,
    String? successMsg,
  }) {
    return MerchantBoardingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantBoardingNotifier extends Notifier<MerchantBoardingState> {
  late final MerchantBoardingRepository _repository;

  @override
  MerchantBoardingState build() {
    _repository = getIt<MerchantBoardingRepository>();
    return MerchantBoardingState();
  }

  // --- 10.1 Pet Check-in ---
  Future<void> checkInPet({
    required int orderId,
    required double weight,
    required String health,
    required String photoUrl,
    required String dietaryPrefs,
    required String specialReqs,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);

    final request = BoardingCheckInRequest(
      checkInWeight: weight,
      checkInHealth: health,
      checkInPhoto: photoUrl,
      dietaryPreferences: dietaryPrefs,
      specialRequirements: specialReqs,
    );

    try {
      final response = await _repository.checkInPet(orderId, request);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Pet Checked In Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 10.2 Pet Check-out ---
  Future<void> checkOutPet({
    required int orderId,
    required double additionalCost,
    required double finalAmount,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);

    final request = BoardingCheckOutRequest(
      additionalCost: additionalCost,
      finalAmount: finalAmount,
      notes: notes,
    );

    try {
      final response = await _repository.checkOutPet(orderId, request);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Pet Checked Out Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 10.3 Add Daily Record ---
  Future<void> addDailyRecord({
    required int orderId,
    required String date,
    required double weight,
    required String mealTime,
    required int walkDuration,
    required String cleaningInfo,
    required String behaviorNotes,
    required String photoUrl,
    required String videoUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);

    final request = BoardingDailyRecordRequest(
      date: date,
      weight: weight,
      mealTime: mealTime,
      walkDuration: walkDuration,
      cleaningInfo: cleaningInfo,
      behaviorNotes: behaviorNotes,
      photo: photoUrl,
      video: videoUrl,
    );

    try {
      final response = await _repository.addDailyRecord(orderId, request);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Daily Record Added",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 10.4 Report Exception ---
  Future<void> reportException({
    required int orderId,
    required String type, // sick, picky, mood
    required String details,
    required String action,
    required String photoUrl,
    required bool urgent,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);

    final request = BoardingExceptionReportRequest(
      type: type,
      details: details,
      action: action,
      photo: photoUrl,
      urgent: urgent,
    );

    try {
      final response = await _repository.reportException(orderId, request);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Exception Reported",
        );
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
final merchantBoardingProvider =
    NotifierProvider<MerchantBoardingNotifier, MerchantBoardingState>(() {
      return MerchantBoardingNotifier();
    });
