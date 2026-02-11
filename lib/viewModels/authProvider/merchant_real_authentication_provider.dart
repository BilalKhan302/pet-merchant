import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/authApis/merchant_real_authentication_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/authModels/merchant_real_authentication_models.dart';

// 1. State Class
class VerificationState {
  final bool isLoading;
  final VerificationStatus? status; // Stores status (e.g. 2 for pending)
  final VerificationInfo? info; // Stores image URLs if already submitted
  final String? error;
  final String? successMsg;

  VerificationState({
    this.isLoading = false,
    this.status,
    this.info,
    this.error,
    this.successMsg,
  });

  VerificationState copyWith({
    bool? isLoading,
    VerificationStatus? status,
    VerificationInfo? info,
    String? error,
    String? successMsg,
  }) {
    return VerificationState(
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
      info: info ?? this.info,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantVerificationNotifier extends Notifier<VerificationState> {
  late final MerchantVerificationRepository _repository;

  @override
  VerificationState build() {
    _repository = getIt<MerchantVerificationRepository>();
    // Auto-fetch status on initialization
    Future.microtask(() => checkStatus());
    return VerificationState(isLoading: true);
  }

  // --- 5.1 Check Status ---
  Future<void> checkStatus() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getVerificationStatus();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, status: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 5.2 Submit Verification ---
  Future<void> submitVerification({
    required String licenseUrl,
    required String idFrontUrl,
    required String idBackUrl,
    required String entranceUrl,
    required String interiorUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);

    final info = VerificationInfo(
      businessLicense: licenseUrl,
      idCardFront: idFrontUrl,
      idCardBack: idBackUrl,
      shopEntrance: entranceUrl,
      shopInterior: interiorUrl,
    );

    try {
      final response = await _repository.submitVerification(info);
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Verification Submitted Successfully",
        );
        // Refresh status to confirm "Pending" state
        await checkStatus();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 5.3 Get Verification Details ---
  Future<void> getVerificationDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getVerificationInfo();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, info: response.data);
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
final merchantVerificationProvider =
    NotifierProvider<MerchantVerificationNotifier, VerificationState>(() {
      return MerchantVerificationNotifier();
    });
