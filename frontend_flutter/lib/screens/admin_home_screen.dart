import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';
import 'package:oraimo_flutter_app/models/product.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:oraimo_flutter_app/screens/sidebar.dart';
import 'package:oraimo_flutter_app/screens/admin_products_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_users_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_createuser_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final GlobalKey<SidebarState> _sidebarKey = GlobalKey();
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _operations = [];
  List<Product> _products = [];
  List<Map<String, dynamic>> _users = [];

  bool _isLoading = true;
  String? _error;

  int _totalProducts = 0;
  int _totalQuantity = 0;
  double _totalValue = 0.0;
  int _totalCategories = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  String _getProductDisplayLabel(Product product) {
    final name = product.name.toLowerCase();

    if (name.contains('cannon')) {
      return 'Chargeur Cannon 18D';
    }

    if (name.contains('halo 2s')) {
      return 'Écouteurs Halo 2s';
    }

    if (name.contains('halo lite')) {
      return 'Halo Lite OEP320';
    }

    if (product.description.isNotEmpty) {
      return product.description;
    }

    return product.name;
  }

  bool _isAdminUser(Map<String, dynamic> user) {
    final phone = (user['phone_number'] ?? '').toString();
    final role = (user['role'] ?? '').toString().toLowerCase();
    final username = (user['username'] ?? '').toString().toLowerCase();

    return role == 'admin' ||
        phone == '+212600000000' ||
        username.contains('admin');
  }

  Future<void> _fetchData() async {
    try {
      final operations = await _apiService.getInventoryOperations();
      final productMaps = await _apiService.getProducts();
      final users = await _apiService.getUsers();

      final products = productMaps.map((map) => Product.fromJson(map)).toList();

      final totalProducts = products.length;
      final totalQuantity = products.fold(0, (sum, p) => sum + p.quantity);
      final totalValue = products.fold(
        0.0,
        (sum, p) => sum + (p.quantity * p.price),
      );

      final totalCategories =
          products.map((p) => _getProductDisplayLabel(p)).toSet().length;

      setState(() {
        _operations = operations;
        _products = products;
        _users = users;
        _totalProducts = totalProducts;
        _totalQuantity = totalQuantity;
        _totalValue = totalValue;
        _totalCategories = totalCategories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      DrawerItem(icon: Icons.home, label: AppLocalizations.of(context)!.home),
      DrawerItem(
        icon: Icons.inventory,
        label: AppLocalizations.of(context)!.adminProducts,
      ),
      const DrawerItem(icon: Icons.people, label: 'Utilisateurs'),
      const DrawerItem(icon: Icons.person_add, label: 'Créer Utilisateur'),
    ];

    final pages = [
      _buildHomePage(),
      const AdminProductsScreen(),
      const AdminUsersScreen(),
      const AdminCreateUserScreen(),
    ];

    return Sidebar(
      key: _sidebarKey,
      pages: pages,
      menuItems: menuItems,
      initialIndex: 0,
      background: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black, Colors.grey[900]!, Colors.grey[800]!],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final productQuantities = <String, int>{};

    for (final product in _products) {
      final label = _getProductDisplayLabel(product);
      productQuantities[label] = (productQuantities[label] ?? 0) + product.quantity;
    }

    final total = productQuantities.values.fold(0, (sum, qty) => sum + qty);

    if (total <= 0) {
      return [
        PieChartSectionData(
          value: 1,
          title: 'Aucun stock',
          color: const Color(0xFF00A651),
          radius: 89,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ];
    }

    final colors = [
      const Color(0xFF00A651),
      const Color(0xFF6EDC00),
      const Color(0xFF32CD32),
      const Color(0xFF228B22),
      const Color(0xFF008000),
      const Color(0xFF006400),
    ];

    return productQuantities.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      final index = productQuantities.keys.toList().indexOf(entry.key);

      return PieChartSectionData(
        value: entry.value.toDouble(),
        title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
        color: colors[index % colors.length],
        radius: 89,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Map<String, dynamic>> _getUsersByOperations() {
    final userCounts = <String, int>{};

    for (final op in _operations) {
      final phone = (op['user_phone'] ?? '').toString();
      if (phone.isEmpty || phone == '+212600000000') continue;

      userCounts[phone] = (userCounts[phone] ?? 0) + 1;
    }

    final allUsers = _users.where((user) {
      return !_isAdminUser(user);
    }).map((user) {
      final phone = (user['phone_number'] ?? '').toString();

      return {
        'phone': phone,
        'username': user['username'] ?? 'Unknown',
        'count': userCounts[phone] ?? 0,
      };
    }).toList();

    allUsers.sort((a, b) => b['count'].compareTo(a['count']));

    return allUsers;
  }

  Widget _buildHomePage() {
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
      );
    }

    return SizedBox.expand(
      child: PageView.builder(
        itemCount: 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildPieCard();
          } else {
            return _buildUsersCard();
          }
        },
      ),
    );
  }

  Widget _buildPieCard() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24, top: 130),
      child: Card(
        elevation: 20,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!
                            .productCategoryDistribution,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminProductsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: _buildPieChartSections(),
                      centerSpaceRadius: 30,
                      sectionsSpace: 3,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Top Products',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 12),

                Column(
                  children: _products.take(3).map((product) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: _buildProductCard(product),
                    );
                  }).toList(),
                ),

                if (_products.length > 3)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    child: Text(
                      '+ ${_products.length - 3} more products',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUsersCard() {
    final users = _getUsersByOperations();

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24, top: 130),
      child: Card(
        elevation: 20,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Classement des utilisateurs',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminUsersScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                if (users.isEmpty)
                  const Text(
                    'Aucun vendeur trouvé',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  )
                else
                  Column(
                    children: users.take(3).toList().asMap().entries.map(
                      (entry) {
                        final index = entry.key;
                        final user = entry.value;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: _buildUserCard(user, index),
                        );
                      },
                    ).toList(),
                  ),

                if (users.length > 3)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    child: Text(
                      '+ ${users.length - 3} more users',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      height: 105,
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00A651), Color(0xFF6EDC00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/unknown_product.png',
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Quantity: ${product.quantity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total: ${(product.quantity * product.price).toStringAsFixed(2)} DHS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              constraints: const BoxConstraints(maxWidth: 125),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _getProductDisplayLabel(product),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index) {
    return Container(
      height: 105,
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF00A651),
              radius: 25,
              child: Text(
                (index + 1).toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    user['phone'] ?? 'Unknown',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (user['username'] ?? 'Unknown').toString().toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user['count']} operations',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}