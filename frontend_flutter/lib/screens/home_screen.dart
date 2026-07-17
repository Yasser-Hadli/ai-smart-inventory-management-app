import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:oraimo_flutter_app/screens/sidebar.dart';
import 'package:oraimo_flutter_app/screens/chart_screen.dart';
import 'package:oraimo_flutter_app/screens/inventory_screen.dart';
import 'package:oraimo_flutter_app/screens/predict_restock_screen.dart';
import 'package:oraimo_flutter_app/models/product.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final int initialTabIndex;
  final ValueChanged<Locale>? onLocaleChange;
  final Locale? currentLocale;

  const HomeScreen({
    super.key,
    this.initialTabIndex = 0,
    this.onLocaleChange,
    this.currentLocale,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  double _drag = 0.0;
  late final AnimationController _snapCtrl;
  static const double _openThreshold = 0.35;
  bool _isTransitioning = false;

  final ApiService _apiService = ApiService();
  List<Product> _products = [];
  bool _isLoading = true;
  String? _error;
  bool _hasLowStock = false;
  String _selectedLanguage = 'FR';
  bool _isLanguageMenuOpen = false;
  int _userPoints = 0;
  bool _isLoadingPoints = true;
  String? _pointsError;

  @override
  void initState() {
    super.initState();
    _snapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheImages();
    });

    _fetchProducts();
    _fetchUserPoints();

    // Initialize selected language from current locale
    _selectedLanguage =
        widget.currentLocale?.languageCode.toUpperCase() ?? 'FR';
  }

  Future<void> _fetchProducts() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('role') ?? 'salesperson';
      List<Map<String, dynamic>> productMaps;
      if (role == 'salesperson') {
        productMaps = await _apiService.getUserProducts();
      } else {
        productMaps = await _apiService.getProducts();
      }
      final products = productMaps.map((map) => Product.fromJson(map)).toList();
      final hasLowStock = products.any((p) => p.quantity <= 5);
      setState(() {
        _products = products;
        _hasLowStock = hasLowStock;
        _isLoading = false;
      });
      // Precache images after products are loaded
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _precacheImages();
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUserPoints() async {
    if (_isLoadingPoints) {
      try {
        final points = await _apiService.getUserPoints();
        setState(() {
          _userPoints = points;
          _isLoadingPoints = false;
        });
      } catch (e) {
        setState(() {
          _userPoints = 0;
          _isLoadingPoints = false;
          _pointsError = e.toString();
        });
      }
    }
  }

  void _precacheImages() {
    for (var product in _products) {
      precacheImage(AssetImage(product.imagePath), context);
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentLocale != oldWidget.currentLocale) {
      setState(() {
        _selectedLanguage =
            widget.currentLocale?.languageCode.toUpperCase() ?? 'FR';
      });
    }
  }

  @override
  void dispose() {
    _snapCtrl.dispose();
    super.dispose();
  }

  Future<void> _animateDragTo(double target) async {
    if (_isTransitioning) return;

    final tween = Tween<double>(
      begin: _drag,
      end: target,
    ).animate(CurvedAnimation(parent: _snapCtrl, curve: Curves.easeOutCubic));

    void tick() => setState(() => _drag = tween.value);

    _snapCtrl
      ..removeListener(tick)
      ..reset()
      ..addListener(tick);

    try {
      await _snapCtrl.forward();
    } finally {
      _snapCtrl.removeListener(tick);
    }
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_isTransitioning) return;
    final h = MediaQuery.of(context).size.height;
    final delta = -details.primaryDelta! / (h * 0.75);
    setState(() => _drag = (_drag + delta).clamp(0.0, 1.0));
  }

  void _onVerticalDragEnd(DragEndDetails details) async {
    if (_isTransitioning) return;
    if (_drag > _openThreshold) {
      await _animateDragTo(1.0);
      // Stay in the morphed state - don't navigate away
    } else {
      await _animateDragTo(0.0);
    }
  }

  void _showLowStockDialog() {
    print('Total products: ${_products.length}');
    print('Product quantities: ${_products.map((p) => p.quantity).toList()}');

    final lowStockProducts = _products.where((p) => p.quantity <= 5).toList();

    print('Low stock products found: ${lowStockProducts.length}');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          AppLocalizations.of(context)!.alerts,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: lowStockProducts.length,
            itemBuilder: (context, index) {
              final product = lowStockProducts[index];
              return ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(product.imagePath, fit: BoxFit.contain),
                  ),
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${product.quantity} ${AppLocalizations.of(context)!.inStock}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontFamily: 'Inter',
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              AppLocalizations.of(context)!.close,
              style: const TextStyle(color: Colors.white, fontFamily: 'Inter'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      DrawerItem(icon: Icons.home, label: AppLocalizations.of(context)!.home),
      DrawerItem(
        icon: Icons.bar_chart,
        label: AppLocalizations.of(context)!.statistics,
      ),
      DrawerItem(
        icon: Icons.inventory,
        label: AppLocalizations.of(context)!.inventory,
      ),
      DrawerItem(
        icon: Icons.refresh,
        label: AppLocalizations.of(context)!.predictRestock,
      ),
    ];

    final pages = [
      _buildHomeContent(context),
      const ChartScreen(),
      const InventoryScreen(showNavigation: false),
      const PredictRestockScreen(),
    ];

    return Sidebar(
      key: ValueKey(widget.currentLocale),
      pages: pages,
      menuItems: menuItems,
      initialIndex: widget.initialTabIndex,
      background: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black, Colors.grey[900]!, Colors.grey[800]!],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    final size = MediaQuery.of(context).size;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              '${AppLocalizations.of(context)!.error}: $_error',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchProducts,
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      );
    }

    final products = _products;
    final minSheet = size.height * 0.25;
    final maxSheet = size.height * 0.85;
    final sheetHeight = lerpDouble(minSheet, maxSheet, _drag)!;

    final baseWidth = size.width * 0.38;
    final baseHeight = size.height * 0.22;
    final expandedWidth = size.width * 0.45;
    final expandedHeight = size.height * 0.28;

    final itemWidth = lerpDouble(baseWidth, expandedWidth, _drag)!;
    final itemHeight = lerpDouble(baseHeight, expandedHeight, _drag)!;
    final itemScale = lerpDouble(0.9, 1.0, _drag)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.deferToChild,
        onVerticalDragUpdate: _onVerticalDragUpdate,
        onVerticalDragEnd: _onVerticalDragEnd,
        child: Stack(
          children: [
            // Contenu centré : logo + carte choix
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo légèrement plus haut
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0),
                    child: Image.asset(
                      'assets/logo_oraimo.png',
                      height: size.height * 0.25,
                    ),
                  ),

                  // Carte avec même gradient que fond et effet 3D
                  Transform.translate(
                    offset: const Offset(0, -20), // remonte la card
                    child: Container(
                      width: size.width * 0.85,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black,
                            Colors.grey[900]!,
                            Colors.grey[850]!,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 18,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.addPhoto,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Row(
                            children: [
                              Expanded(
                                child: _OraimoGradientButton(
                                  icon: Icons.camera_alt_outlined,
                                  label: AppLocalizations.of(context)!.camera,
                                  onPressed: () =>
                                      Navigator.pushNamed(context, '/camera'),
                                  big: true,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _OraimoGradientButton(
                                  icon: Icons.photo_library_outlined,
                                  label: AppLocalizations.of(context)!.gallery,
                                  onPressed: () =>
                                      Navigator.pushNamed(context, '/gallery'),
                                  big: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Top right buttons
            Positioned(
              top: 16 + MediaQuery.of(context).padding.top,
              right: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isLoadingPoints)
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: _PointsButton(points: _userPoints),
                    ),
                  _LanguageButton(
                    selectedLanguage: _selectedLanguage,
                    isOpen: _isLanguageMenuOpen,
                    onToggle: () {
                      setState(() {
                        _isLanguageMenuOpen = !_isLanguageMenuOpen;
                      });
                    },
                    onSelect: (lang) {
                      setState(() {
                        _selectedLanguage = lang;
                        _isLanguageMenuOpen = false;
                      });
                      widget.onLocaleChange?.call(Locale(lang.toLowerCase()));
                    },
                  ),
                  if (_hasLowStock)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: _NotificationButton(
                        onPressed: _showLowStockDialog,
                        count: _products.where((p) => p.quantity <= 5).length,
                      ),
                    ),
                ],
              ),
            ),

            // Language menu
            if (_isLanguageMenuOpen)
              Positioned(
                top: 16 + MediaQuery.of(context).padding.top + 50,
                right: 16 + 25,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLanguageOption('EN'),
                      _buildLanguageOption('FR'),
                      _buildLanguageOption('AR'),
                    ],
                  ),
                ),
              ),

            // Overlay drag
            if (_drag > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    color: Colors.black.withOpacity(0.25 * _drag),
                  ),
                ),
              ),

            // Bottom sheet
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: sheetHeight,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black,
                          Colors.grey[900]!,
                          Colors.grey[850]!,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.45),
                          blurRadius: 18,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Text(
                            AppLocalizations.of(context)!.stock,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _buildMorphingList(
                            products,
                            itemScale,
                            itemWidth,
                            itemHeight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_isTransitioning)
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.01)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMorphingList(
    List<Product> products,
    double itemScale,
    double itemWidth,
    double itemHeight,
  ) {
    // Calculate morphing factor (0 = horizontal, 1 = vertical)
    final morphFactor = (_drag / 0.8).clamp(0.0, 1.0);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: morphFactor < 0.5 ? Axis.horizontal : Axis.vertical,
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Padding(
          padding: EdgeInsets.only(
            right: morphFactor < 0.5 ? 16 : 0,
            bottom: morphFactor >= 0.5 ? 16 : 0,
          ),
          child: Hero(
            tag: product.name,
            transitionOnUserGestures: true,
            flightShuttleBuilder: _heroFlightShuttle,
            child: Transform.scale(
              scale: itemScale,
              child: morphFactor < 0.5
                  ? _buildStockItem(
                      product,
                      width: itemWidth,
                      height: itemHeight,
                    )
                  : _buildInventoryCard(product),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStockItem(
    Product product, {
    double width = 160,
    double height = 140,
  }) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getQuantityColor(product.quantity),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${product.quantity} ${AppLocalizations.of(context)!.inStock}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroFlightShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, _) {
        final t = curved.value;
        final scale = lerpDouble(0.9, 1.0, t)!;
        final dy = lerpDouble(12, 0, t)!;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Material(
              type: MaterialType.transparency,
              child: flightDirection == HeroFlightDirection.push
                  ? toHeroContext.widget
                  : fromHeroContext.widget,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInventoryCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(16),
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(product.imagePath, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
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
                  const SizedBox(height: 8),
                  Text(
                    '${product.quantity} ${AppLocalizations.of(context)!.inStock}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${product.price} ${AppLocalizations.of(context)!.dhs}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            // Removed arrow icon as per user request
          ],
        ),
      ),
    );
  }

  Color _getQuantityColor(int quantity) {
    if (quantity <= 5) return Colors.red[800]!;
    if (quantity <= 10) return Colors.orange[800]!;
    return Colors.green[800]!;
  }

  Widget _buildLanguageOption(String lang) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguage = lang;
          _isLanguageMenuOpen = false;
        });
        widget.onLocaleChange?.call(Locale(lang.toLowerCase()));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedLanguage == lang ? Colors.green : Colors.grey,
            width: 1.5,
          ),
        ),
        child: Text(
          lang,
          style: TextStyle(
            color: _selectedLanguage == lang ? Colors.green : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _PointsButton extends StatelessWidget {
  final int points;

  const _PointsButton({required this.points, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              '$points ${AppLocalizations.of(context)!.pointsAbbr}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationButton extends StatefulWidget {
  final VoidCallback onPressed;
  final int count;

  const _NotificationButton({required this.onPressed, required this.count});

  @override
  State<_NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<_NotificationButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 100),
      child: Material(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            print('Notification button clicked');
            widget.onPressed();
          },
          onHighlightChanged: (highlighted) {
            setState(() => _scale = highlighted ? 0.9 : 1.0);
          },
          child: Stack(
            children: [
              const Padding(
                padding: EdgeInsets.all(10.0),
                child: Icon(Icons.notifications, color: Colors.white),
              ),
              if (widget.count > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        widget.count.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatefulWidget {
  final String selectedLanguage;
  final bool isOpen;
  final VoidCallback onToggle;
  final ValueChanged<String> onSelect;

  const _LanguageButton({
    required this.selectedLanguage,
    required this.isOpen,
    required this.onToggle,
    required this.onSelect,
    Key? key,
  }) : super(key: key);

  @override
  State<_LanguageButton> createState() => _LanguageButtonState();
}

class _LanguageButtonState extends State<_LanguageButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.isOpen) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _LanguageButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _controller.forward();
    } else if (!widget.isOpen && oldWidget.isOpen) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLanguageOption(String lang) {
    return GestureDetector(
      onTap: () => widget.onSelect(lang),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.selectedLanguage == lang ? Colors.green : Colors.grey,
            width: 1.5,
          ),
        ),
        child: Text(
          lang,
          style: TextStyle(
            color: widget.selectedLanguage == lang
                ? Colors.green
                : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onToggle,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(
            widget.selectedLanguage,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }
}

class _OraimoGradientButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool big;

  const _OraimoGradientButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.big = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: big ? 70 : 60,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: big ? 26 : 22, color: Colors.white),
          label: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: big ? 16 : 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          ),
        ),
      ),
    );
  }
}
