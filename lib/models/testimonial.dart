/// Modèle de données pour un témoignage client
class Testimonial {
  final String id;
  final String clientName;
  final String clientPosition;
  final String clientCompany;
  final String? clientAvatar;
  final String content;
  final double rating;
  final DateTime createdAt;
  final bool isVerified;
  final String? projectType;

  const Testimonial({
    required this.id,
    required this.clientName,
    required this.clientPosition,
    required this.clientCompany,
    this.clientAvatar,
    required this.content,
    required this.rating,
    required this.createdAt,
    this.isVerified = false,
    this.projectType,
  });

  /// Nom complet du client avec sa position
  String get clientFullTitle => '$clientName, $clientPosition';

  /// Initiales du client
  String get clientInitials {
    final names = clientName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return 'C';
  }

  /// Rating sous forme d'étoiles
  String get starsDisplay {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    final emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);
    
    return '★' * fullStars + 
           (hasHalfStar ? '☆' : '') + 
           '☆' * emptyStars;
  }

  /// Date formatée
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return 'Il y a ${years == 1 ? '1 an' : '$years ans'}';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return 'Il y a ${months == 1 ? '1 mois' : '$months mois'}';
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays == 1 ? '1 jour' : '${difference.inDays} jours'}';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours == 1 ? '1 heure' : '${difference.inHours} heures'}';
    } else {
      return 'Récemment';
    }
  }

  /// Copie du témoignage avec des modifications
  Testimonial copyWith({
    String? id,
    String? clientName,
    String? clientPosition,
    String? clientCompany,
    String? clientAvatar,
    String? content,
    double? rating,
    DateTime? createdAt,
    bool? isVerified,
    String? projectType,
  }) {
    return Testimonial(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      clientPosition: clientPosition ?? this.clientPosition,
      clientCompany: clientCompany ?? this.clientCompany,
      clientAvatar: clientAvatar ?? this.clientAvatar,
      content: content ?? this.content,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
      projectType: projectType ?? this.projectType,
    );
  }

  /// Conversion vers Map pour la sérialisation
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientName': clientName,
      'clientPosition': clientPosition,
      'clientCompany': clientCompany,
      'clientAvatar': clientAvatar,
      'content': content,
      'rating': rating,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'projectType': projectType,
    };
  }

  /// Création depuis Map pour la désérialisation
  factory Testimonial.fromMap(Map<String, dynamic> map) {
    return Testimonial(
      id: map['id'] ?? '',
      clientName: map['clientName'] ?? '',
      clientPosition: map['clientPosition'] ?? '',
      clientCompany: map['clientCompany'] ?? '',
      clientAvatar: map['clientAvatar'],
      content: map['content'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      createdAt: DateTime.parse(map['createdAt']),
      isVerified: map['isVerified'] ?? false,
      projectType: map['projectType'],
    );
  }

  @override
  String toString() {
    return 'Testimonial(id: $id, client: $clientName, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Testimonial && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Données mock pour les témoignages
class MockTestimonials {
  static final List<Testimonial> testimonials = [
    Testimonial(
      id: '1',
      clientName: 'Sarah Chen',
      clientPosition: 'CEO',
      clientCompany: 'TechStart Solutions',
      content: 'L\'équipe de Startup Vitrine a transformé notre vision en une application web exceptionnelle. Leur expertise technique et leur approche collaborative ont dépassé nos attentes. Le projet a été livré dans les délais avec une qualité irréprochable.',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      isVerified: true,
      projectType: 'Développement Web',
    ),
    Testimonial(
      id: '2',
      clientName: 'Marc Dubois',
      clientPosition: 'Directeur Marketing',
      clientCompany: 'InnovateCorp',
      content: 'Grâce à leur stratégie marketing digital, nous avons augmenté notre visibilité en ligne de 300% en seulement 3 mois. L\'équipe est réactive, créative et orientée résultats. Je recommande vivement leurs services.',
      rating: 4.8,
      createdAt: DateTime.now().subtract(const Duration(days: 32)),
      isVerified: true,
      projectType: 'Marketing Digital',
    ),
    Testimonial(
      id: '3',
      clientName: 'Emma Rodriguez',
      clientPosition: 'Fondatrice',
      clientCompany: 'GreenTech Startup',
      content: 'Le design de notre application mobile est tout simplement magnifique. L\'équipe UX/UI a su comprendre nos besoins et créer une interface intuitive qui plaît énormément à nos utilisateurs. Bravo pour ce travail de qualité !',
      rating: 4.9,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
      isVerified: true,
      projectType: 'Design UX/UI',
    ),
    Testimonial(
      id: '4',
      clientName: 'Thomas Martin',
      clientPosition: 'CTO',
      clientCompany: 'DataFlow Systems',
      content: 'Développement d\'application mobile de haute qualité avec une architecture solide. L\'équipe maîtrise parfaitement Flutter et a su optimiser les performances. Le suivi post-livraison est également excellent.',
      rating: 4.7,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      isVerified: true,
      projectType: 'Applications Mobiles',
    ),
    Testimonial(
      id: '5',
      clientName: 'Julie Lefevre',
      clientPosition: 'Responsable Digital',
      clientCompany: 'Fashion Forward',
      content: 'Une collaboration exceptionnelle du début à la fin. L\'équipe a su s\'adapter à nos contraintes et proposer des solutions innovantes. Notre nouveau site e-commerce performe au-delà de nos espérances.',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 22)),
      isVerified: true,
      projectType: 'Développement Web',
    ),
    Testimonial(
      id: '6',
      clientName: 'Alexandre Petit',
      clientPosition: 'Entrepreneur',
      clientCompany: 'StartupLab',
      content: 'Service de conseil stratégique de premier plan. Ils ont su identifier les points clés pour accélérer notre croissance et nous ont accompagnés dans la mise en œuvre. Résultats visibles dès les premières semaines.',
      rating: 4.6,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      isVerified: false,
      projectType: 'Conseil',
    ),
  ];

  /// Récupère tous les témoignages
  static List<Testimonial> getAllTestimonials() => testimonials;

  /// Récupère les témoignages vérifiés
  static List<Testimonial> getVerifiedTestimonials() {
    return testimonials.where((testimonial) => testimonial.isVerified).toList();
  }

  /// Récupère les témoignages par type de projet
  static List<Testimonial> getTestimonialsByProject(String projectType) {
    return testimonials
        .where((testimonial) => testimonial.projectType == projectType)
        .toList();
  }

  /// Récupère les témoignages les mieux notés
  static List<Testimonial> getTopRatedTestimonials({int limit = 3}) {
    final sorted = List<Testimonial>.from(testimonials)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(limit).toList();
  }

  /// Récupère les témoignages récents
  static List<Testimonial> getRecentTestimonials({int limit = 5}) {
    final sorted = List<Testimonial>.from(testimonials)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  /// Calcule la note moyenne
  static double getAverageRating() {
    if (testimonials.isEmpty) return 0.0;
    final sum = testimonials.fold<double>(0.0, (sum, testimonial) => sum + testimonial.rating);
    return sum / testimonials.length;
  }

  /// Récupère un témoignage par ID
  static Testimonial? getTestimonialById(String id) {
    try {
      return testimonials.firstWhere((testimonial) => testimonial.id == id);
    } catch (e) {
      return null;
    }
  }
}