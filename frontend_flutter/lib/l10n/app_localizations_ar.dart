import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get addPhoto => 'أضف صورة';

  @override
  String get camera => 'كاميرا';

  @override
  String get gallery => 'معرض';

  @override
  String get alerts => 'تنبيهات';

  @override
  String get close => 'إغلاق';

  @override
  String get stock => 'المخزون';

  @override
  String get inStock => 'في المخزون';

  @override
  String get dhs => 'درهم';

  @override
  String hello(Object username) {
    return 'مرحبا،\n$username';
  }

  @override
  String get home => 'الرئيسية';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get galleryMenu => 'المعرض';

  @override
  String get inventory => 'المخزون';

  @override
  String get predictRestock => 'أوتو ستوك';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get error => 'خطأ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get predictRestockTitle => 'توقع إعادة التخزين';

  @override
  String get productsNeedingRestock => 'المنتجات التي تحتاج إلى إعادة التخزين';

  @override
  String get noPredictionData => 'لا توجد بيانات متاحة للتوقعات';

  @override
  String currentStockUnits(Object quantity) {
    return 'المخزون الحالي: $quantity وحدات';
  }

  @override
  String adjustedConsumption(Object consumption) {
    return 'الاستهلاك المعدل: $consumption وحدة/يوم';
  }

  @override
  String recommendedRestock(Object quantity) {
    return 'إعادة التخزين الموصى بها: $quantity وحدات';
  }

  @override
  String get sufficientStock => 'مخزون كافٍ - لا حاجة لأي إجراء';

  @override
  String get imminentStockOut => 'انقطاع المخزون الوشيك';

  @override
  String stockOutInDays(Object date, Object days) {
    return 'انقطاع متوقع في $date في $days أيام';
  }

  @override
  String failedToLoadPredictions(Object error) {
    return 'فشل في تحميل التوقعات: $error';
  }

  @override
  String generalError(Object error) {
    return 'خطأ عام: $error';
  }

  @override
  String get critical => 'حرج';

  @override
  String get high => 'عالي';

  @override
  String get medium => 'متوسط';

  @override
  String get low => 'منخفض';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get country => 'البلد';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get invalidCredentials => 'بيانات الاعتماد غير صحيحة';

  @override
  String get connectionError => 'خطأ في الاتصال';

  @override
  String get enterPhoneAndPassword => 'يرجى إدخال رقم الهاتف وكلمة المرور';

  @override
  String routeNotFound(Object route) {
    return 'المسار $route غير موجود';
  }

  @override
  String get galleryTitle => 'المعرض';

  @override
  String get selectPhoto => 'اختر صورة';

  @override
  String get selectPhotoFromGallery => 'اختر صورة من معرضك';

  @override
  String get cameraTitle => 'كاميرا';

  @override
  String get initializingCamera => 'تهيئة الكاميرا...';

  @override
  String get confirmTitle => 'تأكيد';

  @override
  String get confirmImage => 'تأكيد هذه الصورة؟';

  @override
  String get resultTitle => 'النتيجة';

  @override
  String get analyzing => 'تحليل جارٍ...';

  @override
  String get quantity => 'الكمية:';

  @override
  String get operationSelection => 'اختيار العملية';

  @override
  String get chooseOperation => 'اختر نوع العملية';

  @override
  String get sale => 'بيع';

  @override
  String get restock => 'إعادة تخزين';

  @override
  String get drawerMenu => 'القائمة';

  @override
  String get currentStock => 'المخزون الحالي';

  @override
  String get yourProductsInStock => 'منتجاتك في المخزون';

  @override
  String get total => 'المجموع';

  @override
  String get noProductsFound => 'لم يتم العثور على منتجات';

  @override
  String get chartPage => '1/2';

  @override
  String get moneyPage => '2/2';

  @override
  String get monthlyRevenue => '💰 الإيرادات الشهرية (درهم)';

  @override
  String get quantities => '📦 الكميات';

  @override
  String monthlyRevenueTitle(Object product) {
    return 'الإيرادات الشهرية - $product';
  }

  @override
  String quantityEvolutionTitle(Object product) {
    return 'تطور الكميات - $product';
  }

  @override
  String get noSalesRecorded => 'لم يتم تسجيل مبيعات\nلهذا المنتج';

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
  String get monthAxis => 'الشهر';

  @override
  String get revenueAxis => 'الإيرادات (درهم)';

  @override
  String revenueValue(Object value) {
    return '$value درهم';
  }

  @override
  String monthYearShort(Object month, Object year) {
    return '$month $year';
  }

  @override
  String tooltipText(Object month, Object revenue, Object year) {
    return '$month $year: $revenue درهم';
  }

  @override
  String get jan => 'يناير';

  @override
  String get feb => 'فبراير';

  @override
  String get mar => 'مارس';

  @override
  String get apr => 'أبريل';

  @override
  String get may => 'مايو';

  @override
  String get jun => 'يونيو';

  @override
  String get jul => 'يوليو';

  @override
  String get aug => 'أغسطس';

  @override
  String get sep => 'سبتمبر';

  @override
  String get oct => 'أكتوبر';

  @override
  String get nov => 'نوفمبر';

  @override
  String get dec => 'ديسمبر';

  @override
  String get pointsAbbr => 'نق';

  @override
  String get points => 'نقاط';

  @override
  String get adminProducts => 'منتجات الإدارة';

  @override
  String get adminHome => 'الصفحة الرئيسية للإدارة';

  @override
  String get productCategoryDistribution => 'توزيع فئات المنتجات';

  @override
  String get usersByOperations => 'المستخدمون حسب العمليات';
}
