import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/productApis/merchant_product_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/productModels/merchant_product_models.dart';
import 'package:petmerchant/viewModels/mediaUploadProvider/oss_upload_provider.dart';

// 1. State Class
class MerchantProductState {
  final bool isLoading;
  final List<MerchantProduct> products;
  final MerchantProduct? selectedProduct;
  final String? error;
  final String? successMsg;
  final String searchQuery;
  final String? selectedCategory;
  final int currentPage;
  final int pageSize;

  MerchantProductState({
    this.isLoading = false,
    this.products = const [],
    this.selectedProduct,
    this.error,
    this.successMsg,
    this.searchQuery = '',
    this.selectedCategory,
    this.currentPage = 1,
    this.pageSize = 10,
  });

  // Get filtered products
  List<MerchantProduct> get filteredProducts {
    return products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
      final matchesCategory =
          selectedCategory == null || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Get paginated products from filtered list
  List<MerchantProduct> get paginatedProducts {
    final filtered = filteredProducts;
    final start = (currentPage - 1) * pageSize;
    if (start >= filtered.length) return [];
    final end = (start + pageSize) > filtered.length
        ? filtered.length
        : (start + pageSize);
    return filtered.sublist(start, end);
  }

  int get totalPages {
    final filtered = filteredProducts;
    if (filtered.isEmpty) return 1;
    return (filtered.length / pageSize).ceil();
  }

  MerchantProductState copyWith({
    bool? isLoading,
    List<MerchantProduct>? products,
    MerchantProduct? selectedProduct,
    String? error,
    String? successMsg,
    String? searchQuery,
    String? selectedCategory,
    int? currentPage,
    int? pageSize,
  }) {
    return MerchantProductState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      selectedProduct: selectedProduct ?? this.selectedProduct,
      error: error,
      successMsg: successMsg,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

// 2. Notifier
class MerchantProductNotifier extends Notifier<MerchantProductState> {
  late final MerchantProductRepository _repository;

  @override
  MerchantProductState build() {
    _repository = getIt<MerchantProductRepository>();
    Future.microtask(() => fetchProducts());
    return MerchantProductState(isLoading: true);
  }

  // --- 8.1 Get Product List ---
  Future<void> fetchProducts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getProducts();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, products: response.data!);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.2 Get Product Details ---
  Future<void> getProductDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getProductDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedProduct: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.3 Create Product ---
  Future<void> createProduct(MerchantProduct product) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createProduct(product);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Product Created Successfully");
        await fetchProducts(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.3.1 Create Product with File Image ---
  Future<void> createProductWithFile(
    MerchantProduct product,
    File? imageFile,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      String imageUrl = product.imageUrl;
      if (imageFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        final url = await uploadNotifier.uploadFile(
          imageFile,
          directory: "products",
        );
        if (url != null) {
          imageUrl = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await createProduct(product.copyWith(imageUrl: imageUrl));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.4 Update Product ---
  Future<void> updateProduct(int id, Map<String, dynamic> updates) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateProduct(id, updates);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Product Updated Successfully");
        await fetchProducts(); // Refresh list to ensure data integrity
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.4.1 Update Product with File Image ---
  Future<void> updateProductWithFile(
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
          directory: "products",
        );
        if (url != null) {
          updates['image_url'] = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await updateProduct(id, updates);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.5 Delete Product ---
  Future<void> deleteProduct(int id) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.deleteProduct(id);
      if (response.success || response.code == 200) {
        // Optimistic Update: Remove from local list
        final updatedList = state.products.where((p) => p.id != id).toList();
        state = state.copyWith(
          isLoading: false,
          products: updatedList,
          successMsg: "Product Deleted Successfully",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 8.6 Update Product Status ---
  Future<void> updateStatus(int id, int status) async {
    // Optimistic Update (don't set global loading)
    try {
      final response = await _repository.updateProductStatus(id, status);
      if (response.success || response.code == 200) {
        // Update local state
        final updatedList = state.products.map((p) {
          return p.id == id ? p.copyWith(status: status) : p;
        }).toList();

        state = state.copyWith(
          products: updatedList,
          successMsg: "Product Status Updated",
        );
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // --- UI State Management ---
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, currentPage: 1);
  }

  void setCategory(String? category) {
    state = state.copyWith(selectedCategory: category, currentPage: 1);
  }

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void prevPage() {
    if (state.currentPage > 1) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantProductProvider =
    NotifierProvider<MerchantProductNotifier, MerchantProductState>(() {
      return MerchantProductNotifier();
    });
