import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../config/constants.dart';
import '../utils/logger.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Future<ReportData>? _reportDataFuture;
  final OrderService _orderService = OrderService();
  
  // Filter state
  DateTime? _fromDate;
  DateTime? _toDate;
  String _productName = '';
  late TextEditingController _productNameController;

  @override
  void initState() {
    super.initState();
    _productNameController = TextEditingController();
    // Don't call _loadReportData() here - require user to apply filter first
  }

  @override
  void dispose() {
    _productNameController.dispose();
    super.dispose();
  }

  void _loadReportData() {
    _reportDataFuture = _fetchReportData(
      productName: _productName.isEmpty ? null : _productName,
      fromDate: _fromDate,
      toDate: _toDate,
    );
  }

  Future<ReportData> _fetchReportData({
    String? productName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final soldResponse = await _orderService.getSoldProductsStatistics(
        fromDate: fromDate,
        toDate: toDate,
      );
      final revenueResponse = await _orderService.getRevenueStatistics(
        productName: productName,
        fromDate: fromDate,
        toDate: toDate,
      );

      AppLogger.info('Sold products response: ${soldResponse.isSuccess}');
      AppLogger.info('Revenue response: ${revenueResponse.isSuccess}');

      final soldProducts = <SoldProductStat>[];
      final revenueByProduct = <RevenueByProductStat>[];

      // Safe extract sold products
      if (soldResponse.isSuccess && soldResponse.data != null) {
        try {
          if (soldResponse.data is List) {
            soldProducts.addAll(
              (soldResponse.data as List)
                  .cast<SoldProductStat>()
            );
          }
        } catch (e) {
          AppLogger.warning('Error parsing sold products: $e');
        }
      } else {
        AppLogger.warning('Sold products error: ${soldResponse.message}');
      }

      // Safe extract revenue by product
      if (revenueResponse.isSuccess && revenueResponse.data != null) {
        try {
          if (revenueResponse.data is List) {
            revenueByProduct.addAll(
              (revenueResponse.data as List)
                  .cast<RevenueByProductStat>()
            );
          }
        } catch (e) {
          AppLogger.warning('Error parsing revenue data: $e');
        }
      } else {
        AppLogger.warning('Revenue error: ${revenueResponse.message}');
      }

      return ReportData(
        soldProducts: soldProducts,
        revenueByProduct: revenueByProduct,
      );
    } catch (e) {
      AppLogger.error('Error loading report data: $e');
      // Return empty report data instead of throwing
      return ReportData(
        soldProducts: <SoldProductStat>[],
        revenueByProduct: <RevenueByProductStat>[],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _loadReportData();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                // Product Name
                TextField(
                  controller: _productNameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'Enter product name (optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                // Date Range
                Row(
                  children: [
                    // From Date
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _fromDate ?? DateTime.now().subtract(Duration(days: 30)),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() {
                              _fromDate = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _fromDate != null
                                      ? '${_fromDate!.day}/${_fromDate!.month}/${_fromDate!.year}'
                                      : 'From Date',
                                  style: TextStyle(
                                    color: _fromDate != null ? Colors.black : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // To Date
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _toDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() {
                              _toDate = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _toDate != null
                                      ? '${_toDate!.day}/${_toDate!.month}/${_toDate!.year}'
                                      : 'To Date',
                                  style: TextStyle(
                                    color: _toDate != null ? Colors.black : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Buttons
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        final productName = _productNameController.text.trim();
                        if (productName.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng nhập tên sản phẩm'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        setState(() {
                          _productName = productName;
                          _loadReportData();
                        });
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Apply Filter'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _productNameController.clear();
                          _productName = '';
                          _fromDate = null;
                          _toDate = null;
                          _reportDataFuture = null;
                        });
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Data
          Expanded(
            child: Builder(
              builder: (context) {
                // Show initial message if no filter applied
                if (_reportDataFuture == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Enter Product Name',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Fill in product name and click Apply to view statistics',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return FutureBuilder<ReportData>(
                  future: _reportDataFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bar_chart_rounded,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text('No report data available'),
                          ],
                        ),
                      );
                    }

                final reportData = snapshot.data!;
                
                // Show empty state if no data
                if (reportData.soldProducts.isEmpty && reportData.revenueByProduct.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Statistics Found',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters or create some orders',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Summary Cards
                      _SummaryCards(reportData: reportData),
                      const SizedBox(height: 24),
                      // Pie Chart - Revenue by Product
                      if (reportData.revenueByProduct.isNotEmpty)
                        _RevenueByProductChart(data: reportData.revenueByProduct),
                      if (reportData.revenueByProduct.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No revenue data available',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Bar Chart - Quantity Sold by Product
                      if (reportData.soldProducts.isNotEmpty)
                        _SoldProductsChart(data: reportData.soldProducts),
                      if (reportData.soldProducts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No sales data available',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Data Table - Sold Products Summary
                      if (reportData.soldProducts.isNotEmpty)
                        _SoldProductsTable(data: reportData.soldProducts),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ReportData {
  final List<SoldProductStat> soldProducts;
  final List<RevenueByProductStat> revenueByProduct;

  ReportData({
    required this.soldProducts,
    required this.revenueByProduct,
  });

  double get totalRevenue {
    return revenueByProduct.fold(0.0, (sum, item) => sum + item.totalRevenue);
  }

  int get totalProductsSold {
    return soldProducts.fold(0, (sum, item) => sum + item.quantitySold);
  }
}

class _SummaryCards extends StatelessWidget {
  final ReportData reportData;

  const _SummaryCards({
    required this.reportData,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(
              title: 'Total Revenue',
              value:
                  '${AppConstants.currencySymbol}${reportData.totalRevenue.toStringAsFixed(2)}',
              icon: Icons.trending_up,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _SummaryCard(
              title: 'Products Sold',
              value: '${reportData.totalProductsSold}',
              icon: Icons.inventory,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _SummaryCard(
              title: 'Product Types',
              value: '${reportData.revenueByProduct.length}',
              icon: Icons.category,
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueByProductChart extends StatelessWidget {
  final List<RevenueByProductStat> data;

  const _RevenueByProductChart({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    // Filter out items with zero revenue
    final filteredData =
        data.where((item) => item.totalRevenue > 0).toList();

    if (filteredData.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Revenue by Product',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: PieChart(
              PieChartData(
                sections: filteredData.map((item) {
                  final revenue = item.totalRevenue;
                  final totalRevenue =
                      filteredData.fold(0.0, (sum, i) => sum + i.totalRevenue);
                  final percentage = totalRevenue > 0 ? (revenue / totalRevenue) * 100 : 0;

                  return PieChartSectionData(
                    value: revenue,
                    title: '${percentage.toStringAsFixed(1)}%',
                    radius: 100,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          ..._buildLegend(filteredData),
        ],
      ),
    );
  }

  List<Widget> _buildLegend(List<RevenueByProductStat> data) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];

    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final color = colors[index % colors.length];

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.productName,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            Text(
              '${AppConstants.currencySymbol}${item.totalRevenue.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _SoldProductsChart extends StatelessWidget {
  final List<SoldProductStat> data;

  const _SoldProductsChart({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    // Filter out items with zero quantity
    final filteredData =
        data.where((item) => item.quantitySold > 0).toList();

    if (filteredData.isEmpty) {
      return const SizedBox.shrink();
    }

    // Sort by quantity (descending)
    filteredData.sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    // Take top 10
    final topData = filteredData.take(10).toList();

    final maxQuantity = topData.isNotEmpty
        ? topData.first.quantitySold.toDouble()
        : 1.0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Products by Quantity Sold',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxQuantity,
                barTouchData: BarTouchData(
                  enabled: true,
                  handleBuiltInTouches: true,
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= topData.length) {
                          return const Text('');
                        }
                        final product = topData[index];
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            product.productName,
                            style: const TextStyle(fontSize: 8),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxQuantity / 5,
                ),
                barGroups: topData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: item.quantitySold.toDouble(),
                        color: Colors.blue.shade400,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoldProductsTable extends StatelessWidget {
  final List<SoldProductStat> data;

  const _SoldProductsTable({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    // Sort by quantity (descending)
    final sortedData = [...data]
        ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sold Products Summary',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('Quantity'), numeric: true),
              ],
              rows: sortedData
                  .map((item) => DataRow(
                        cells: [
                          DataCell(Text(item.productName)),
                          DataCell(
                            Text('${item.quantitySold}'),
                            onTap: null,
                          ),
                        ],
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
