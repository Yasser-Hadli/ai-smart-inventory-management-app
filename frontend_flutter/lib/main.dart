import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oraimo_flutter_app/l10n/app_localizations.dart';
import 'package:oraimo_flutter_app/screens/login_screen.dart';
import 'package:oraimo_flutter_app/screens/home_screen.dart';
import 'package:oraimo_flutter_app/screens/gallery_screen.dart';
import 'package:oraimo_flutter_app/screens/camera_screen.dart';
import 'package:oraimo_flutter_app/screens/confirm_screen.dart';
import 'package:oraimo_flutter_app/screens/result_screen.dart';
import 'package:oraimo_flutter_app/screens/product_detail_screen.dart';
import 'package:oraimo_flutter_app/screens/operation_selection_screen.dart';
import 'package:oraimo_flutter_app/screens/chart_screen.dart';
import 'package:oraimo_flutter_app/screens/predict_restock_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_home_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_products_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_users_screen.dart';
import 'package:oraimo_flutter_app/screens/admin_createuser_screen.dart';
import 'package:oraimo_flutter_app/models/product.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    print('Checking auth...');
    bool isValid = await _apiService.verifyToken();
    print('Token valid: $isValid');
    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('role') ?? 'salesperson';
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin-home');
      } else {
        Navigator.pushReplacementNamed(context, '/');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('fr');

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('language') ?? 'fr';
    setState(() {
      _locale = Locale(lang);
    });
  }

  void setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', locale.languageCode);
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Détection Produit',
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.ltr, child: child!);
      },
      theme: _buildTheme(),
      initialRoute: '/auth-check',
      onGenerateRoute: (settings) {
        return _createAnimatedRoute(settings);
      },
    );
  }

  Route<dynamic> _createAnimatedRoute(RouteSettings settings) {
    WidgetBuilder builder;

    switch (settings.name) {
      case '/auth-check':
        builder = (context) => const AuthCheckScreen();
        break;
      case '/login':
        builder = (context) => const LoginScreen();
        break;
      case '/':
        final initialTabIndex = settings.arguments as int? ?? 0;
        builder = (context) => HomeScreen(
          key: ValueKey(_locale),
          initialTabIndex: initialTabIndex,
          onLocaleChange: setLocale,
          currentLocale: _locale,
        );
        break;
      case '/gallery':
        builder = (context) => const GalleryScreen();
        break;
      case '/camera':
        builder = (context) => const CameraScreen();
        break;
      case '/confirm':
        final args = settings.arguments as Map<String, dynamic>;
        final imagePath = args['imagePath'] as String;
        final source = args['source'] as String;
        builder = (context) =>
            ConfirmScreen(imagePath: imagePath, source: source);
        break;
      case '/result':
        final imagePath = settings.arguments as String;
        builder = (context) => ResultScreen(imagePath: imagePath);
        break;
      case '/operation-selection':
        final args = settings.arguments as Map<String, dynamic>;
        builder = (context) => OperationSelectionScreen(args: args);
        break;

      case '/product-detail':
        final product = settings.arguments as Product;
        builder = (context) => ProductDetailScreen(product: product);
        break;
      case '/chart':
        builder = (context) => const ChartScreen();
        break;
      case '/admin-home':
        builder = (context) => const AdminHomeScreen();
        break;
      case '/admin-products':
        builder = (context) => const AdminProductsScreen();
        break;
      case '/admin-users':
        builder = (context) => const AdminUsersScreen();
        break;
      case '/admin-createuser':
        builder = (context) => const AdminCreateUserScreen();
        break;
      default:
        builder = (context) => Scaffold(
          body: Center(child: Text('Route ${settings.name} non trouvée')),
        );
    }

    return MaterialPageRoute(builder: builder, settings: settings);
  }

  ThemeData _buildTheme() {
    return ThemeData(
      primarySwatch: Colors.grey,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w300,
          color: Colors.white,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w300,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w300,
          color: Colors.white70,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey[800]!, width: 1),
          ),
          minimumSize: const Size(double.infinity, 70),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        color: Color(0xFF1a1a1a),
      ),
    );
  }
}
