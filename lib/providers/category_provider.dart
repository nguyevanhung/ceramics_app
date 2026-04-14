import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../utils/logger.dart';

/// Category Provider - State Management for Categories
class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  /// Get categories list
  List<Category> get categories => _categories;

  /// Get loading state
  bool get isLoading => _isLoading;

  /// Get error message
  String? get error => _error;

  /// Fetch categories from API
  Future<void> fetchCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _categoryService.getCategories(size: 100);

      if (response.isSuccess && response.data != null) {
        _categories = response.data!.items;
        AppLogger.success('✅ Fetched ${_categories.length} categories');
      } else {
        _error = response.message ?? 'Failed to fetch categories';
        AppLogger.error('❌ Failed to fetch categories: $_error');
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('❌ Exception: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new category
  Future<bool> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      AppLogger.info('Creating category: $name');

      final response = await _categoryService.createCategory(
        name: name,
        description: description,
      );

      if (response.isSuccess) {
        AppLogger.success('✅ Category created: $name');
        await fetchCategories();
        return true;
      } else {
        _error = response.message;
        AppLogger.error('❌ Failed to create category: ${response.message}');
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('❌ Exception: $e');
      return false;
    }
  }

  /// Delete category
  Future<bool> deleteCategory(String categoryId) async {
    try {
      AppLogger.info('Deleting category: $categoryId');

      final response = await _categoryService.deleteCategory(categoryId);

      if (response.isSuccess) {
        AppLogger.success('✅ Category deleted');
        await fetchCategories();
        return true;
      } else {
        _error = response.message;
        AppLogger.error('❌ Failed to delete category: ${response.message}');
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('❌ Exception: $e');
      return false;
    }
  }
}
