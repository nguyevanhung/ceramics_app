import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../utils/logger.dart';

/// Product List State Model
class ProductListState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final int totalPages;
  final String? selectedCategoryId;

  ProductListState({
    this.products = const [],
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 0,
    this.selectedCategoryId,
  });

  ProductListState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    int? currentPage,
    int? totalPages,
    String? selectedCategoryId,
  }) {
    return ProductListState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    );
  }
}

/// Product Provider - State Management for Products
class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  
  ProductListState _state = ProductListState();

  /// Get current state
  ProductListState get state => _state;

  /// Get product list
  List<Product> get products => _state.products;

  /// Get loading state
  bool get isLoading => _state.isLoading;

  /// Get error message
  String? get error => _state.error;

  /// Get current page
  int get currentPage => _state.currentPage;

  /// Get total pages
  int get totalPages => _state.totalPages;

  /// Fetch products from API
  Future<void> fetchProducts({
    int page = 1,
    String? categoryId,
  }) async {
    _updateState(_state.copyWith(
      isLoading: true,
      error: null,
      currentPage: page,
      selectedCategoryId: categoryId,
    ));

    try {
      final response = await _productService.getProducts(
        page: page,
        categoryId: categoryId,
      );

      if (response.isSuccess && response.data != null) {
        final paginatedData = response.data!;
        _updateState(_state.copyWith(
          products: paginatedData.items,
          isLoading: false,
          error: null,
          currentPage: paginatedData.page,
          totalPages: paginatedData.totalPages,
        ));
        AppLogger.success('✅ Fetched ${paginatedData.items.length} products');
      } else {
        _updateState(_state.copyWith(
          isLoading: false,
          error: response.message ?? 'Failed to fetch products',
        ));
        AppLogger.error(
            '❌ Failed to fetch products: ${response.message}');
      }
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        error: 'Error: $e',
      ));
      AppLogger.error('❌ Exception: $e');
    }
  }

  /// Create new product
  Future<bool> createProduct({
    required String name,
    required String categoryId,
    required double currentPrice,
    required int stockQuantity,
  }) async {
    try {
      AppLogger.info('Creating product: $name');
      
      final response = await _productService.createProduct(
        name: name,
        categoryId: categoryId,
        currentPrice: currentPrice,
        stockQuantity: stockQuantity,
      );

      if (response.isSuccess) {
        AppLogger.success('✅ Product created: $name');
        // Refresh product list
        await fetchProducts();
        return true;
      } else {
        _updateState(_state.copyWith(error: response.message));
        AppLogger.error('❌ Failed to create product: ${response.message}');
        return false;
      }
    } catch (e) {
      _updateState(_state.copyWith(error: 'Error: $e'));
      AppLogger.error('❌ Exception: $e');
      return false;
    }
  }

  /// Update existing product
  Future<bool> updateProduct({
    required String productId,
    required String name,
    required String categoryId,
    required double currentPrice,
    required int stockQuantity,
  }) async {
    try {
      AppLogger.info('Updating product: $productId');
      
      final response = await _productService.updateProduct(
        productId: productId,
        name: name,
        categoryId: categoryId,
        currentPrice: currentPrice,
        stockQuantity: stockQuantity,
      );

      if (response.isSuccess) {
        AppLogger.success('✅ Product updated: $name');
        // Refresh product list
        await fetchProducts();
        return true;
      } else {
        _updateState(_state.copyWith(error: response.message));
        AppLogger.error('❌ Failed to update product: ${response.message}');
        return false;
      }
    } catch (e) {
      _updateState(_state.copyWith(error: 'Error: $e'));
      AppLogger.error('❌ Exception: $e');
      return false;
    }
  }

  /// Delete product
  Future<bool> deleteProduct(String productId) async {
    try {
      AppLogger.info('Deleting product: $productId');
      
      final response = await _productService.deleteProduct(productId);

      if (response.isSuccess) {
        AppLogger.success('✅ Product deleted');
        // Refresh product list
        await fetchProducts();
        return true;
      } else {
        _updateState(_state.copyWith(error: response.message));
        AppLogger.error('❌ Failed to delete product: ${response.message}');
        return false;
      }
    } catch (e) {
      _updateState(_state.copyWith(error: 'Error: $e'));
      AppLogger.error('❌ Exception: $e');
      return false;
    }
  }

  /// Load next page
  Future<void> nextPage() async {
    if (currentPage < totalPages) {
      await fetchProducts(page: currentPage + 1);
    }
  }

  /// Load previous page
  Future<void> previousPage() async {
    if (currentPage > 1) {
      await fetchProducts(page: currentPage - 1);
    }
  }

  /// Clear error message
  void clearError() {
    _updateState(_state.copyWith(error: null));
  }

  /// Update state and notify listeners
  void _updateState(ProductListState newState) {
    _state = newState;
    notifyListeners();
  }
}
