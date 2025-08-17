import 'package:flutter/foundation.dart';
import '../models/service.dart';
import '../models/testimonial.dart';

/// États pour le contrôleur de la page d'accueil
enum HomeState {
  initial,
  loading,
  loaded,
  error,
}

/// Contrôleur pour gérer les données et la logique de la page d'accueil
class HomeController extends ChangeNotifier {
  HomeState _state = HomeState.initial;
  List<Service> _featuredServices = [];
  List<Testimonial> _testimonials = [];
  String? _errorMessage;
  bool _isLoading = false;
  int _currentTestimonialIndex = 0;

  // Getters
  HomeState get state => _state;
  List<Service> get featuredServices => _featuredServices;
  List<Testimonial> get testimonials => _testimonials;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  int get currentTestimonialIndex => _currentTestimonialIndex;
  bool get hasTestimonials => _testimonials.isNotEmpty;

  /// Statistiques de la startup
  final Map<String, dynamic> _stats = {
    'projectsCompleted': 150,
    'clientSatisfaction': 98,
    'yearsExperience': 5,
    'responseTime': 24,
  };

  Map<String, dynamic> get stats => _stats;

  /// Initialisation des données de la page d'accueil
  Future<void> initialize() async {
    try {
      _setLoading(true);
      _clearError();

      // Simulation d'un délai de chargement
      await Future.delayed(const Duration(milliseconds: 800));

      // Chargement des services populaires
      await _loadFeaturedServices();

      // Chargement des témoignages
      await _loadTestimonials();

      _setState(HomeState.loaded);
      
      if (kDebugMode) {
        print('Données de la page d\'accueil chargées avec succès');
      }
    } catch (e) {
      _setError('Erreur lors du chargement des données: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Chargement des services mis en avant
  Future<void> _loadFeaturedServices() async {
    try {
      // Récupération des services populaires depuis les données mock
      _featuredServices = MockServices.getPopularServices();
      
      // Si pas assez de services populaires, on complète avec d'autres
      if (_featuredServices.isEmpty || _featuredServices.length < 4) {
        final allServices = MockServices.getAllServices();
        
        // Si aucun service n'est marqué comme populaire, on utilise tous les services
        if (_featuredServices.isEmpty) {
          _featuredServices = allServices.take(4).toList();
        } else {
          // Sinon on complète avec d'autres services
          final additionalServices = allServices
              .where((service) => !_featuredServices.contains(service))
              .take(4 - _featuredServices.length)
              .toList();
          _featuredServices.addAll(additionalServices);
        }
      }
      
      // Limitation à 4 services pour l'affichage
      if (_featuredServices.length > 4) {
        _featuredServices = _featuredServices.take(4).toList();
      }
      
      if (kDebugMode) {
        print('${_featuredServices.length} services mis en avant chargés');
        for (var service in _featuredServices) {
          print('Service: ${service.title}, Populaire: ${service.isPopular}');
        }
      }
    } catch (e) {
      throw Exception('Erreur lors du chargement des services: $e');
    }
  }

  /// Chargement des témoignages
  Future<void> _loadTestimonials() async {
    try {
      // Récupération des témoignages les mieux notés
      _testimonials = MockTestimonials.getTopRatedTestimonials(limit: 6);
      
      if (kDebugMode) {
        print('${_testimonials.length} témoignages chargés');
      }
    } catch (e) {
      throw Exception('Erreur lors du chargement des témoignages: $e');
    }
  }

  /// Navigation vers le témoignage suivant
  void nextTestimonial() {
    if (_testimonials.isNotEmpty) {
      _currentTestimonialIndex = (_currentTestimonialIndex + 1) % _testimonials.length;
      notifyListeners();
    }
  }

  /// Navigation vers le témoignage précédent
  void previousTestimonial() {
    if (_testimonials.isNotEmpty) {
      _currentTestimonialIndex = 
          (_currentTestimonialIndex - 1 + _testimonials.length) % _testimonials.length;
      notifyListeners();
    }
  }

  /// Aller à un témoignage spécifique
  void goToTestimonial(int index) {
    if (index >= 0 && index < _testimonials.length) {
      _currentTestimonialIndex = index;
      notifyListeners();
    }
  }

  /// Actualisation des données
  Future<void> refresh() async {
    await initialize();
  }

  /// Récupération d'un service par ID
  Service? getServiceById(String id) {
    try {
      return _featuredServices.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Récupération du témoignage actuel
  Testimonial? get currentTestimonial {
    if (_testimonials.isEmpty || _currentTestimonialIndex >= _testimonials.length) {
      return null;
    }
    return _testimonials[_currentTestimonialIndex];
  }

  /// Calcul de la note moyenne des témoignages
  double get averageRating {
    if (_testimonials.isEmpty) return 0.0;
    final sum = _testimonials.fold<double>(0.0, (sum, testimonial) => sum + testimonial.rating);
    return sum / _testimonials.length;
  }

  /// Nombre total de clients satisfaits (basé sur les témoignages)
  int get totalSatisfiedClients {
    return _testimonials.where((testimonial) => testimonial.rating >= 4.0).length;
  }

  /// Récupération des services par catégorie pour l'aperçu
  Map<ServiceCategory, List<Service>> getServicesByCategory() {
    final Map<ServiceCategory, List<Service>> categorizedServices = {};
    
    for (final service in _featuredServices) {
      if (!categorizedServices.containsKey(service.category)) {
        categorizedServices[service.category] = [];
      }
      categorizedServices[service.category]!.add(service);
    }
    
    return categorizedServices;
  }

  /// Vérification si des données sont disponibles
  bool get hasData => _featuredServices.isNotEmpty || _testimonials.isNotEmpty;

  /// Méthodes privées pour gérer l'état
  void _setState(HomeState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(HomeState.error);
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Nettoyage des erreurs manuellement
  void clearError() {
    _clearError();
    if (_state == HomeState.error) {
      _setState(hasData ? HomeState.loaded : HomeState.initial);
    }
  }

  /// Données pour la section "À propos" (teaser)
  Map<String, dynamic> get aboutTeaser => {
    'title': 'Qui sommes-nous ?',
    'description': 'Une équipe passionnée de développeurs, designers et consultants '
                  'dédiée à transformer vos idées en solutions digitales innovantes. '
                  'Nous combinons expertise technique et créativité pour donner vie '
                  'à vos projets les plus ambitieux.',
    'highlights': [
      'Expertise technique avancée',
      'Approche centrée utilisateur',
      'Solutions sur mesure',
      'Support continu',
    ],
  };

  /// Données pour la section héro
  Map<String, dynamic> get heroData => {
    'title': 'Créons l\'avenir de votre business',
    'subtitle': 'Transformez vos idées en expériences digitales exceptionnelles '
               'avec notre équipe d\'experts passionnés.',
    'primaryCTA': 'Commencer maintenant',
    'secondaryCTA': 'Découvrir nos services',
    'features': [
      'Solutions sur mesure',
      'Équipe experte',
      'Support 24/7',
      'Résultats garantis',
    ],
  };
}