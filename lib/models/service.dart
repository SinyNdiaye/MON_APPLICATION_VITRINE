import 'package:flutter/material.dart';

/// Modèle de données pour un service
class Service {
  final String id;
  final String title;
  final String description;
  final String detailedDescription;
  final IconData icon;
  final String? imageUrl;
  final double price;
  final String priceUnit;
  final List<String> features;
  final ServiceCategory category;
  final bool isPopular;
  final bool isAvailable;
  final Duration estimatedDuration;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Service({
    required this.id,
    required this.title,
    required this.description,
    required this.detailedDescription,
    required this.icon,
    this.imageUrl,
    required this.price,
    this.priceUnit = '€',
    required this.features,
    required this.category,
    this.isPopular = false,
    this.isAvailable = true,
    required this.estimatedDuration,
    required this.createdAt,
    this.updatedAt,
  });

  /// Prix formaté avec l'unité
  String get formattedPrice {
    if (price == 0) return 'Gratuit';
    return '${price.toStringAsFixed(0)}$priceUnit';
  }

  /// Durée formatée
  String get formattedDuration {
    final days = estimatedDuration.inDays;
    final hours = estimatedDuration.inHours % 24;
    
    if (days > 0) {
      return days == 1 ? '1 jour' : '$days jours';
    } else if (hours > 0) {
      return hours == 1 ? '1 heure' : '$hours heures';
    } else {
      final minutes = estimatedDuration.inMinutes;
      return minutes == 1 ? '1 minute' : '$minutes minutes';
    }
  }

  /// Copie du service avec des modifications
  Service copyWith({
    String? id,
    String? title,
    String? description,
    String? detailedDescription,
    IconData? icon,
    String? imageUrl,
    double? price,
    String? priceUnit,
    List<String>? features,
    ServiceCategory? category,
    bool? isPopular,
    bool? isAvailable,
    Duration? estimatedDuration,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Service(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      icon: icon ?? this.icon,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      priceUnit: priceUnit ?? this.priceUnit,
      features: features ?? this.features,
      category: category ?? this.category,
      isPopular: isPopular ?? this.isPopular,
      isAvailable: isAvailable ?? this.isAvailable,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Conversion vers Map pour la sérialisation
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'detailedDescription': detailedDescription,
      'icon': icon.codePoint,
      'imageUrl': imageUrl,
      'price': price,
      'priceUnit': priceUnit,
      'features': features,
      'category': category.name,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
      'estimatedDuration': estimatedDuration.inMinutes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Création depuis Map pour la désérialisation
  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      detailedDescription: map['detailedDescription'] ?? '',
      icon: IconData(map['icon'] ?? Icons.star.codePoint, fontFamily: 'MaterialIcons'),
      imageUrl: map['imageUrl'],
      price: (map['price'] ?? 0).toDouble(),
      priceUnit: map['priceUnit'] ?? '€',
      features: List<String>.from(map['features'] ?? []),
      category: ServiceCategory.values.firstWhere(
        (cat) => cat.name == map['category'],
        orElse: () => ServiceCategory.development,
      ),
      isPopular: map['isPopular'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      estimatedDuration: Duration(minutes: map['estimatedDuration'] ?? 0),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : null,
    );
  }

  @override
  String toString() {
    return 'Service(id: $id, title: $title, category: $category, price: $formattedPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Service && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Catégories de services
enum ServiceCategory {
  development('Développement Web', Icons.code, Color(0xFF6366F1)),
  mobile('Applications Mobiles', Icons.phone_android, Color(0xFF8B5CF6)),
  design('Design UX/UI', Icons.palette, Color(0xFF06B6D4)),
  marketing('Marketing Digital', Icons.campaign, Color(0xFF10B981)),
  consulting('Conseil', Icons.lightbulb, Color(0xFFF59E0B)),
  maintenance('Maintenance', Icons.build, Color(0xFFEF4444));

  const ServiceCategory(this.displayName, this.icon, this.color);
  
  final String displayName;
  final IconData icon;
  final Color color;
}

/// Données mock pour les services
class MockServices {
  static final List<Service> services = [
    Service(
      id: '1',
      title: 'Développement Web',
      description: 'Sites web modernes et responsives avec les dernières technologies',
      detailedDescription: 'Nous créons des sites web sur mesure en utilisant les frameworks les plus récents comme React, Vue.js ou Angular. Nos développements sont optimisés pour le SEO, la performance et l\'expérience utilisateur.',
      icon: Icons.web,
      price: 2500,
      features: [
        'Design responsive',
        'Optimisation SEO',
        'Performance optimisée',
        'Sécurité renforcée',
        'Support technique',
      ],
      category: ServiceCategory.development,
      isPopular: true,
      estimatedDuration: const Duration(days: 30),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Service(
      id: '2',
      title: 'Applications Mobiles',
      description: 'Applications iOS et Android natives et cross-platform',
      detailedDescription: 'Développement d\'applications mobiles performantes avec Flutter ou React Native. Nous couvrons tout le cycle de développement, du design à la publication sur les stores.',
      icon: Icons.phone_android,
      price: 4000,
      features: [
        'iOS et Android',
        'Interface intuitive',
        'Notifications push',
        'Synchronisation cloud',
        'Analytics intégrés',
      ],
      category: ServiceCategory.mobile,
      isPopular: true,
      estimatedDuration: const Duration(days: 45),
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    Service(
      id: '3',
      title: 'Design UX/UI',
      description: 'Interfaces utilisateur modernes et expérience optimisée',
      detailedDescription: 'Conception d\'interfaces utilisateur attrayantes et fonctionnelles. Nous nous concentrons sur l\'expérience utilisateur pour maximiser l\'engagement et la conversion.',
      icon: Icons.palette,
      price: 1800,
      features: [
        'Recherche utilisateur',
        'Wireframes et prototypes',
        'Design system',
        'Tests utilisateurs',
        'Optimisation conversion',
      ],
      category: ServiceCategory.design,
      estimatedDuration: const Duration(days: 20),
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Service(
      id: '4',
      title: 'Marketing Digital',
      description: 'Stratégies marketing pour booster votre présence en ligne',
      detailedDescription: 'Développement de stratégies marketing digitales complètes incluant SEO, SEM, réseaux sociaux et email marketing pour augmenter votre visibilité et vos conversions.',
      icon: Icons.campaign,
      price: 1200,
      priceUnit: '€/mois',
      features: [
        'Stratégie SEO/SEM',
        'Gestion réseaux sociaux',
        'Email marketing',
        'Analytics et reporting',
        'Optimisation ROI',
      ],
      category: ServiceCategory.marketing,
      estimatedDuration: const Duration(days: 90),
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  /// Récupère tous les services
  static List<Service> getAllServices() => services;

  /// Récupère les services populaires
  static List<Service> getPopularServices() {
    return services.where((service) => service.isPopular).toList();
  }

  /// Récupère les services par catégorie
  static List<Service> getServicesByCategory(ServiceCategory category) {
    return services.where((service) => service.category == category).toList();
  }

  /// Récupère un service par ID
  static Service? getServiceById(String id) {
    try {
      return services.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Recherche de services par titre ou description
  static List<Service> searchServices(String query) {
    final lowercaseQuery = query.toLowerCase();
    return services.where((service) {
      return service.title.toLowerCase().contains(lowercaseQuery) ||
             service.description.toLowerCase().contains(lowercaseQuery) ||
             service.category.displayName.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }
}