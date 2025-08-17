import 'package:flutter/foundation.dart';

/// États pour le contrôleur de contact
enum ContactState {
  initial,
  loading,
  success,
  error,
}

/// Modèle pour les données de contact
class ContactFormData {
  final String name;
  final String email;
  final String phone;
  final String company;
  final String subject;
  final String message;
  final ContactType type;

  const ContactFormData({
    required this.name,
    required this.email,
    this.phone = '',
    this.company = '',
    required this.subject,
    required this.message,
    this.type = ContactType.general,
  });

  /// Validation des données du formulaire
  List<String> validate() {
    final errors = <String>[];

    if (name.trim().isEmpty) {
      errors.add('Le nom est requis');
    }

    if (email.trim().isEmpty) {
      errors.add('L\'email est requis');
    } else if (!_isValidEmail(email)) {
      errors.add('L\'email n\'est pas valide');
    }

    if (subject.trim().isEmpty) {
      errors.add('Le sujet est requis');
    }

    if (message.trim().isEmpty) {
      errors.add('Le message est requis');
    } else if (message.trim().length < 10) {
      errors.add('Le message doit contenir au moins 10 caractères');
    }

    if (phone.isNotEmpty && !_isValidPhone(phone)) {
      errors.add('Le numéro de téléphone n\'est pas valide');
    }

    return errors;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    return RegExp(r'^[\+]?[0-9\s\-\(\)]{10,15}$').hasMatch(phone);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'subject': subject,
      'message': message,
      'type': type.name,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}

/// Types de demandes de contact
enum ContactType {
  general('Demande générale'),
  quote('Demande de devis'),
  support('Support technique'),
  partnership('Partenariat'),
  career('Carrière');

  const ContactType(this.displayName);
  final String displayName;
}

/// Contrôleur pour gérer la page de contact
class ContactController extends ChangeNotifier {
  ContactState _state = ContactState.initial;
  String? _errorMessage;
  String? _successMessage;
  bool _isLoading = false;
  final List<ContactFormData> _submittedForms = [];

  // Getters
  ContactState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isLoading => _isLoading;
  List<ContactFormData> get submittedForms => List.unmodifiable(_submittedForms);

  /// Informations de contact de l'entreprise
  final Map<String, dynamic> _contactInfo = {
    'email': 'contact@startup-vitrine.com',
    'phone': '+33 1 23 45 67 89',
    'address': {
      'street': '123 Avenue de l\'Innovation',
      'city': 'Paris',
      'postalCode': '75001',
      'country': 'France',
    },
    'businessHours': {
      'weekdays': '9h00 - 18h00',
      'saturday': '9h00 - 12h00',
      'sunday': 'Fermé',
    },
    'socialMedia': {
      'linkedin': 'https://linkedin.com/company/startup-vitrine',
      'twitter': 'https://twitter.com/startup_vitrine',
      'facebook': 'https://facebook.com/startupvitrine',
      'instagram': 'https://instagram.com/startup.vitrine',
    },
  };

  Map<String, dynamic> get contactInfo => _contactInfo;

  /// Questions fréquemment posées
  final List<Map<String, String>> _faq = [
    {
      'question': 'Quel est le délai moyen pour un projet ?',
      'answer': 'Le délai varie selon la complexité du projet. Un site vitrine prend généralement 2-4 semaines, tandis qu\'une application complexe peut nécessiter 2-6 mois. Nous établissons un planning détaillé lors de notre première rencontre.',
    },
    {
      'question': 'Proposez-vous un suivi après livraison ?',
      'answer': 'Oui, nous offrons une garantie de 3 mois sur tous nos développements, ainsi que des contrats de maintenance personnalisés. Notre équipe reste disponible pour les mises à jour et l\'évolution de votre solution.',
    },
    {
      'question': 'Comment se déroule la collaboration ?',
      'answer': 'Nous travaillons en méthode agile avec des points réguliers. Vous avez accès à un espace projet pour suivre l\'avancement en temps réel et valider chaque étape avant de passer à la suivante.',
    },
    {
      'question': 'Travaillez-vous avec des startups ?',
      'answer': 'Absolument ! Nous accompagnons de nombreuses startups dans leur transformation digitale. Nous proposons des tarifs préférentiels et des modalités de paiement adaptées aux jeunes entreprises.',
    },
  ];

  List<Map<String, String>> get faq => _faq;

  /// Soumission du formulaire de contact
  Future<bool> submitContactForm(ContactFormData formData) async {
    try {
      _setLoading(true);
      _clearMessages();

      // Validation des données
      final errors = formData.validate();
      if (errors.isNotEmpty) {
        _setError(errors.first);
        return false;
      }

      // Simulation d'envoi (délai réseau)
      await Future.delayed(const Duration(seconds: 2));

      // Simulation d'une chance d'erreur (5%)
      if (DateTime.now().millisecond % 20 == 0) {
        throw Exception('Erreur temporaire du serveur. Veuillez réessayer.');
      }

      // Sauvegarde du formulaire soumis
      _submittedForms.add(formData);

      // Succès
      _setSuccess(
        'Votre message a été envoyé avec succès ! '
        'Nous vous répondrons dans les plus brefs délais.',
      );

      if (kDebugMode) {
        print('Formulaire de contact soumis: ${formData.toMap()}');
      }

      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Demande de rappel téléphonique
  Future<bool> requestCallback({
    required String name,
    required String phone,
    required String preferredTime,
    String? message,
  }) async {
    try {
      _setLoading(true);
      _clearMessages();

      // Validation basique
      if (name.trim().isEmpty) {
        _setError('Le nom est requis');
        return false;
      }

      if (phone.trim().isEmpty) {
        _setError('Le numéro de téléphone est requis');
        return false;
      }

      if (!RegExp(r'^[\+]?[0-9\s\-\(\)]{10,15}$').hasMatch(phone)) {
        _setError('Le numéro de téléphone n\'est pas valide');
        return false;
      }

      // Simulation d'envoi
      await Future.delayed(const Duration(seconds: 1));

      _setSuccess(
        'Demande de rappel enregistrée ! '
        'Nous vous contacterons au $phone dans les meilleurs délais.',
      );

      if (kDebugMode) {
        print('Demande de rappel: $name - $phone - $preferredTime');
      }

      return true;
    } catch (e) {
      _setError('Erreur lors de la demande de rappel: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Abonnement à la newsletter
  Future<bool> subscribeNewsletter(String email) async {
    try {
      _setLoading(true);
      _clearMessages();

      if (email.trim().isEmpty) {
        _setError('L\'email est requis');
        return false;
      }

      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        _setError('L\'email n\'est pas valide');
        return false;
      }

      // Simulation d'envoi
      await Future.delayed(const Duration(seconds: 1));

      _setSuccess('Inscription à la newsletter réussie !');

      if (kDebugMode) {
        print('Inscription newsletter: $email');
      }

      return true;
    } catch (e) {
      _setError('Erreur lors de l\'inscription: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Récupération des statistiques de contact
  Map<String, int> getContactStats() {
    final stats = <String, int>{
      'total': _submittedForms.length,
      'general': 0,
      'quote': 0,
      'support': 0,
      'partnership': 0,
      'career': 0,
    };

    for (final form in _submittedForms) {
      stats[form.type.name] = (stats[form.type.name] ?? 0) + 1;
    }

    return stats;
  }

  /// Récupération des soumissions récentes
  List<ContactFormData> getRecentSubmissions({int limit = 5}) {
    final sorted = List<ContactFormData>.from(_submittedForms)
      ..sort((a, b) => b.toMap()['timestamp'].compareTo(a.toMap()['timestamp']));
    return sorted.take(limit).toList();
  }

  /// Méthodes privées pour gérer l'état
  void _setState(ContactState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _successMessage = null;
    _setState(ContactState.error);
  }

  void _setSuccess(String message) {
    _successMessage = message;
    _errorMessage = null;
    _setState(ContactState.success);
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _setState(ContactState.initial);
  }

  /// Nettoyage des messages manuellement
  void clearMessages() {
    _clearMessages();
  }

  /// Réinitialisation du contrôleur
  void reset() {
    _clearMessages();
    _setState(ContactState.initial);
  }
}