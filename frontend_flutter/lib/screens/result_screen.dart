import 'package:flutter/material.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'dart:math';

class ResultScreen extends StatefulWidget {
  final String imagePath;

  const ResultScreen({super.key, required this.imagePath});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isLoading = false;
  String? _error;
  String? _detectedClass;
  bool _isAnimating = false;
  OverlayEntry? _overlayEntry;
  final GlobalKey _pointsKey = GlobalKey();

  final Map<String, String> productImages = {
    "Cannon 18D OCW5183EC53": "assets/images/cannon.png",
    "Halo 2s OEPE21P": "assets/images/halo2s.png",
    "Halo Lite OEP320": "assets/images/haloLite.png",
  };

  final ApiService _apiService = ApiService();
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  int _points = 5;

  void _updatePoints() {
    int qty = int.tryParse(_quantityController.text) ?? 1;
    setState(() => _points = 5 * qty);
  }

  void _onConfirmPressed() {
    if (_isAnimating) return;
    setState(() => _isAnimating = true);
    _startPointsAnimation();
  }

  void _startPointsAnimation() {
    final RenderBox box =
        _pointsKey.currentContext!.findRenderObject() as RenderBox;
    final Offset startPosition = box.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => _PointsAnimationOverlay(
        startPosition: startPosition,
        points: _points,
        onComplete: _onAnimationComplete,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _onAnimationComplete() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isAnimating = false);

    Navigator.pushNamed(
      context,
      '/operation-selection',
      arguments: {
        'detectedClass': _detectedClass,
        'quantity': int.tryParse(_quantityController.text) ?? 1,
        'imagePath': widget.imagePath,
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(_updatePoints);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _error = null;
        });
        try {
          String detected = await _apiService.sendImageToApi(widget.imagePath);
          if (mounted) {
            setState(() {
              _detectedClass = detected;
              _isLoading = false;
            });
          }
          if (detected != 'Unknown Product') {
            String imageAssetPath =
                productImages[detected] ?? 'assets/images/unknown_product.png';
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _error = e.toString();
              _isLoading = false;
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _quantityController.removeListener(_updatePoints);
    _quantityController.dispose();
    super.dispose();
  }

  ScreenSizeCategory _getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return ScreenSizeCategory.extraSmall;
    if (width < 400) return ScreenSizeCategory.small;
    if (width < 600) return ScreenSizeCategory.medium;
    return ScreenSizeCategory.large;
  }

  @override
  Widget build(BuildContext context) {
    String productImage =
        _detectedClass != null && _detectedClass != 'Unknown Product'
        ? productImages[_detectedClass] ?? 'assets/images/cannon.png'
        : 'assets/images/unknown_product.png';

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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.resultTitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: _buildBody(productImage),
      ),
    );
  }

  Widget _buildBody(String productImage) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.analyzing,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                try {
                  String detected = await _apiService.sendImageToApi(
                    widget.imagePath,
                  );
                  setState(() {
                    _detectedClass = detected;
                    _isLoading = false;
                  });
                } catch (e) {
                  setState(() {
                    _error = e.toString();
                    _isLoading = false;
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = _getScreenSize(context);
        final isPortrait =
            MediaQuery.of(context).orientation == Orientation.portrait;
        final availableHeight = constraints.maxHeight;

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsets.only(
                top: kToolbarHeight + MediaQuery.of(context).padding.top + 16,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      isPortrait ? 16 : 8,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(screenSize.padding),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_detectedClass != null &&
                                    _detectedClass != 'Unknown Product')
                                ? Colors.green.withOpacity(0.6)
                                : Colors.red.withOpacity(0.6),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _detectedClass ?? 'Analyse en cours...',
                          style: TextStyle(
                            fontSize: screenSize.titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                blurRadius: 10,
                                color:
                                    (_detectedClass != null &&
                                        _detectedClass != 'Unknown Product')
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenSize.padding,
                      vertical: screenSize.padding,
                    ),
                    child: Container(
                      constraints: BoxConstraints(
                        maxHeight: isPortrait
                            ? availableHeight * 0.5
                            : availableHeight * 0.34,
                        minHeight: isPortrait
                            ? availableHeight * 0.24
                            : availableHeight * 0.14,
                      ),
                      child: AspectRatio(
                        aspectRatio: isPortrait ? 0.85 : 1.3,
                        child: Card(
                          elevation: 20,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          color: Colors.transparent,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF00A651),
                                  Color(0xFF6EDC00),
                                  Color(0xFF00A651),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.5, 1.0],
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
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.transparent,
                                ),
                                child: Image.asset(
                                  productImage,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[900],
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: Colors.white54,
                                          size: 100,
                                        ),
                                      ),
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

                  SizedBox(height: screenSize.padding),

                  if (_detectedClass == 'Unknown Product') ...[
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange[800]!, Colors.orange[600]!],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.refresh,
                          size: 30,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                      ),
                    ),
                  ] else ...[
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        screenSize.padding * 1.5,
                        screenSize.padding,
                        screenSize.padding * 1.5,
                        screenSize.padding * 2,
                      ),
                      child: _buildActionButtons(
                        context,
                        screenSize,
                        isPortrait,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    ScreenSizeCategory screenSize,
    bool isPortrait,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Row(
            key: _pointsKey,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star,
                color: Colors.green,
                size: screenSize.bodyFontSize * 0.8,
              ),
              const SizedBox(width: 4),
              Text(
                '${AppLocalizations.of(context)!.points} : +$_points',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: screenSize.bodyFontSize * 0.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: screenSize.spacing * 0.5),
        if (isPortrait) ...[
          Row(
            children: [
              Expanded(
                flex: screenSize == ScreenSizeCategory.extraSmall ? 2 : 3,
                child: Row(
                  children: [
                    if (screenSize != ScreenSizeCategory.extraSmall) ...[
                      Text(
                        AppLocalizations.of(context)!.quantity,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: screenSize.bodyFontSize,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Container(
                        height: screenSize.buttonHeight,
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[800]!),
                        ),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          controller: _quantityController,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: screenSize.padding,
                            ),
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenSize.bodyFontSize,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: screenSize.spacing),

              Container(
                width: screenSize.buttonHeight,
                height: screenSize.buttonHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red[800]!, Colors.red[600]!],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(
                    screenSize.buttonHeight / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    size: screenSize.iconSize,
                    color: Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                ),
              ),
              SizedBox(width: screenSize.spacing),

              Container(
                width: screenSize.buttonHeight,
                height: screenSize.buttonHeight,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(
                    screenSize.buttonHeight / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _onConfirmPressed,
                  icon: Icon(
                    Icons.check,
                    size: screenSize.iconSize,
                    color: Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                ),
              ),
            ],
          ),
        ] else ...[
          Container(
            height: screenSize.buttonHeight,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[800]!),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              controller: _quantityController,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenSize.padding,
                ),
                hintText: '${AppLocalizations.of(context)!.quantity} 1',
                hintStyle: TextStyle(
                  color: Colors.white54,
                  fontSize: screenSize.bodyFontSize,
                ),
              ),
              style: TextStyle(
                color: Colors.white,
                fontSize: screenSize.bodyFontSize,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: screenSize.spacing),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: screenSize.buttonHeight,
                height: screenSize.buttonHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red[800]!, Colors.red[600]!],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(
                    screenSize.buttonHeight / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    size: screenSize.iconSize,
                    color: Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                ),
              ),
              SizedBox(width: screenSize.spacing * 2),

              Container(
                width: screenSize.buttonHeight,
                height: screenSize.buttonHeight,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(
                    screenSize.buttonHeight / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _onConfirmPressed,
                  icon: Icon(
                    Icons.check,
                    size: screenSize.iconSize,
                    color: Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

enum ScreenSizeCategory { extraSmall, small, medium, large }

extension ScreenSizeCategoryExtension on ScreenSizeCategory {
  double get padding {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 12.0;
      case ScreenSizeCategory.small:
        return 16.0;
      case ScreenSizeCategory.medium:
        return 20.0;
      case ScreenSizeCategory.large:
        return 24.0;
    }
  }

  double get spacing {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 8.0;
      case ScreenSizeCategory.small:
        return 12.0;
      case ScreenSizeCategory.medium:
        return 16.0;
      case ScreenSizeCategory.large:
        return 20.0;
    }
  }

  double get titleFontSize {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 16.0;
      case ScreenSizeCategory.small:
        return 18.0;
      case ScreenSizeCategory.medium:
        return 20.0;
      case ScreenSizeCategory.large:
        return 24.0;
    }
  }

  double get bodyFontSize {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 12.0;
      case ScreenSizeCategory.small:
        return 14.0;
      case ScreenSizeCategory.medium:
        return 16.0;
      case ScreenSizeCategory.large:
        return 18.0;
    }
  }

  double get buttonHeight {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 45.0;
      case ScreenSizeCategory.small:
        return 50.0;
      case ScreenSizeCategory.medium:
        return 55.0;
      case ScreenSizeCategory.large:
        return 60.0;
    }
  }

  double get iconSize {
    switch (this) {
      case ScreenSizeCategory.extraSmall:
        return 20.0;
      case ScreenSizeCategory.small:
        return 22.0;
      case ScreenSizeCategory.medium:
        return 24.0;
      case ScreenSizeCategory.large:
        return 26.0;
    }
  }
}

class _PointsAnimationOverlay extends StatefulWidget {
  final Offset startPosition;
  final int points;
  final VoidCallback onComplete;

  const _PointsAnimationOverlay({
    required this.startPosition,
    required this.points,
    required this.onComplete,
  });

  @override
  State<_PointsAnimationOverlay> createState() =>
      _PointsAnimationOverlayState();
}

class _PointsAnimationOverlayState extends State<_PointsAnimationOverlay>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<Offset>> _positionAnimations;
  late List<Animation<double>> _scaleAnimations;
  late List<Animation<double>> _opacityAnimations;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _controllers = List.generate(
      10,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      ),
    );

    _positionAnimations = _controllers.map((controller) {
      final endX = widget.startPosition.dx + (random.nextDouble() - 0.5) * 200;
      final endY = -50.0;
      return Tween<Offset>(
        begin: widget.startPosition,
        end: Offset(endX, endY),
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInCubic));
    }).toList();

    _scaleAnimations = _controllers
        .map(
          (controller) => Tween<double>(
            begin: 1.0,
            end: 0.5,
          ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut)),
        )
        .toList();

    _opacityAnimations = _controllers
        .map(
          (controller) => Tween<double>(
            begin: 1.0,
            end: 0.0,
          ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut)),
        )
        .toList();

    for (var controller in _controllers) {
      controller.forward();
    }

    Future.delayed(const Duration(milliseconds: 500), widget.onComplete);
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(
        10,
        (index) => AnimatedBuilder(
          animation: _controllers[index],
          builder: (context, child) => Positioned(
            left: _positionAnimations[index].value.dx,
            top: _positionAnimations[index].value.dy,
            child: Opacity(
              opacity: _opacityAnimations[index].value,
              child: Transform.scale(
                scale: _scaleAnimations[index].value,
                child: const Icon(Icons.star, color: Colors.green, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
