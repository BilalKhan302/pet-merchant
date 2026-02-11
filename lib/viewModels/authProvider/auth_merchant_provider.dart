import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/authApis/merchant_auth_Apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';

// --- Enums ---
enum LoginMode { password, sms }

// --- Merged State Class ---
class MerchantLoginState {
  // API State
  final bool isLoading;
  final MerchantUser? user;
  final String? error;
  final String? successMsg;

  // UI State
  final LoginMode mode;
  final bool isObscured;
  final int countdown;
  final bool isTimerRunning;

  MerchantLoginState({
    // API Defaults
    this.isLoading = false,
    this.user,
    this.error,
    this.successMsg,
    // UI Defaults
    this.mode = LoginMode.password,
    this.isObscured = true,
    this.countdown = 0,
    this.isTimerRunning = false,
  });

  MerchantLoginState copyWith({
    bool? isLoading,
    MerchantUser? user,
    String? error,
    String? successMsg,
    LoginMode? mode,
    bool? isObscured,
    int? countdown,
    bool? isTimerRunning,
  }) {
    return MerchantLoginState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error:
          error, // Null will not clear it here unless handled, but we usually set it explicitly
      successMsg: successMsg,
      mode: mode ?? this.mode,
      isObscured: isObscured ?? this.isObscured,
      countdown: countdown ?? this.countdown,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
    );
  }
}

// --- Merged Notifier ---
class MerchantLoginNotifier extends Notifier<MerchantLoginState> {
  late final MerchantAuthRepository _repository;
  Timer? _timer;

  @override
  MerchantLoginState build() {
    _repository = getIt<MerchantAuthRepository>();
    // Clean up timer when provider is disposed
    ref.onDispose(() {
      _timer?.cancel();
    });
    return MerchantLoginState();
  }

  // ==============================
  // UI METHODS
  // ==============================

  void toggleMode() {
    state = state.copyWith(
      mode: state.mode == LoginMode.password
          ? LoginMode.sms
          : LoginMode.password,
      error: null, // Clear errors when switching
      successMsg: null, // Clear messages when switching
    );
  }

  void toggleObscure() {
    state = state.copyWith(isObscured: !state.isObscured);
  }

  // Internal helper to start timer
  void _startCountdown() {
    _timer?.cancel();
    state = state.copyWith(countdown: 59, isTimerRunning: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.countdown > 0) {
        state = state.copyWith(countdown: state.countdown - 1);
      } else {
        _timer?.cancel();
        state = state.copyWith(isTimerRunning: false, countdown: 0);
      }
    });
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }

  // ==============================
  // API METHODS
  // ==============================

  // 1.1 Login (Password)
  Future<void> login(String phone, String password) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.login(
        phone: phone,
        password: password,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          user: response.data!.userInfo,
          successMsg: "Login Successful",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // 1.2 Register
  Future<void> register(String phone, String password, String code) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.register(
        phone: phone,
        password: password,
        code: code,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Registration Successful",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // 1.3 Send Code (Triggers Timer on Success)
  Future<void> sendCode(String phone) async {
    // Check if timer already running
    if (state.isTimerRunning) return;

    // Do not block UI with full isLoading, just clear errors
    state = state.copyWith(error: null, successMsg: null);

    try {
      final response = await _repository.sendVerificationCode(phone: phone);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Verification code sent");
        // Automatically start timer on success
        _startCountdown();
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // 1.4 Login with Code
  Future<void> loginWithCode(String phone, String code) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.verifyCodeLogin(
        phone: phone,
        code: code,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          user: response.data!.userInfo,
          successMsg: "Login Successful",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // 1.5 Forgot Password
  Future<void> forgotPassword(
    String phone,
    String newPassword,
    String code,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.forgotPassword(
        phone: phone,
        newPassword: newPassword,
        code: code,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Password Reset Successful",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

// --- Provider ---
// --- Providers ---

final merchantLoginProvider =
    NotifierProvider<MerchantLoginNotifier, MerchantLoginState>(() {
      return MerchantLoginNotifier();
    });

final merchantRegisterProvider =
    NotifierProvider<MerchantLoginNotifier, MerchantLoginState>(() {
      return MerchantLoginNotifier();
    });

final merchantForgotProvider =
    NotifierProvider<MerchantLoginNotifier, MerchantLoginState>(() {
      return MerchantLoginNotifier();
    });
