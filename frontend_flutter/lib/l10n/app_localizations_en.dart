import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get alerts => 'Alerts';

  @override
  String get close => 'Close';

  @override
  String get stock => 'Stock';

  @override
  String get inStock => 'in stock';

  @override
  String get dhs => 'dhs';

  @override
  String hello(Object username) {
    return 'Hello,\n$username';
  }

  @override
  String get home => 'Home';

  @override
  String get statistics => 'Statistics';

  @override
  String get galleryMenu => 'Gallery';

  @override
  String get inventory => 'Inventory';

  @override
  String get predictRestock => 'AutoStock';

  @override
  String get logout => 'Logout';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get predictRestockTitle => 'Predict Restock';

  @override
  String get productsNeedingRestock => 'Products needing restock';

  @override
  String get noPredictionData => 'No data available for predictions';

  @override
  String currentStockUnits(Object quantity) {
    return 'Current stock: $quantity units';
  }

  @override
  String adjustedConsumption(Object consumption) {
    return 'Adjusted consumption: $consumption units/day';
  }

  @override
  String recommendedRestock(Object quantity) {
    return 'Recommended restock: $quantity units';
  }

  @override
  String get sufficientStock => 'Sufficient stock - No action required';

  @override
  String get imminentStockOut => 'IMMINENT STOCK OUT';

  @override
  String stockOutInDays(Object date, Object days) {
    return 'Stock out expected on $date in $days days';
  }

  @override
  String failedToLoadPredictions(Object error) {
    return 'Failed to load predictions: $error';
  }

  @override
  String generalError(Object error) {
    return 'General error: $error';
  }

  @override
  String get critical => 'Critical';

  @override
  String get high => 'High';

  @override
  String get medium => 'Medium';

  @override
  String get low => 'Low';

  @override
  String get loginTitle => 'Login';

  @override
  String get country => 'Country';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get connectionError => 'Connection error';

  @override
  String get enterPhoneAndPassword =>
      'Please enter a phone number and password';

  @override
  String routeNotFound(Object route) {
    return 'Route $route not found';
  }

  @override
  String get galleryTitle => 'Gallery';

  @override
  String get selectPhoto => 'Select a photo';

  @override
  String get selectPhotoFromGallery => 'Select a photo from your gallery';

  @override
  String get cameraTitle => 'Camera';

  @override
  String get initializingCamera => 'Initializing camera...';

  @override
  String get confirmTitle => 'Confirm';

  @override
  String get confirmImage => 'Confirm this image?';

  @override
  String get resultTitle => 'Result';

  @override
  String get analyzing => 'Analyzing...';

  @override
  String get quantity => 'Quantity:';

  @override
  String get operationSelection => 'Operation Selection';

  @override
  String get chooseOperation => 'Choose the operation';

  @override
  String get sale => 'Sale';

  @override
  String get restock => 'Restock';

  @override
  String get drawerMenu => 'Menu';

  @override
  String get currentStock => 'Current Stock';

  @override
  String get yourProductsInStock => 'Your products in stock';

  @override
  String get total => 'Total';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get chartPage => '1/2';

  @override
  String get moneyPage => '2/2';

  @override
  String get monthlyRevenue => '💰 Monthly Revenue (DHS)';

  @override
  String get quantities => '📦 Quantities';

  @override
  String monthlyRevenueTitle(Object product) {
    return 'Monthly Revenue - $product';
  }

  @override
  String quantityEvolutionTitle(Object product) {
    return 'Quantity Evolution - $product';
  }

  @override
  String get noSalesRecorded => 'No sales recorded\nfor this product';

  @override
  String dayMonth(Object day, Object month) {
    return '$day/$month';
  }

  @override
  String euro(Object value) {
    return '$value€';
  }

  @override
  String quantityValue(Object value) {
    return '$value';
  }

  @override
  String get monthAxis => 'Month';

  @override
  String get revenueAxis => 'Revenue (DHS)';

  @override
  String revenueValue(Object value) {
    return '$value DHS';
  }

  @override
  String monthYearShort(Object month, Object year) {
    return '$month $year';
  }

  @override
  String tooltipText(Object month, Object revenue, Object year) {
    return '$month $year: $revenue DHS';
  }

  @override
  String get jan => 'Jan';

  @override
  String get feb => 'Feb';

  @override
  String get mar => 'Mar';

  @override
  String get apr => 'Apr';

  @override
  String get may => 'May';

  @override
  String get jun => 'Jun';

  @override
  String get jul => 'Jul';

  @override
  String get aug => 'Aug';

  @override
  String get sep => 'Sep';

  @override
  String get oct => 'Oct';

  @override
  String get nov => 'Nov';

  @override
  String get dec => 'Dec';

  @override
  String get pointsAbbr => 'pts';

  @override
  String get points => 'Points';

  @override
  String get adminProducts => 'Admin Products';

  @override
  String get adminHome => 'Admin Home';

  @override
  String get productCategoryDistribution => 'Product Category Distribution';

  @override
  String get usersByOperations => 'Users by Operations';
}
