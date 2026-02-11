import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/apis/shopApis/merchant_shop_apis.dart';
import 'package:petmerchant/models/shopModels/merchant_shop_models.dart';
import 'package:petmerchant/viewModels/mediaUploadProvider/oss_upload_provider.dart';

// 1. State Class
class ShopState {
  final bool isLoading;
  final ShopInfo? shopInfo;
  final List<ShopPhoto> photos;
  final String? error;
  final String? successMsg;

  ShopState({
    this.isLoading = false,
    this.shopInfo,
    this.photos = const [],
    this.error,
    this.successMsg,
  });

  ShopState copyWith({
    bool? isLoading,
    ShopInfo? shopInfo,
    List<ShopPhoto>? photos,
    String? error,
    String? successMsg,
  }) {
    return ShopState(
      isLoading: isLoading ?? this.isLoading,
      shopInfo: shopInfo ?? this.shopInfo,
      photos: photos ?? this.photos,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantShopNotifier extends Notifier<ShopState> {
  late final MerchantShopRepository _repository;

  @override
  ShopState build() {
    _repository = getIt<MerchantShopRepository>();
    // Load data immediately when watching
    Future.microtask(() => loadShopData());
    return ShopState(isLoading: true);
  }

  // --- 4.1 & 4.4 Load Store Info & Photos ---
  Future<void> loadShopData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Fetch both in parallel for efficiency
      final results = await Future.wait([
        _repository.getShopInfo(),
        _repository.getShopPhotos(),
      ]);

      final infoResponse = results[0] as dynamic; // ApiResponse<ShopInfo>
      final photoResponse =
          results[1] as dynamic; // ApiResponse<List<ShopPhoto>>

      if (infoResponse.success || infoResponse.code == 200) {
        state = state.copyWith(
          isLoading: false,
          shopInfo: infoResponse.data,
          photos: photoResponse.data ?? [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: infoResponse.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.1 Create Store Information ---
  Future<void> createShopInfo({
    required String name,
    required String phone,
    required String address,
    required String latitude,
    required String longitude,
    required String businessHours,
    required String description,
    required String serviceTypes,
    String? avatar,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createShopInfo(
        name: name,
        phone: phone,
        address: address,
        latitude: latitude,
        longitude: longitude,
        businessHours: businessHours,
        description: description,
        serviceTypes: serviceTypes,
        avatar: avatar,
      );

      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          shopInfo: response.data,
          successMsg: "Store Created Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.1.1 Create Store with File Avatar ---
  Future<void> createShopWithFile({
    required String name,
    required String phone,
    required String address,
    required String latitude,
    required String longitude,
    required String businessHours,
    required String description,
    required String serviceTypes,
    File? avatarFile,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      String? avatarUrl;
      if (avatarFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        avatarUrl = await uploadNotifier.uploadFile(
          avatarFile,
          directory: "shops",
        );
        if (avatarUrl == null) {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await createShopInfo(
        name: name,
        phone: phone,
        address: address,
        latitude: latitude,
        longitude: longitude,
        businessHours: businessHours,
        description: description,
        serviceTypes: serviceTypes,
        avatar: avatarUrl,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.2 Update Store Information ---
  Future<void> updateShopInfo({
    String? name,
    String? phone,
    String? address,
    String? latitude,
    String? longitude,
    String? businessHours,
    String? description,
    String? serviceTypes,
    String? avatar,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateShopInfo(
        name: name,
        phone: phone,
        address: address,
        latitude: latitude,
        longitude: longitude,
        businessHours: businessHours,
        description: description,
        serviceTypes: serviceTypes,
        avatar: avatar,
      );

      if (response.success || response.code == 200) {
        // Optimistic Update: Update local state immediately
        final updatedInfo = state.shopInfo?.copyWith(
          name: name,
          phone: phone,
          address: address,
          latitude: latitude,
          longitude: longitude,
          businessHours: businessHours,
          description: description,
          serviceTypes: serviceTypes,
          avatar: avatar,
        );

        state = state.copyWith(
          isLoading: false,
          shopInfo: updatedInfo,
          successMsg: "Store Information Updated",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.3 Update Business Status ---
  Future<void> updateStatus(int status, {String? resumeTime}) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateShopStatus(
        status: status,
        resumeTime: resumeTime,
      );

      if (response.success || response.code == 200) {
        // Update local state
        final updatedInfo = state.shopInfo?.copyWith(status: status);
        state = state.copyWith(
          isLoading: false,
          shopInfo: updatedInfo,
          successMsg: "Status Updated",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.5 Add Store Photo ---
  Future<void> addPhoto(String imageUrl, String type) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.addShopPhoto(
        imageUrl: imageUrl,
        imageType: type,
      );

      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Photo Added");
        // Reload photos from server to get the new ID and correct order
        _reloadPhotos();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.5.1 Add Store Photo with File ---
  Future<void> addPhotoWithFile(File file, String type) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final uploadNotifier = ref.read(ossUploadProvider.notifier);
      final imageUrl = await uploadNotifier.uploadFile(
        file,
        directory: "shops/photos",
      );

      if (imageUrl != null) {
        await addPhoto(imageUrl, type);
      } else {
        final uploadState = ref.read(ossUploadProvider);
        state = state.copyWith(isLoading: false, error: uploadState.error);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 4.6 Delete Store Photo ---
  Future<void> deletePhoto(int photoId) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.deleteShopPhoto(photoId);

      if (response.success || response.code == 200) {
        // Optimistic Update: Remove from local list immediately
        final updatedList = state.photos.where((p) => p.id != photoId).toList();

        state = state.copyWith(
          isLoading: false,
          photos: updatedList,
          successMsg: "Photo Deleted",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Helper to just reload photos
  Future<void> _reloadPhotos() async {
    try {
      final response = await _repository.getShopPhotos();
      if (response.success || response.code == 200) {
        state = state.copyWith(isLoading: false, photos: response.data ?? []);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false); // Fail silently or show error
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantShopProvider = NotifierProvider<MerchantShopNotifier, ShopState>(
  () {
    return MerchantShopNotifier();
  },
);
