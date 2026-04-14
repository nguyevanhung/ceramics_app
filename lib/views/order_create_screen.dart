import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';
import '../config/constants.dart';

class OrderCreateScreen extends StatefulWidget {
  final List<Product> allProducts;
  final List<Category> categories;

  const OrderCreateScreen({
    super.key,
    required this.allProducts,
    required this.categories,
  });

  @override
  State<OrderCreateScreen> createState() => _OrderCreateScreenState();
}

class _OrderCreateScreenState extends State<OrderCreateScreen> {
  String _selectedCategoryId = '-1';

  late List<Product> _filteredProducts;

  @override
  void initState() {
    super.initState();
    _filteredProducts = widget.allProducts;
  }

  void _filterProducts(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      if (categoryId == '-1') {
        _filteredProducts = widget.allProducts;
      } else {
        _filteredProducts = widget.allProducts
            .where((p) => p.categoryId == categoryId)
            .toList();
      }
    });
  }

  void _addProductToCart(Product product) {
    final orderProvider = context.read<OrderProvider>();
    
    // Add product with quantity 1
    orderProvider.addOrUpdateItem(product, 1);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showCartBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    // Cart header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cart (${orderProvider.cartItemCount})',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (orderProvider.cartItems.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Clear Cart?'),
                                    content: const Text(
                                        'Are you sure you want to clear the cart?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          orderProvider.clearCart();
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Clear'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Clear'),
                            ),
                        ],
                      ),
                    ),
                    // Error message
                    if (orderProvider.error != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        color: Colors.red.shade50,
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                orderProvider.error!,
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Cart items list
                    Expanded(
                      child: orderProvider.cartItems.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'Cart is empty. Add products from the list.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: orderProvider.cartItems.length,
                              itemBuilder: (context, index) {
                                final item = orderProvider.cartItems[index];
                                return _CartItemCard(
                                  item: item,
                                  orderProvider: orderProvider,
                                );
                              },
                            ),
                    ),
                    // Total and submit button
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total:'),
                              Text(
                                '${AppConstants.currencySymbol}${orderProvider.cartTotal.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(color: Colors.green.shade700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: orderProvider.cartItems.isEmpty ||
                                    orderProvider.isLoading
                                ? null
                                : () {
                                  Navigator.pop(context);
                                  _submitOrder(orderProvider);
                                },
                            icon: orderProvider.isLoading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  )
                                : const Icon(Icons.check_circle),
                            label: Text(orderProvider.isLoading
                                ? 'Creating...'
                                : 'Create Order'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Order'),
        elevation: 1,
        actions: [
          Consumer<OrderProvider>(
            builder: (context, orderProvider, _) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () => _showCartBottomSheet(context),
                      tooltip: 'View Cart',
                    ),
                    if (orderProvider.cartItemCount > 0)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 20,
                            minHeight: 20,
                          ),
                          child: Text(
                            orderProvider.cartItemCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                // All Products
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategoryId == '-1',
                    onSelected: (_) => _filterProducts('-1'),
                  ),
                ),
                // Categories
                ...widget.categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(category.name),
                      selected: _selectedCategoryId == category.id,
                      onSelected: (_) => _filterProducts(category.id.toString()),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          // Product list
          Expanded(
            child: _filteredProducts.isEmpty
                ? const Center(child: Text('No products found'))
                : ListView.builder(
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return _ProductCard(
                        product: product,
                        onAdd: () => _addProductToCart(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _submitOrder(OrderProvider orderProvider) {
    // Show dialog to get customer info
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CustomerInfoDialog(
        onSubmit: (customerName, phoneNumber) {
          _createOrderWithCustomer(
            orderProvider,
            customerName,
            phoneNumber,
          );
        },
      ),
    );
  }

  void _createOrderWithCustomer(
    OrderProvider orderProvider,
    String customerName,
    String phoneNumber,
  ) {
    // Save main context before showing dialogs
    final mainContext = context;
    
    showDialog(
      context: mainContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Creating Order'),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(dialogContext).primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Processing your order...'),
            ],
          ),
        ),
      ),
    );

    orderProvider.submitOrderWithCustomer(
      customerName: customerName,
      phoneNumber: phoneNumber,
    ).then((success) {
      if (mounted) {
        // Close loading dialog first
        if (Navigator.canPop(mainContext)) {
          Navigator.pop(mainContext);
        }

        if (success) {
          ScaffoldMessenger.of(mainContext).showSnackBar(
            const SnackBar(
              content: Text('Order created successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          
          // Wait before popping to let SnackBar be visible
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              // Close cart bottom sheet
              if (Navigator.canPop(mainContext)) {
                Navigator.pop(mainContext);
              }
              // Close order create screen
              if (Navigator.canPop(mainContext)) {
                Navigator.pop(mainContext);
              }
            }
          });
        } else {
          ScaffoldMessenger.of(mainContext).showSnackBar(
            SnackBar(
              content: Text(orderProvider.error ?? 'Failed to create order'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    });
  }
}

/// Product card for selection in order creation
class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          color: Colors.grey.shade300,
          child: const Icon(Icons.inventory, size: 20),
        ),
        title: Text(
          product.name,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          '${AppConstants.currencySymbol}${product.currentPrice.toStringAsFixed(2)}',
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Chip(
                label: Text(
                  product.stockQuantity.toString(),
                  style: const TextStyle(fontSize: 11),
                ),
                avatar: const Icon(Icons.inventory, size: 12),
                backgroundColor: product.stockQuantity > 0
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.add_circle, size: 20),
              onPressed: onAdd,
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(
                minWidth: 28,
                minHeight: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cart item card with quantity controls
class _CartItemCard extends StatefulWidget {
  final OrderLineItem item;
  final OrderProvider orderProvider;

  const _CartItemCard({
    required this.item,
    required this.orderProvider,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard> {
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.item.quantity.toString(),
    );
  }

  @override
  void didUpdateWidget(_CartItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật controller khi quantity thay đổi
    if (oldWidget.item.quantity != widget.item.quantity) {
      _quantityController.text = widget.item.quantity.toString();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.product.name,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppConstants.currencySymbol}${widget.item.product.currentPrice.toStringAsFixed(2)} each',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      widget.orderProvider.removeItem(widget.item.product.id),
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Quantity controls
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () =>
                              widget.orderProvider.decrementQuantity(widget.item.product.id),
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                        SizedBox(
                          width: 50,
                          child: TextField(
                            controller: _quantityController,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 12),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 6),
                            ),
                            onChanged: (value) {
                              final qty = int.tryParse(value) ?? 0;
                              if (qty >= 0) {
                                if (qty == 0) {
                                  widget.orderProvider.removeItem(widget.item.product.id);
                                } else {
                                  widget.orderProvider.updateItemQuantity(
                                      widget.item.product.id, qty);
                                }
                              }
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () =>
                              widget.orderProvider.incrementQuantity(widget.item.product.id),
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Line total
                Flexible(
                  child: Text(
                    '${AppConstants.currencySymbol}${widget.item.lineTotal.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog to input customer information
class _CustomerInfoDialog extends StatefulWidget {
  final Function(String name, String phoneNumber) onSubmit;

  const _CustomerInfoDialog({
    required this.onSubmit,
  });

  @override
  State<_CustomerInfoDialog> createState() => _CustomerInfoDialogState();
}

class _CustomerInfoDialogState extends State<_CustomerInfoDialog> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Customer Information'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                hintText: 'Enter customer name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter phone number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              enabled: !_isLoading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _submit,
          icon: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                )
              : const Icon(Icons.check),
          label: Text(_isLoading ? 'Processing...' : 'Submit'),
        ),
      ],
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.pop(context);
    widget.onSubmit(name, phone);
  }
}
