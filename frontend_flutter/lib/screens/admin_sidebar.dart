import 'package:flutter/material.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:oraimo_flutter_app/screens/admin_home_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_products_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_users_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_createuser_screen.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key});

  void _goToPage(BuildContext context, Widget page) {
    Navigator.pop(context);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  void _goToHome(BuildContext context) {
    Navigator.pop(context);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminHomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.grey[900]!,
              Colors.grey[800]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),

              ListTile(
                leading: const Icon(
                  Icons.home,
                  color: Colors.white,
                  size: 28,
                ),
                title: Text(
                  AppLocalizations.of(context)!.home,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Inter',
                  ),
                ),
                onTap: () {
                  _goToHome(context);
                },
              ),

              const SizedBox(height: 8),

              ListTile(
                leading: const Icon(
                  Icons.inventory,
                  color: Colors.white,
                  size: 28,
                ),
                title: Text(
                  AppLocalizations.of(context)!.adminProducts,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Inter',
                  ),
                ),
                onTap: () {
                  _goToPage(context, const AdminProductsScreen());
                },
              ),

              const SizedBox(height: 8),

              ListTile(
                leading: const Icon(
                  Icons.people,
                  color: Colors.white,
                  size: 28,
                ),
                title: const Text(
                  'Utilisateurs',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Inter',
                  ),
                ),
                onTap: () {
                  _goToPage(context, const AdminUsersScreen());
                },
              ),

              const SizedBox(height: 8),

              ListTile(
                leading: const Icon(
                  Icons.person_add,
                  color: Colors.white,
                  size: 28,
                ),
                title: const Text(
                  'Créer Utilisateur',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Inter',
                  ),
                ),
                onTap: () {
                  _goToPage(context, const AdminCreateUserScreen());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}