import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/authApis/merchant_profile_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/authModels/merchant_profile_models.dart';
import 'package:petmerchant/viewModels/mediaUploadProvider/oss_upload_provider.dart';

// 1. State Class
class MerchantProfileState {
  final bool isLoading;
  final MerchantProfile? profile;
  final String? error;
  final String? successMsg;

  MerchantProfileState({
    this.isLoading = false,
    this.profile,
    this.error,
    this.successMsg,
  });

  MerchantProfileState copyWith({
    bool? isLoading,
    MerchantProfile? profile,
    String? error,
    String? successMsg,
  }) {
    return MerchantProfileState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantProfileNotifier extends Notifier<MerchantProfileState> {
  late final MerchantProfileRepository _repository;

  @override
  MerchantProfileState build() {
    _repository = getIt<MerchantProfileRepository>();
    // Automatically load profile when provider is first watched
    Future.microtask(() => loadProfile());
    return MerchantProfileState(isLoading: true);
  }

  // --- 3.1 Get Profile ---
  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getProfile();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, profile: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 3.2 Update Profile (Nickname / Email) ---
  Future<void> updateProfile({String? nickname, String? email}) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateProfile(
        nickname: nickname,
        email: email,
      );

      if (response.success || response.code == 200) {
        // Optimistic Update: Update local state immediately
        final updatedProfile = state.profile?.copyWith(
          nickname: nickname,
          email: email,
        );

        state = state.copyWith(
          isLoading: false,
          profile: updatedProfile,
          successMsg: "Profile Updated Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 3.3 Update Avatar ---
  Future<void> updateAvatar(String avatarUrl) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateAvatar(avatarUrl);

      if (response.success || response.code == 200) {
        // Optimistic Update
        final updatedProfile = state.profile?.copyWith(avatar: avatarUrl);

        state = state.copyWith(
          isLoading: false,
          profile: updatedProfile,
          successMsg: "Avatar Updated Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 3.3.1 Upload and Update Avatar ---
  Future<void> uploadAndUpdateAvatar(File file) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final uploadNotifier = ref.read(ossUploadProvider.notifier);
      final url = await uploadNotifier.uploadFile(file, directory: "avatars");

      if (url != null) {
        await updateAvatar(url);
      } else {
        final uploadState = ref.read(ossUploadProvider);
        state = state.copyWith(isLoading: false, error: uploadState.error);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 3.4 Logout ---
  Future<void> logout() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.logout();
      if (response.success || response.code == 200) {
        // Reset state
        state = MerchantProfileState();
        // Note: You should navigate to Login Screen in UI listener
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

// 3. Provider
final merchantProfileProvider =
    NotifierProvider<MerchantProfileNotifier, MerchantProfileState>(() {
      return MerchantProfileNotifier();
    });
