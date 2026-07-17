import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';
import 'package:oraimo_flutter_app/models/product.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _operations = [];
  List<Product> _products = [];

  bool _isLoading = true;
  String? _error;

  int _currentProductIndex = 0;
  bool _showMoneyChart = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final operations = await _apiService.getInventoryOperations();

      final productMaps = await _apiService.getUserProducts();

      setState(() {
        _operations = operations;
        _products = productMaps.map((map) => Product.fromJson(map)).toList();
        _isLoading = false;

        if (_currentProductIndex >= _products.length) {
          _currentProductIndex = 0;
        }
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  int _safeToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  bool _isSaleOperation(String operationType) {
    final type = operationType.toLowerCase().trim();

    return type == 'vente' ||
        type == 'sale' ||
        type == 'sell' ||
        type == 'exit' ||
        type == 'remove';
  }

  bool _isRestockOperation(String operationType) {
    final type = operationType.toLowerCase().trim();

    return type == 'restock' ||
        type == 'add' ||
        type == 'entry' ||
        type == 'purchase';
  }

  List<Map<String, dynamic>> _getProductOperations(Product product) {
    final productId = product.id.toString();
    final productName = product.name.toString();

    final filteredOperations = _operations.where((op) {
      final opProductId = op['product_id']?.toString() ?? '';
      final opProductName = op['product_name']?.toString() ?? '';

      return opProductId == productId || opProductName == productName;
    }).toList();

    filteredOperations.sort((a, b) {
      final dateA = a['operation_date']?.toString() ?? '';
      final dateB = b['operation_date']?.toString() ?? '';
      return dateA.compareTo(dateB);
    });

    return filteredOperations;
  }

  double _getMaxYForQuantityChart() {
    if (_products.isEmpty) return 10;

    final product = _products[_currentProductIndex];
    final productOperations = _getProductOperations(product);

    int cumulativeQuantity = 0;
    int maxQuantity = product.quantity;

    for (final op in productOperations) {
      final operationType = (op['operation_type'] ?? '').toString();
      final quantity = _safeToInt(op['quantity']);

      if (_isRestockOperation(operationType)) {
        cumulativeQuantity += quantity;
      } else if (_isSaleOperation(operationType)) {
        cumulativeQuantity -= quantity;
      }

      if (cumulativeQuantity < 0) {
        cumulativeQuantity = 0;
      }

      if (cumulativeQuantity > maxQuantity) {
        maxQuantity = cumulativeQuantity;
      }
    }

    if (maxQuantity <= 0) return 10;
    return (maxQuantity + 5).toDouble();
  }

  List<String> _monthNames() {
    return [
      AppLocalizations.of(context)!.jan,
      AppLocalizations.of(context)!.feb,
      AppLocalizations.of(context)!.mar,
      AppLocalizations.of(context)!.apr,
      AppLocalizations.of(context)!.may,
      AppLocalizations.of(context)!.jun,
      AppLocalizations.of(context)!.jul,
      AppLocalizations.of(context)!.aug,
      AppLocalizations.of(context)!.sep,
      AppLocalizations.of(context)!.oct,
      AppLocalizations.of(context)!.nov,
      AppLocalizations.of(context)!.dec,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black, Colors.grey[900]!, Colors.grey[800]!],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.statistics,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 65,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        '${AppLocalizations.of(context)!.error}: $_error',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _fetchData,
                      child: Text(AppLocalizations.of(context)!.retry),
                    ),
                  ],
                ),
              )
            : _products.isEmpty
            ? Center(
                child: Text(
                  AppLocalizations.of(context)!.noProductsFound,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            : Column(
                children: [
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: PageView.builder(
                      itemCount: _products.length,
                      controller: PageController(viewportFraction: 0.8),
                      onPageChanged: (index) {
                        setState(() {
                          _currentProductIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final product = _products[index];

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          child: Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            color: Colors.transparent,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    const Color.fromARGB(255, 51, 49, 49),
                                    Colors.grey[900]!,
                                    Colors.grey[850]!,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF00A651),
                                            Color(0xFF6EDC00),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.asset(
                                          product.imagePath,
                                          fit: BoxFit.contain,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Image.asset(
                                                  'assets/images/unknown_product.png',
                                                  fit: BoxFit.contain,
                                                );
                                              },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _showMoneyChart =
                                                      !_showMoneyChart;
                                                });
                                              },
                                              child: Text(
                                                product.name,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(
                                                0.5,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white.withOpacity(
                                                  0.3,
                                                ),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              _showMoneyChart
                                                  ? AppLocalizations.of(
                                                      context,
                                                    )!.moneyPage
                                                  : AppLocalizations.of(
                                                      context,
                                                    )!.chartPage,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _showMoneyChart = !_showMoneyChart;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _showMoneyChart
                              ? const Color(0xFFFFD700).withOpacity(0.8)
                              : const Color(0xFF00A651).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _showMoneyChart
                              ? AppLocalizations.of(context)!.monthlyRevenue
                              : AppLocalizations.of(context)!.quantities,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      _showMoneyChart
                          ? AppLocalizations.of(context)!.monthlyRevenueTitle(
                              _products[_currentProductIndex].name,
                            )
                          : AppLocalizations.of(
                              context,
                            )!.quantityEvolutionTitle(
                              _products[_currentProductIndex].name,
                            ),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        elevation: 20,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                const Color.fromARGB(255, 51, 49, 49),
                                Colors.grey[900]!,
                                Colors.grey[850]!,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: _showMoneyChart
                                ? Stack(
                                    children: [
                                      BarChart(_buildMoneyBarChartData()),
                                      if (!_hasSalesForCurrentProduct())
                                        Center(
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(
                                                0.7,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.noSalesRecorded,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  )
                                : LineChart(
                                    LineChartData(
                                      minY: 0,
                                      maxY: _getMaxYForQuantityChart(),
                                      lineBarsData: [_buildLineChartData()],
                                      titlesData: FlTitlesData(
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 28,
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              final productOperations =
                                                  _getProductOperations(
                                                    _products[_currentProductIndex],
                                                  );

                                              if (index >= 0 &&
                                                  index <
                                                      productOperations
                                                          .length) {
                                                final rawDate =
                                                    productOperations[index]['operation_date']
                                                        ?.toString();

                                                if (rawDate != null &&
                                                    rawDate.isNotEmpty) {
                                                  final date =
                                                      DateTime.tryParse(
                                                        rawDate,
                                                      );

                                                  if (date != null) {
                                                    return Text(
                                                      AppLocalizations.of(
                                                        context,
                                                      )!.dayMonth(
                                                        date.day.toString(),
                                                        date.month.toString(),
                                                      ),
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                      ),
                                                    );
                                                  }
                                                }
                                              }

                                              return const Text('');
                                            },
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 50,
                                            getTitlesWidget: (value, meta) {
                                              return Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.quantityValue(value.toInt()),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        topTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        rightTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                      ),
                                      borderData: FlBorderData(
                                        show: true,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 1,
                                        ),
                                      ),
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: true,
                                        drawHorizontalLine: true,
                                        horizontalInterval: 1,
                                        verticalInterval: 1,
                                        getDrawingHorizontalLine: (value) {
                                          return FlLine(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                            strokeWidth: 1,
                                          );
                                        },
                                        getDrawingVerticalLine: (value) {
                                          return FlLine(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                            strokeWidth: 1,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  bool _hasSalesForCurrentProduct() {
    final productOperations = _getProductOperations(
      _products[_currentProductIndex],
    );

    return productOperations.any((op) {
      final operationType = (op['operation_type'] ?? '').toString();
      return _isSaleOperation(operationType);
    });
  }

  LineChartBarData _buildLineChartData() {
    final currentProduct = _products[_currentProductIndex];
    final productOperations = _getProductOperations(currentProduct);

    final spots = <FlSpot>[];

    int cumulativeQuantity = 0;

    if (productOperations.isEmpty) {
      spots.add(FlSpot(0, currentProduct.quantity.toDouble()));
    } else {
      for (int i = 0; i < productOperations.length; i++) {
        final op = productOperations[i];

        final operationType = (op['operation_type'] ?? '').toString();
        final quantity = _safeToInt(op['quantity']);

        if (_isRestockOperation(operationType)) {
          cumulativeQuantity += quantity;
        } else if (_isSaleOperation(operationType)) {
          cumulativeQuantity -= quantity;
        }

        if (cumulativeQuantity < 0) {
          cumulativeQuantity = 0;
        }

        spots.add(FlSpot(i.toDouble(), cumulativeQuantity.toDouble()));
      }
    }

    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: const Color(0xFF00A651),
      barWidth: 3,
      belowBarData: BarAreaData(
        show: true,
        color: const Color(0xFF00A651).withOpacity(0.1),
      ),
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: 4,
            color: const Color(0xFF00A651),
            strokeWidth: 2,
            strokeColor: Colors.white,
          );
        },
      ),
    );
  }

  BarChartData _buildMoneyBarChartData() {
    final productOperations = _getProductOperations(
      _products[_currentProductIndex],
    );
    final currentProduct = _products[_currentProductIndex];

    final monthlyRevenue = <String, double>{};

    for (final op in productOperations) {
      final operationType = (op['operation_type'] ?? '').toString();

      if (_isSaleOperation(operationType)) {
        final rawDate = op['operation_date']?.toString();

        if (rawDate == null || rawDate.isEmpty) continue;

        final date = DateTime.tryParse(rawDate);

        if (date == null) continue;

        final monthKey =
            '${date.year}-${date.month.toString().padLeft(2, '0')}';

        final quantity = _safeToInt(op['quantity']);
        final price = currentProduct.price;
        final revenue = quantity * price;

        monthlyRevenue[monthKey] = (monthlyRevenue[monthKey] ?? 0) + revenue;
      }
    }

    if (monthlyRevenue.isEmpty) {
      final now = DateTime.now();

      for (int i = 2; i >= 0; i--) {
        final date = DateTime(now.year, now.month - i, 1);
        final monthKey =
            '${date.year}-${date.month.toString().padLeft(2, '0')}';
        monthlyRevenue[monthKey] = 0.0;
      }
    }

    final sortedMonths = monthlyRevenue.keys.toList()..sort();

    final maxRevenue = monthlyRevenue.values.fold<double>(
      0.0,
      (max, value) => value > max ? value : max,
    );

    final double maxY = maxRevenue <= 0
        ? 100
        : (((maxRevenue / 100).ceil() * 100) + 100).toDouble();

    final double yInterval = maxY <= 1000
        ? 100
        : maxY <= 2000
        ? 200
        : 500;

    final barGroups = sortedMonths.asMap().entries.map((entry) {
      final index = entry.key;
      final month = entry.value;
      final revenue = monthlyRevenue[month] ?? 0.0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: revenue > 0 ? revenue : 0.1,
            color: const Color(0xFF00A651),
            width: 20,
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: Colors.white.withOpacity(0.5),
              width: 1,
            ),
          ),
        ],
      );
    }).toList();

    return BarChartData(
      minY: 0,
      maxY: maxY,
      backgroundColor: Colors.transparent,
      barGroups: barGroups,
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          axisNameWidget: Text(
            AppLocalizations.of(context)!.monthAxis,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          axisNameSize: 24,
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 34,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();

              if (index >= 0 && index < sortedMonths.length) {
                final monthKey = sortedMonths[index];
                final parts = monthKey.split('-');
                final year = parts[0];
                final month = int.parse(parts[1]);

                final monthNames = _monthNames();

                return Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    '${monthNames[month - 1]} ${year.substring(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                );
              }

              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: Text(
            AppLocalizations.of(context)!.revenueAxis,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          axisNameSize: 36,
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 72,
            interval: yInterval,
            getTitlesWidget: (value, meta) {
              return Text(
                '${value.toInt()} DHS',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              );
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        drawHorizontalLine: true,
        horizontalInterval: yInterval,
        getDrawingHorizontalLine: (value) {
          return FlLine(color: Colors.white.withOpacity(0.1), strokeWidth: 1);
        },
        getDrawingVerticalLine: (value) {
          return FlLine(color: Colors.white.withOpacity(0.1), strokeWidth: 1);
        },
      ),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: Colors.black87,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final monthKey = sortedMonths[groupIndex];
            final parts = monthKey.split('-');
            final year = parts[0];
            final month = int.parse(parts[1]);

            final monthNames = _monthNames();

            final revenue = rod.toY <= 0.1 ? 0 : rod.toY.toInt();

            return BarTooltipItem(
              '${monthNames[month - 1]} $year\n$revenue DHS',
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            );
          },
        ),
      ),
    );
  }
}
