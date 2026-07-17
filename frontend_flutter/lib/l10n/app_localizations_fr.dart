import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get camera => 'Caméra';

  @override
  String get gallery => 'Galerie';

  @override
  String get alerts => 'Alertes';

  @override
  String get close => 'Fermer';

  @override
  String get stock => 'Stock';

  @override
  String get inStock => 'en stock';

  @override
  String get dhs => 'dhs';

  @override
  String hello(Object username) {
    return 'Bonjour,\n$username';
  }

  @override
  String get home => 'Accueil';

  @override
  String get statistics => 'Statistiques';

  @override
  String get galleryMenu => 'Galerie';

  @override
  String get inventory => 'Inventaire';

  @override
  String get predictRestock => 'AutoStock';

  @override
  String get logout => 'Déconnexion';

  @override
  String get error => 'Erreur';

  @override
  String get retry => 'Réessayer';

  @override
  String get predictRestockTitle => 'Prédiction de Réassort';

  @override
  String get productsNeedingRestock => 'Produits nécessitant un réassort';

  @override
  String get noPredictionData =>
      'Aucune donnée disponible pour les prédictions';

  @override
  String currentStockUnits(Object quantity) {
    return 'Stock actuel: $quantity unités';
  }

  @override
  String adjustedConsumption(Object consumption) {
    return 'Consommation ajustée: $consumption unités/jour';
  }

  @override
  String recommendedRestock(Object quantity) {
    return 'Réassort recommandé: $quantity unités';
  }

  @override
  String get sufficientStock => 'Stock suffisant - Aucune action requise';

  @override
  String get imminentStockOut => 'RUPTURE DE STOCK IMMINENTE';

  @override
  String stockOutInDays(Object date, Object days) {
    return 'Rupture prévue le $date dans $days jours';
  }

  @override
  String failedToLoadPredictions(Object error) {
    return 'Impossible de charger les prédictions: $error';
  }

  @override
  String generalError(Object error) {
    return 'Erreur générale: $error';
  }

  @override
  String get critical => 'Critique';

  @override
  String get high => 'Élevé';

  @override
  String get medium => 'Moyen';

  @override
  String get low => 'Faible';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get country => 'Pays';

  @override
  String get phoneNumber => 'Numéro';

  @override
  String get password => 'Mot de passe';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get invalidCredentials => 'Identifiants incorrects';

  @override
  String get connectionError => 'Erreur de connexion';

  @override
  String get enterPhoneAndPassword =>
      'Veuillez saisir un numéro de téléphone et un mot de passe';

  @override
  String routeNotFound(Object route) {
    return 'Route $route non trouvée';
  }

  @override
  String get galleryTitle => 'Galerie';

  @override
  String get selectPhoto => 'Sélectionner une photo';

  @override
  String get selectPhotoFromGallery =>
      'Sélectionnez une photo depuis votre galerie';

  @override
  String get cameraTitle => 'Caméra';

  @override
  String get initializingCamera => 'Initialisation de la caméra...';

  @override
  String get confirmTitle => 'Confirmer';

  @override
  String get confirmImage => 'Confirmer cette image ?';

  @override
  String get resultTitle => 'Résultat';

  @override
  String get analyzing => 'Analyse en cours...';

  @override
  String get quantity => 'Quantité:';

  @override
  String get operationSelection => 'Sélection d\'Opération';

  @override
  String get chooseOperation => 'Choisir le type d\'opération';

  @override
  String get sale => 'Vente';

  @override
  String get restock => 'Restock';

  @override
  String get drawerMenu => 'Menu';

  @override
  String get currentStock => 'Stock Actuel';

  @override
  String get yourProductsInStock => 'Vos produits en stock';

  @override
  String get total => 'Total';

  @override
  String get noProductsFound => 'Aucun produit trouvé';

  @override
  String get chartPage => '1/2';

  @override
  String get moneyPage => '2/2';

  @override
  String get monthlyRevenue => '💰 Revenus Mensuels (DHS)';

  @override
  String get quantities => '📦 Quantités';

  @override
  String monthlyRevenueTitle(Object product) {
    return 'Revenus mensuels - $product';
  }

  @override
  String quantityEvolutionTitle(Object product) {
    return 'Évolution des quantités - $product';
  }

  @override
  String get noSalesRecorded => 'Aucune vente enregistrée\npour ce produit';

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
  String get monthAxis => 'Mois';

  @override
  String get revenueAxis => 'Revenus (DHS)';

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
  String get feb => 'Fév';

  @override
  String get mar => 'Mar';

  @override
  String get apr => 'Avr';

  @override
  String get may => 'Mai';

  @override
  String get jun => 'Jun';

  @override
  String get jul => 'Jul';

  @override
  String get aug => 'Aoû';

  @override
  String get sep => 'Sep';

  @override
  String get oct => 'Oct';

  @override
  String get nov => 'Nov';

  @override
  String get dec => 'Déc';

  @override
  String get pointsAbbr => 'pts';

  @override
  String get points => 'Points';

  @override
  String get adminProducts => 'Produits Admin';

  @override
  String get adminHome => 'Accueil Admin';

  @override
  String get productCategoryDistribution =>
      'Distribution des Catégories de Produits';

  @override
  String get usersByOperations => 'Utilisateurs par Opérations';
}
