import 'package:flutter/material.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _operations = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  bool _isAdminUser(Map<String, dynamic> user) {
    final phone = (user['phone_number'] ?? '').toString();
    final role = (user['role'] ?? '').toString().toLowerCase();
    final username = (user['username'] ?? '').toString().toLowerCase();

    return role == 'admin' ||
        phone == '+212600000000' ||
        username.contains('admin');
  }

  String _getProductDisplayLabel(String value) {
    final text = value.toLowerCase();

    if (text.contains('cannon') || text.contains('accessoires')) {
      return 'Chargeur Cannon 18D';
    }

    if (text.contains('halo 2s') || text.contains('audio')) {
      return 'Écouteurs Halo 2s';
    }

    if (text.contains('halo lite') || text.contains('batterie')) {
      return 'Halo Lite OEP320';
    }

    return value;
  }

  Future<void> _fetchData() async {
    try {
      final usersDetails = await _apiService.getUsersDetails();
      final operations = await _apiService.getInventoryOperations();

      setState(() {
        _users = usersDetails;
        _operations = operations;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getUsersByOperations() {
    final userCounts = <String, int>{};

    for (final op in _operations) {
      final phone = (op['user_phone'] ?? '').toString();

      if (phone.isEmpty || phone == '+212600000000') {
        continue;
      }

      userCounts[phone] = (userCounts[phone] ?? 0) + 1;
    }

    final allUsers = _users
        .where((user) {
          return !_isAdminUser(user);
        })
        .map<Map<String, dynamic>>((user) {
          final phone = (user['phone_number'] ?? '').toString();

          return <String, dynamic>{
            'phone': phone,
            'count': userCounts[phone] ?? 0,
            'details': user,
          };
        })
        .toList();

    allUsers.sort((a, b) {
      final countA = (a['count'] as int?) ?? 0;
      final countB = (b['count'] as int?) ?? 0;

      return countB.compareTo(countA);
    });

    return allUsers;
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
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 82,
          automaticallyImplyLeading: false,
          titleSpacing: 96,
          title: const Text(
            'Classement des utilisateurs',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 24,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: _buildUsersPage(),
      ),
    );
  }

  Widget _buildUsersPage() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error: $_error',
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final rankedUsers = _getUsersByOperations();

    if (rankedUsers.isEmpty) {
      return const Center(
        child: Text(
          'Aucun vendeur trouvé',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontFamily: 'Inter',
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rankedUsers.length,
              itemBuilder: (context, index) {
                final user = rankedUsers[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: _buildUserCard(user, index),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index) {
    final details =
        (user['details'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};

    final bestProductRaw = (details['best_product'] ?? 'N/A').toString();

    final bestProduct = bestProductRaw == 'N/A'
        ? 'N/A'
        : _getProductDisplayLabel(bestProductRaw);

    final phoneNumber = (details['phone_number'] ?? 'Unknown').toString();
    final username = (details['username'] ?? 'Unknown').toString();
    final points = (details['points'] ?? 0).toString();

    final createdAt = (details['created_at'] ?? 'N/A').toString().split('T')[0];

    final lastOperationDate = (details['last_operation_date'] ?? 'N/A')
        .toString()
        .split('T')[0];

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF00A651),
                  radius: 26,
                  child: Text(
                    (index + 1).toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        phoneNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        username.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user['count']} opérations',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Points', points),
            _buildDetailRow('Créé le', createdAt),
            _buildDetailRow('Dernière opération', lastOperationDate),
            _buildDetailRow('Meilleur produit', bestProduct),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}