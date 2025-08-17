/// Modèle de données pour un utilisateur
class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? avatar;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;
  final UserRole role;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.avatar,
    required this.createdAt,
    this.lastLoginAt,
    this.isActive = true,
    this.role = UserRole.client,
  });

  /// Nom complet de l'utilisateur
  String get fullName => '$firstName $lastName';

  /// Initiales de l'utilisateur
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final last = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$first$last';
  }

  /// Copie de l'utilisateur avec des modifications
  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isActive,
    UserRole? role,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
      role: role ?? this.role,
    );
  }

  /// Conversion vers Map pour la sérialisation
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isActive': isActive,
      'role': role.name,
    };
  }

  /// Création depuis Map pour la désérialisation
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      avatar: map['avatar'],
      createdAt: DateTime.parse(map['createdAt']),
      lastLoginAt: map['lastLoginAt'] != null 
          ? DateTime.parse(map['lastLoginAt']) 
          : null,
      isActive: map['isActive'] ?? true,
      role: UserRole.values.firstWhere(
        (role) => role.name == map['role'],
        orElse: () => UserRole.client,
      ),
    );
  }

  @override
  String toString() {
    return 'User(id: $id, fullName: $fullName, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Rôles possibles pour un utilisateur
enum UserRole {
  client('Client'),
  admin('Administrateur'),
  moderator('Modérateur');

  const UserRole(this.displayName);
  
  final String displayName;
}

/// Données pour l'inscription d'un nouvel utilisateur
class UserRegistration {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String? phone;

  const UserRegistration({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    this.phone,
  });

  /// Validation des données d'inscription
  List<String> validate() {
    final errors = <String>[];

    if (firstName.trim().isEmpty) {
      errors.add('Le prénom est requis');
    }

    if (lastName.trim().isEmpty) {
      errors.add('Le nom est requis');
    }

    if (email.trim().isEmpty) {
      errors.add('L\'email est requis');
    } else if (!_isValidEmail(email)) {
      errors.add('L\'email n\'est pas valide');
    }

    if (password.isEmpty) {
      errors.add('Le mot de passe est requis');
    } else if (password.length < 6) {
      errors.add('Le mot de passe doit contenir au moins 6 caractères');
    }

    if (phone != null && phone!.isNotEmpty && !_isValidPhone(phone!)) {
      errors.add('Le numéro de téléphone n\'est pas valide');
    }

    return errors;
  }

  /// Validation de l'email
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validation du téléphone
  bool _isValidPhone(String phone) {
    return RegExp(r'^[\+]?[0-9]{10,15}$').hasMatch(phone.replaceAll(' ', ''));
  }

  /// Conversion vers Map
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'phone': phone,
    };
  }
}

/// Données pour la connexion
class UserLogin {
  final String email;
  final String password;

  const UserLogin({
    required this.email,
    required this.password,
  });

  /// Validation des données de connexion
  List<String> validate() {
    final errors = <String>[];

    if (email.trim().isEmpty) {
      errors.add('L\'email est requis');
    } else if (!_isValidEmail(email)) {
      errors.add('L\'email n\'est pas valide');
    }

    if (password.isEmpty) {
      errors.add('Le mot de passe est requis');
    }

    return errors;
  }

  /// Validation de l'email
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Conversion vers Map
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'password': password,
    };
  }
}