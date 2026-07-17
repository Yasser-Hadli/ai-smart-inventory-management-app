import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector_math;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';

class Sidebar extends StatefulWidget {
  final List<Widget> pages;
  final List<DrawerItem> menuItems;
  final int initialIndex;
  final double openTranslateX;
  final double openRotationY;
  final double openScale;
  final Duration duration;
  final Color pageShadowColor;
  final double perspective;
  final BoxDecoration? background;
  final PreferredSizeWidget? appBar;

  const Sidebar({
    super.key,
    required this.pages,
    required this.menuItems,
    this.initialIndex = 0,
    this.openTranslateX = 260,
    this.openRotationY = 0.22,
    this.openScale = 0.88,
    this.duration = const Duration(milliseconds: 280),
    this.pageShadowColor = const Color(0xAA000000),
    this.perspective = 0.0012,
    this.background,
    this.appBar,
  }) : assert(pages.length > 0),
       assert(menuItems.length > 0),
       assert(pages.length == menuItems.length);

  @override
  State<Sidebar> createState() => SidebarState();
}

class SidebarState extends State<Sidebar> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _t;
  late final PageController _pageController;
  int _index = 0;

  bool get _isOpen => _ctrl.value > 0.5;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: _index);
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _t = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void open() => _ctrl.forward();
  void close() => _ctrl.reverse();
  void toggle() => _isOpen ? close() : open();
  void setIndex(int index) {
    _pageController.jumpToPage(index);
    setState(() => _index = index);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    final delta = d.primaryDelta ?? 0;
    final screen = MediaQuery.of(context).size.width;
    _ctrl.value += delta / screen;
  }

  void _onDragEnd(DragEndDetails d) {
    if (_ctrl.value > 0.5 ||
        d.primaryVelocity != null && d.primaryVelocity! > 400) {
      open();
    } else {
      close();
    }
  }

  Matrix4 _pageTransform(double t) {
    final rotation = lerpDouble(0, widget.openRotationY, t)!;
    final tx = lerpDouble(0, widget.openTranslateX, t)!;
    final scale = lerpDouble(1.0, widget.openScale, t)!;

    return Matrix4.identity()
      ..setEntry(3, 2, widget.perspective)
      ..translateByVector3(vector_math.Vector3(tx, 0, 0))
      ..rotateY(rotation)
      ..scaleByVector3(vector_math.Vector3(scale, scale, scale));
  }

  @override
  Widget build(BuildContext context) {
    final decoration =
        widget.background ??
        BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey[900]!, Colors.grey[800]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        );

    return Scaffold(
      body: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final t = _t.value;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(child: DecoratedBox(decoration: decoration)),
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  child: Transform(
                    alignment: Alignment.centerLeft,
                    transform: _pageTransform(t),
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          if (t > 0)
                            BoxShadow(
                              color: widget.pageShadowColor,
                              blurRadius: lerpDouble(0, 24, t)!,
                              spreadRadius: lerpDouble(0, 4, t)!,
                              offset: Offset(0, lerpDouble(0, 10, t)!),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          lerpDouble(0, 18, t)!,
                        ),
                        child: Stack(
                          children: [
                            if (widget.appBar != null)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: widget.appBar!,
                              ),
                            _CurrentPageWrapper(
                              topPadding:
                                  widget.appBar?.preferredSize.height ?? 0,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: widget.pages.length,
                                onPageChanged: (i) =>
                                    setState(() => _index = i),
                                itemBuilder: (context, index) =>
                                    widget.pages[index],
                              ),
                            ),
                            Positioned(
                              top: 16 + MediaQuery.of(context).padding.top,
                              left: 16,
                              child: _BurgerButton(onPressed: toggle),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                ignoring: !_isOpen,
                child: GestureDetector(
                  onTap: close,
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  child: Container(color: Colors.black.withOpacity(0.4 * t)),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: MediaQuery.of(context).size.width * 0.8,
                child: Transform.translate(
                  offset: Offset(
                    -MediaQuery.of(context).size.width * 0.8 * (1 - t),
                    0,
                  ),
                  child: Opacity(
                    opacity: t,
                    child: SafeArea(
                      child: Container(
                        color: Colors.transparent,
                        child: _DrawerMenu(
                          items: widget.menuItems,
                          selectedIndex: _index,
                          onTapItem: (i) {
                            close();
                            Future.delayed(widget.duration, () {
                              _pageController.jumpToPage(i);
                              setState(() {
                                _index = i;
                              });
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DrawerItem {
  final IconData icon;
  final String label;
  const DrawerItem({required this.icon, required this.label});
}

class _DrawerMenu extends StatefulWidget {
  final List<DrawerItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTapItem;

  const _DrawerMenu({
    required this.items,
    required this.selectedIndex,
    required this.onTapItem,
  });

  @override
  State<_DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<_DrawerMenu> {
  String username = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Text(
              AppLocalizations.of(context)!.hello(username.toUpperCase()),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: widget.items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final active = i == widget.selectedIndex;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => widget.onTapItem(i),
                  child: Container(
                    width: 160,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: active
                          ? Border.all(
                              color: const Color.fromARGB(
                                255,
                                22,
                                250,
                                1,
                              ).withOpacity(0.3),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Icon(
                          item.icon,
                          color: active
                              ? const Color.fromARGB(255, 22, 250, 1)
                              : Colors.white70,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            style: TextStyle(
                              color: active ? Colors.white : Colors.white70,
                              fontSize: 16,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          Spacer(),
          const SizedBox(height: 16),

          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              bool success = await ApiService().logout();
              if (success) {
                if (!mounted) return;
                Navigator.of(context).pushReplacementNamed('/login');
              } else {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Impossible de se déconnecter")),
                );
              }
            },
            child: Container(
              width: 160,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.red.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  const Icon(Icons.logout, color: Colors.redAccent, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.logout,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BurgerButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _BurgerButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: const Padding(
          padding: EdgeInsets.all(10.0),
          child: Icon(Icons.menu, color: Colors.white),
        ),
      ),
    );
  }
}

class _CurrentPageWrapper extends StatelessWidget {
  final Widget child;
  final double topPadding;
  const _CurrentPageWrapper({required this.child, required this.topPadding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: child,
    );
  }
}
