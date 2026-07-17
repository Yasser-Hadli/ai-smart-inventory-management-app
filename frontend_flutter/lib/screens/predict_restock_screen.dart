import 'package:flutter/material.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:oraimo_flutter_app/models/product.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';

class PredictRestockScreen extends StatefulWidget {
  const PredictRestockScreen({super.key});

  @override
  State<PredictRestockScreen> createState() => _PredictRestockScreenState();
}

class _PredictRestockScreenState extends State<PredictRestockScreen> {
  final ApiService _apiService = ApiService();
  List<Product> _products = [];
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _predictions = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      try {
        final productsData = await _apiService.getUserProducts();

        _products = productsData
            .map((json) {
              try {
                return Product.fromJson(json);
              } catch (e) {
                print('Error parsing product: $e');
                return null;
              }
            })
            .where((product) => product != null)
            .cast<Product>()
            .toList();
      } catch (productsError) {
        print('Warning: Failed to fetch user products: $productsError');
        _products = [];
      }

      try {
        final predictionsData = await _apiService.getRestockPredictions();

        setState(() {
          _predictions = predictionsData
              .where((item) => item is Map<String, dynamic>)
              .map((e) => e as Map<String, dynamic>)
              .toList();

          _isLoading = false;
        });
      } catch (predictionsError) {
        setState(() {
          _error = 'Impossible de charger les prédictions: $predictionsError';
          _predictions = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur générale: $e';
        _isLoading = false;
      });
    }
  }

  double _safeToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    if (value is num) return value.toDouble();
    return 0.0;
  }

  int _safeToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  Color _getUrgencyColor(String urgency) {
    switch (urgency) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow;
      default:
        return Colors.green;
    }
  }

  String _getUrgencyText(String urgency, BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    switch (urgency) {
      case 'critical':
        return loc.critical;
      case 'high':
        return loc.high;
      case 'medium':
        return loc.medium;
      default:
        return loc.low;
    }
  }

  String _getFallbackImagePath(String productName) {
    final name = productName.toLowerCase();

    if (name.contains('cannon')) {
      return 'assets/images/cannon.png';
    }

    if (name.contains('halo 2s') || name.contains('halo2s')) {
      return 'assets/images/halo2s.png';
    }

    if (name.contains('halo lite') || name.contains('halolite')) {
      return 'assets/images/haloLite.png';
    }

    return 'assets/images/unknown_product.png';
  }

  Product _findProductForPrediction(String productId, String productName) {
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (e) {
      return Product(
        id: productId,
        name: productName,
        imagePath: _getFallbackImagePath(productName),
        quantity: 0,
        description: '',
        price: 0.0,
        category: '',
        totalValue: 0.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black, Colors.grey[900]!, Colors.grey[850]!],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 65,
          title: Text(
            AppLocalizations.of(context)!.predictRestockTitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _fetchData,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.productsNeedingRestock,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _predictions.isEmpty
                              ? Center(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .noPredictionData,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: _predictions.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 16),
                                  itemBuilder: (context, index) {
                                    final prediction = _predictions[index];

                                    final productId =
                                        prediction['product_id']?.toString() ??
                                            '';
                                    final productName =
                                        prediction['product_name'] as String? ??
                                            'Produit inconnu';

                                    final adjustedConsumption = _safeToDouble(
                                      prediction['adjustedConsumption'],
                                    );

                                    final backendUrgency =
                                        prediction['urgency'] as String? ??
                                            'low';

                                    final backendRecommendedRestock =
                                        _safeToInt(
                                      prediction['recommendedRestock'],
                                    );

                                    final product = _findProductForPrediction(
                                      productId,
                                      productName,
                                    );

                                    final currentStock = product.quantity;

                                    final bool isOutOfStock =
                                        currentStock <= 0;
                                    final bool isLowStock =
                                        currentStock > 0 && currentStock <= 5;

                                    final String displayUrgency = isOutOfStock
                                        ? 'critical'
                                        : isLowStock
                                            ? 'high'
                                            : backendUrgency;

                                    final int displayRecommendedRestock =
                                        isOutOfStock
                                            ? 10
                                            : isLowStock &&
                                                    backendRecommendedRestock ==
                                                        0
                                                ? 5
                                                : backendRecommendedRestock;

                                    final bool needsRestock = isOutOfStock ||
                                        isLowStock ||
                                        displayRecommendedRestock > 0;

                                    final String actionMessage = isOutOfStock
                                        ? 'Stock épuisé - Réassort urgent recommandé'
                                        : isLowStock
                                            ? 'Stock faible - Réassort conseillé'
                                            : needsRestock
                                                ? 'Réassort conseillé'
                                                : AppLocalizations.of(context)!
                                                    .sufficientStock;

                                    final Color urgencyColor =
                                        needsRestock
                                            ? _getUrgencyColor(displayUrgency)
                                            : Colors.green;

                                    return Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1a1a1a),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.3),
                                            blurRadius: 10,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 60,
                                                  height: 60,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                    gradient:
                                                        const LinearGradient(
                                                      colors: [
                                                        Color(0xFF00A651),
                                                        Color(0xFF6EDC00),
                                                      ],
                                                      begin: Alignment.topLeft,
                                                      end:
                                                          Alignment.bottomRight,
                                                    ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                    child: Image.asset(
                                                      product.imagePath,
                                                      fit: BoxFit.contain,
                                                      errorBuilder: (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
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
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        product.name,
                                                        style:
                                                            const TextStyle(
                                                          fontFamily: 'Inter',
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: urgencyColor
                                                              .withOpacity(
                                                            0.2,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            12,
                                                          ),
                                                          border: Border.all(
                                                            color: urgencyColor,
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Text(
  needsRestock
      ? _getUrgencyText(displayUrgency, context)
      : 'Suffisant',
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Inter',
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                urgencyColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .currentStockUnits(
                                                currentStock.toString(),
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 14,
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .adjustedConsumption(
                                                adjustedConsumption
                                                    .toStringAsFixed(1),
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                color: Colors.white60,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .recommendedRestock(
                                                displayRecommendedRestock
                                                    .toString(),
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                color: Colors.white70,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: urgencyColor
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: urgencyColor
                                                      .withOpacity(0.3),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    needsRestock
                                                        ? Icons.warning
                                                        : Icons.check_circle,
                                                    color: urgencyColor,
                                                    size: 20,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      actionMessage,
                                                      style: TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontSize: 12,
                                                        color: urgencyColor,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}