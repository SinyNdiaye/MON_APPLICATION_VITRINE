import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// États d'authentification
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Contrôleur pour gérer l'authentification des utilisateurs
class AuthController extends ChangeNotifier {
  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated && _currentUser != null;

  /// Utilisateurs mock pour la démonstration
  final List<User> _mockUsers = [
    User(
      id: '1',
      firstName: 'Admin',
      lastName: 'User',
      email: 'admin@startup-vitrine.com',
      phone: '+33 1 23 45 67 89',
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      role: UserRole.admin,
    ),
    User(
      id: '2',
      firstName: 'John',
      lastName: 'Doe',
      email: 'john.doe@example.com',
      phone: '+33 6 12 34 56 78',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      role: UserRole.client,
    ),
    User(
      id: '3',
      firstName: 'Jane',
      lastName: 'Smith',
      email: 'jane.smith@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      role: UserRole.client,
    ),
  ];

  /// Mots de passe mock (en production, utiliser un système sécurisé)
  final Map<String, String> _mockPasswords = {
    'admin@startup-vitrine.com': 'admin123',
    'john.doe@example.com': 'password123',
    'jane.smith@example.com': 'password123',
  };

  /// Connexion d'un utilisateur
  Future<bool> login(UserLogin loginData) async {
    try {
      _setLoading(true);
      _clearError();

      // Validation des données
      final errors = loginData.validate();
      if (errors.isNotEmpty) {
        _setError(errors.first);
        return false;
      }

      // Simulation d'un délai réseau
      await Future.delayed(const Duration(seconds: 1));

      // Vérification des identifiants
      final user = _mockUsers.firstWhere(
        (user) => user.email.toLowerCase() == loginData.email.toLowerCase(),
        orElse: () => throw Exception('Utilisateur non trouvé'),
      );

      final expectedPassword = _mockPasswords[user.email];
      if (expectedPassword != loginData.password) {
        throw Exception('Mot de passe incorrect');
      }

      // Connexion réussie
      _currentUser = user.copyWith(
        lastLoginAt: DateTime.now(),
      );
      _setState(AuthState.authenticated);
      
      if (kDebugMode) {
        print('Connexion réussie pour: ${user.email}');
      }
      
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Inscription d'un nouvel utilisateur
  Future<bool> register(UserRegistration registrationData) async {
    try {
      _setLoading(true);
      _clearError();

      // Validation des données
      final errors = registrationData.validate();
      if (errors.isNotEmpty) {
        _setError(errors.first);
        return false;
      }

      // Vérification que l'email n'existe pas déjà
      final existingUser = _mockUsers.where(
        (user) => user.email.toLowerCase() == registrationData.email.toLowerCase(),
      );
      
      if (existingUser.isNotEmpty) {
        _setError('Un compte avec cet email existe déjà');
        return false;
      }

      // Simulation d'un délai réseau
      await Future.delayed(const Duration(seconds: 2));

      // Création du nouvel utilisateur
      final newUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        firstName: registrationData.firstName,
        lastName: registrationData.lastName,
        email: registrationData.email,
        phone: registrationData.phone,
        createdAt: DateTime.now(),
        role: UserRole.client,
      );

      // Ajout aux données mock
      _mockUsers.add(newUser);
      _mockPasswords[newUser.email] = registrationData.password;

      // Connexion automatique après inscription
      _currentUser = newUser;
      _setState(AuthState.authenticated);
      
      if (kDebugMode) {
        print('Inscription réussie pour: ${newUser.email}');
      }
      
      return true;
    } catch (e) {
      _setError('Erreur lors de l\'inscription: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Déconnexion de l'utilisateur
  Future<void> logout() async {
    try {
      _setLoading(true);
      
      // Simulation d'un délai
      await Future.delayed(const Duration(milliseconds: 500));
      
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      
      if (kDebugMode) {
        print('Déconnexion réussie');
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Vérification de la session (au démarrage de l'app)
  Future<void> checkAuthStatus() async {
    try {
      _setLoading(true);
      
      // Simulation de vérification de token/session
      await Future.delayed(const Duration(seconds: 1));
      
      // En production, vérifier le token stocké localement
      // Pour la démo, on considère que l'utilisateur n'est pas connecté
      _setState(AuthState.unauthenticated);
    } finally {
      _setLoading(false);
    }
  }

  /// Réinitialisation du mot de passe
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _clearError();

      if (email.trim().isEmpty) {
        _setError('L\'email est requis');
        return false;
      }

      // Vérification que l'email existe
      final userExists = _mockUsers.any(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
      );

      if (!userExists) {
        _setError('Aucun compte associé à cet email');
        return false;
      }

      // Simulation d'envoi d'email
      await Future.delayed(const Duration(seconds: 1));
      
      if (kDebugMode) {
        print('Email de réinitialisation envoyé à: $email');
      }
      
      return true;
    } catch (e) {
      _setError('Erreur lors de la réinitialisation: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Mise à jour du profil utilisateur
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    if (_currentUser == null) {
      _setError('Aucun utilisateur connecté');
      return false;
    }

    try {
      _setLoading(true);
      _clearError();

      // Simulation d'un délai réseau
      await Future.delayed(const Duration(seconds: 1));

      // Mise à jour des données
      _currentUser = _currentUser!.copyWith(
        firstName: firstName ?? _currentUser!.firstName,
        lastName: lastName ?? _currentUser!.lastName,
        phone: phone ?? _currentUser!.phone,
      );

      // Mise à jour dans la liste mock
      final index = _mockUsers.indexWhere((user) => user.id == _currentUser!.id);
      if (index != -1) {
        _mockUsers[index] = _currentUser!;
      }

      notifyListeners();
      
      if (kDebugMode) {
        print('Profil mis à jour pour: ${_currentUser!.email}');
      }
      
      return true;
    } catch (e) {
      _setError('Erreur lors de la mise à jour: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Méthodes privées pour gérer l'état
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(AuthState.error);
  }

  void _clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _setState(_currentUser != null ? AuthState.authenticated : AuthState.unauthenticated);
    }
  }

  /// Nettoyage des erreurs manuellement
  void clearError() {
    _clearError();
  }

  /// Récupération des utilisateurs mock (pour debug)
  List<User> getMockUsers() => List.unmodifiable(_mockUsers);
}