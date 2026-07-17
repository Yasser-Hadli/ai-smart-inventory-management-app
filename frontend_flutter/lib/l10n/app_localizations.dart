import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get inStock;

  /// No description provided for @dhs.
  ///
  /// In en, this message translates to:
  /// **'dhs'**
  String get dhs;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n{username}'**
  String hello(Object username);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @galleryMenu.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryMenu;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @predictRestock.
  ///
  /// In en, this message translates to:
  /// **'AutoStock'**
  String get predictRestock;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @predictRestockTitle.
  ///
  /// In en, this message translates to:
  /// **'Predict Restock'**
  String get predictRestockTitle;

  /// No description provided for @productsNeedingRestock.
  ///
  /// In en, this message translates to:
  /// **'Products needing restock'**
  String get productsNeedingRestock;

  /// No description provided for @noPredictionData.
  ///
  /// In en, this message translates to:
  /// **'No data available for predictions'**
  String get noPredictionData;

  /// No description provided for @currentStockUnits.
  ///
  /// In en, this message translates to:
  /// **'Current stock: {quantity} units'**
  String currentStockUnits(Object quantity);

  /// No description provided for @adjustedConsumption.
  ///
  /// In en, this message translates to:
  /// **'Adjusted consumption: {consumption} units/day'**
  String adjustedConsumption(Object consumption);

  /// No description provided for @recommendedRestock.
  ///
  /// In en, this message translates to:
  /// **'Recommended restock: {quantity} units'**
  String recommendedRestock(Object quantity);

  /// No description provided for @sufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Sufficient stock - No action required'**
  String get sufficientStock;

  /// No description provided for @imminentStockOut.
  ///
  /// In en, this message translates to:
  /// **'IMMINENT STOCK OUT'**
  String get imminentStockOut;

  /// No description provided for @stockOutInDays.
  ///
  /// In en, this message translates to:
  /// **'Stock out expected on {date} in {days} days'**
  String stockOutInDays(Object date, Object days);

  /// No description provided for @failedToLoadPredictions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load predictions: {error}'**
  String failedToLoadPredictions(Object error);

  /// No description provided for @generalError.
  ///
  /// In en, this message translates to:
  /// **'General error: {error}'**
  String generalError(Object error);

  /// No description provided for @critical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get connectionError;

  /// No description provided for @enterPhoneAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number and password'**
  String get enterPhoneAndPassword;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Route {route} not found'**
  String routeNotFound(Object route);

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryTitle;

  /// No description provided for @selectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select a photo'**
  String get selectPhoto;

  /// No description provided for @selectPhotoFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select a photo from your gallery'**
  String get selectPhotoFromGallery;

  /// No description provided for @cameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraTitle;

  /// No description provided for @initializingCamera.
  ///
  /// In en, this message translates to:
  /// **'Initializing camera...'**
  String get initializingCamera;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmTitle;

  /// No description provided for @confirmImage.
  ///
  /// In en, this message translates to:
  /// **'Confirm this image?'**
  String get confirmImage;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultTitle;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzing;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity:'**
  String get quantity;

  /// No description provided for @operationSelection.
  ///
  /// In en, this message translates to:
  /// **'Operation Selection'**
  String get operationSelection;

  /// No description provided for @chooseOperation.
  ///
  /// In en, this message translates to:
  /// **'Choose the operation'**
  String get chooseOperation;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @restock.
  ///
  /// In en, this message translates to:
  /// **'Restock'**
  String get restock;

  /// No description provided for @drawerMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get drawerMenu;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get currentStock;

  /// No description provided for @yourProductsInStock.
  ///
  /// In en, this message translates to:
  /// **'Your products in stock'**
  String get yourProductsInStock;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @chartPage.
  ///
  /// In en, this message translates to:
  /// **'1/2'**
  String get chartPage;

  /// No description provided for @moneyPage.
  ///
  /// In en, this message translates to:
  /// **'2/2'**
  String get moneyPage;

  /// No description provided for @monthlyRevenue.
  ///
  /// In en, this message translates to:
  /// **'💰 Monthly Revenue (DHS)'**
  String get monthlyRevenue;

  /// No description provided for @quantities.
  ///
  /// In en, this message translates to:
  /// **'📦 Quantities'**
  String get quantities;

  /// No description provided for @monthlyRevenueTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Revenue - {product}'**
  String monthlyRevenueTitle(Object product);

  /// No description provided for @quantityEvolutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quantity Evolution - {product}'**
  String quantityEvolutionTitle(Object product);

  /// No description provided for @noSalesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded\nfor this product'**
  String get noSalesRecorded;

  /// No description provided for @dayMonth.
  ///
  /// In en, this message translates to:
  /// **'{day}/{month}'**
  String dayMonth(Object day, Object month);

  /// No description provided for @euro.
  ///
  /// In en, this message translates to:
  /// **'{value}€'**
  String euro(Object value);

  /// No description provided for @quantityValue.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String quantityValue(Object value);

  /// No description provided for @monthAxis.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthAxis;

  /// No description provided for @revenueAxis.
  ///
  /// In en, this message translates to:
  /// **'Revenue (DHS)'**
  String get revenueAxis;

  /// No description provided for @revenueValue.
  ///
  /// In en, this message translates to:
  /// **'{value} DHS'**
  String revenueValue(Object value);

  /// No description provided for @monthYearShort.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String monthYearShort(Object month, Object year);

  /// No description provided for @tooltipText.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}: {revenue} DHS'**
  String tooltipText(Object month, Object revenue, Object year);

  /// No description provided for @jan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get jan;

  /// No description provided for @feb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get feb;

  /// No description provided for @mar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get mar;

  /// No description provided for @apr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get apr;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @jun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get jun;

  /// No description provided for @jul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get jul;

  /// No description provided for @aug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get aug;

  /// No description provided for @sep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get sep;

  /// No description provided for @oct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get oct;

  /// No description provided for @nov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get nov;

  /// No description provided for @dec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get dec;

  /// No description provided for @pointsAbbr.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pointsAbbr;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @adminProducts.
  ///
  /// In en, this message translates to:
  /// **'Admin Products'**
  String get adminProducts;

  /// No description provided for @adminHome.
  ///
  /// In en, this message translates to:
  /// **'Admin Home'**
  String get adminHome;

  /// No description provided for @productCategoryDistribution.
  ///
  /// In en, this message translates to:
  /// **'Product Category Distribution'**
  String get productCategoryDistribution;

  /// No description provided for @usersByOperations.
  ///
  /// In en, this message translates to:
  /// **'Users by Operations'**
  String get usersByOperations;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
