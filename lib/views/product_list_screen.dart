import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/index.dart';
import '../providers/product_provider.dart';
import '../widgets/product_form_dialog.dart';

/// Product List Screen
class ProductListScreen extends StatefulWidget {
  final List<Category> categories;

  const ProductListScreen({
    super.key,
    this.categories = const [],
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    // Load products when screen opens
    Future.microtask(() {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Management'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<ProductProvider>().fetchProducts(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          final state = productProvider.state;

          // Show loading state
          if (state.isLoading && state.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppDimensions.paddingMedium),
                  Text(
                    'Loading products...',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            );
          }

          // Show error state
          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: AppDimensions.iconXLarge,
                    color: Colors.red,
                  ),
                  const SizedBox(height: AppDimensions.paddingMedium),
                  Text(
                    state.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppDimensions.paddingLarge),
                  ElevatedButton.icon(
                    onPressed: () =>
                        productProvider.fetchProducts(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state
          if (state.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: AppDimensions.iconXLarge,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: AppDimensions.paddingMedium),
                  Text(
                    'No products found',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppDimensions.paddingLarge),
                  ElevatedButton.icon(
                    onPressed: () => _showAddProductDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Product'),
                  ),
                ],
              ),
            );
          }

          // Show product list
          return Column(
            children: [
              // Product count and info
              Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total: ${state.products.length} products',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (state.totalPages > 1)
                      Text(
                        'Page ${state.currentPage}/${state.totalPages}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),

              // Product List View
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingMedium),
                  itemCount: state.products.length,
                  itemBuilder: (context, index) {
                    final product = state.products[index];
                    return _ProductCard(
                      product: product,
                      categories: widget.categories,
                      onEdit: () => _showEditProductDialog(
                        context,
                        product,
                      ),
                      onDelete: () => _showDeleteConfirmDialog(
                        context,
                        product,
                      ),
                    );
                  },
                ),
              ),

              // Pagination controls
              if (state.totalPages > 1) _buildPaginationBar(context, state),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        tooltip: 'Add Product',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Show add product dialog
  void _showAddProductDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(
        categories: widget.categories,
        onSubmit: (name, categoryId, price, stock) async {
          await context.read<ProductProvider>().createProduct(
            name: name,
            categoryId: categoryId,
            currentPrice: price,
            stockQuantity: stock,
          );
        },
      ),
    );
  }

  /// Show edit product dialog
  void _showEditProductDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(
        product: product,
        categories: widget.categories,
        onSubmit: (name, categoryId, price, stock) async {
          await context.read<ProductProvider>().updateProduct(
            productId: product.id,
            name: name,
            categoryId: categoryId,
            currentPrice: price,
            stockQuantity: stock,
          );
        },
      ),
    );
  }

  /// Show delete confirmation dialog
  void _showDeleteConfirmDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await context
                  .read<ProductProvider>()
                  .deleteProduct(product.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Build pagination bar
  Widget _buildPaginationBar(BuildContext context, ProductListState state) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: state.currentPage > 1
                ? () => context.read<ProductProvider>().previousPage()
                : null,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Previous'),
          ),
          const SizedBox(width: AppDimensions.paddingMedium),
          Text('${state.currentPage}/${state.totalPages}'),
          const SizedBox(width: AppDimensions.paddingMedium),
          ElevatedButton.icon(
            onPressed: state.currentPage < state.totalPages
                ? () => context.read<ProductProvider>().nextPage()
                : null,
            icon: const Icon(Icons.chevron_right),
            label: const Text('Next'),
          ),
        ],
      ),
    );
  }
}

/// Product Card Widget
class _ProductCard extends StatelessWidget {
  final Product product;
  final List<Category> categories;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final categoryName = categories
        .firstWhere(
          (cat) => cat.id == product.categoryId,
          orElse: () => Category(id: '', name: 'Unknown'),
        )
        .name;

    return Card(
      margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product name and category
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppDimensions.paddingSmall),
                      Chip(
                        label: Text(categoryName),
                        avatar: const Icon(Icons.category),
                      ),
                    ],
                  ),
                ),
                // Stock indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMedium,
                    vertical: AppDimensions.paddingSmall,
                  ),
                  decoration: BoxDecoration(
                    color: product.isInStock ? Colors.green : Colors.red,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMedium),
                  ),
                  child: Text(
                    '${product.stockQuantity}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),

            // Price and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${product.currentPrice.toStringAsFixed(0)}đ',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: onEdit,
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: onDelete,
                      color: Colors.red,
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
