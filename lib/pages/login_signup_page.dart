import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../components/navbar.dart';
import '../components/footer.dart';
import '../controllers/auth_controller.dart';
import '../models/user.dart';

/// Page de connexion et d'inscription
class LoginSignupPage extends StatefulWidget {
  const LoginSignupPage({super.key});

  @override
  State<LoginSignupPage> createState() => _LoginSignupPageState();
}

class _LoginSignupPageState extends State<LoginSignupPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  // Formulaire de connexion
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _loginPasswordVisible = false;
  bool _rememberMe = false;
  
  // Formulaire d'inscription
  final _signupFormKey = GlobalKey<FormState>();
  final _signupFirstNameController = TextEditingController();
  final _signupLastNameController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPhoneController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupConfirmPasswordController = TextEditingController();
  bool _signupPasswordVisible = false;
  bool _signupConfirmPasswordVisible = false;
  bool _acceptTerms = false;
  bool _acceptNewsletter = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _animationController = AnimationController(
      duration: AppDurations.slow,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupFirstNameController.dispose();
    _signupLastNameController.dispose();
    _signupEmailController.dispose();
    _signupPhoneController.dispose();
    _signupPasswordController.dispose();
    _signupConfirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) {
      return;
    }
    
    final authController = context.read<AuthController>();
    
    final loginData = UserLogin(
      email: _loginEmailController.text.trim(),
      password: _loginPasswordController.text,
    );
    final success = await authController.login(loginData);
    
    if (success && mounted) {
      // Rediriger vers la page d'accueil
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  Future<void> _handleSignup() async {
    if (!_signupFormKey.currentState!.validate()) {
      return;
    }
    
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous devez accepter les conditions d\'utilisation'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final authController = context.read<AuthController>();
    
    final registrationData = UserRegistration(
      firstName: _signupFirstNameController.text.trim(),
      lastName: _signupLastNameController.text.trim(),
      email: _signupEmailController.text.trim(),
      phone: _signupPhoneController.text.trim(),
      password: _signupPasswordController.text,
    );
    final success = await authController.register(registrationData);
    
    if (success && mounted) {
      // Rediriger vers la page d'accueil
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(
        currentRoute: '/login',
      ),
      drawer: Responsive.isMobile(context)
          ? const MobileDrawer(currentRoute: '/login')
          : null,
      body: Consumer<AuthController>(
        builder: (context, authController, child) {
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Section Hero
                        _buildHeroSection(context),
                        
                        // Section principale
                        _buildMainSection(context, authController),
                        
                        // Footer
                        const Footer(),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Section Hero
  Widget _buildHeroSection(BuildContext context) {
    return Container(
      width: double.infinity,
      height: context.responsiveValue(
        mobile: 200,
        tablet: 250,
        desktop: 300,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1551434678-e076c223a692?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80',
          ),
          fit: BoxFit.cover,
          opacity: 0.1,
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsivePadding,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Rejoignez-Nous',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.large),
            Container(
              constraints: BoxConstraints(
                maxWidth: context.maxContentWidth * 0.8,
              ),
              child: Text(
                'Connectez-vous ou créez un compte pour accéder à tous nos services.',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section principale
  Widget _buildMainSection(BuildContext context, AuthController authController) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.xl,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: context.responsiveValue(
              mobile: double.infinity,
              tablet: 500,
              desktop: 600,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(AppRadius.large),
              boxShadow: [AppShadows.heavy],
            ),
            child: Column(
              children: [
                // TabBar
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.cardBackground
                        : AppColors.lightBackground,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppRadius.large),
                      topRight: Radius.circular(AppRadius.large),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(
                        text: 'Connexion',
                        icon: Icon(Icons.login),
                      ),
                      Tab(
                        text: 'Inscription',
                        icon: Icon(Icons.person_add),
                      ),
                    ],
                    labelColor: AppColors.primary,
                    unselectedLabelColor: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withValues(alpha: 0.6),
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 3,
                  ),
                ),
                
                // TabBarView
                SizedBox(
                  height: context.responsiveValue(
                    mobile: 600,
                    tablet: 650,
                    desktop: 700,
                  ),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLoginForm(context, authController),
                      _buildSignupForm(context, authController),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Formulaire de connexion
  Widget _buildLoginForm(BuildContext context, AuthController authController) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bon retour !',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Connectez-vous à votre compte pour continuer.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Email
            TextFormField(
              controller: _loginEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'votre.email@exemple.com',
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'L\'email est requis';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}\$').hasMatch(value)) {
                  return 'Format d\'email invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Mot de passe
            TextFormField(
              controller: _loginPasswordController,
              obscureText: !_loginPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                hintText: 'Votre mot de passe',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _loginPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _loginPasswordVisible = !_loginPasswordVisible;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le mot de passe est requis';
                }
                if (value.length < 6) {
                  return 'Le mot de passe doit contenir au moins 6 caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.medium),
            
            // Options
            Row(
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                const Text('Se souvenir de moi'),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    _showForgotPasswordDialog(context, authController);
                  },
                  child: const Text('Mot de passe oublié ?'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Messages d'erreur
            if (authController.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.medium),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Text(
                        authController.errorMessage!,
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
            ],
            
            // Bouton de connexion
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: authController.isLoading ? null : _handleLogin,
                icon: authController.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.login),
                label: Text(
                  authController.isLoading ? 'Connexion...' : 'Se connecter',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.medium,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: AppSpacing.large),
            
            // Divider
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                  child: Text(
                    'OU',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            
            const SizedBox(height: AppSpacing.large),
            
            // Boutons de connexion sociale
            _buildSocialLoginButtons(context),
            
            const SizedBox(height: AppSpacing.large),
            
            // Lien vers inscription
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Pas encore de compte ? '),
                  TextButton(
                    onPressed: () {
                      _tabController.animateTo(1);
                    },
                    child: const Text('S\'inscrire'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Formulaire d'inscription
  Widget _buildSignupForm(BuildContext context, AuthController authController) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Form(
        key: _signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Créer un compte',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Rejoignez notre communauté et accédez à tous nos services.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Prénom et Nom
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _signupFirstNameController,
                    decoration: const InputDecoration(
                      labelText: 'Prénom',
                      hintText: 'Votre prénom',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Le prénom est requis';
                      }
                      if (value.trim().length < 2) {
                        return 'Au moins 2 caractères';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: TextFormField(
                    controller: _signupLastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      hintText: 'Votre nom',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Le nom est requis';
                      }
                      if (value.trim().length < 2) {
                        return 'Au moins 2 caractères';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Email
            TextFormField(
              controller: _signupEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'votre.email@exemple.com',
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'L\'email est requis';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}\$').hasMatch(value)) {
                  return 'Format d\'email invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Téléphone
            TextFormField(
              controller: _signupPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                hintText: '+33 1 23 45 67 89',
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  if (!RegExp(r'^[\+]?[0-9\s\-\(\)]{8,}\$').hasMatch(value)) {
                    return 'Format de téléphone invalide';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Mot de passe
            TextFormField(
              controller: _signupPasswordController,
              obscureText: !_signupPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                hintText: 'Choisissez un mot de passe sécurisé',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _signupPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _signupPasswordVisible = !_signupPasswordVisible;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le mot de passe est requis';
                }
                if (value.length < 8) {
                  return 'Au moins 8 caractères requis';
                }
                if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
                  return 'Doit contenir majuscule, minuscule et chiffre';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Confirmation mot de passe
            TextFormField(
              controller: _signupConfirmPasswordController,
              obscureText: !_signupConfirmPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Confirmer le mot de passe',
                hintText: 'Répétez votre mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _signupConfirmPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _signupConfirmPasswordVisible = !_signupConfirmPasswordVisible;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'La confirmation est requise';
                }
                if (value != _signupPasswordController.text) {
                  return 'Les mots de passe ne correspondent pas';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Conditions d'utilisation
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _acceptTerms,
                  onChanged: (value) {
                    setState(() {
                      _acceptTerms = value ?? false;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium,
                      children: [
                        const TextSpan(text: 'J\'accepte les '),
                        TextSpan(
                          text: 'conditions d\'utilisation',
                          style: TextStyle(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: ' et la '),
                        TextSpan(
                          text: 'politique de confidentialité',
                          style: TextStyle(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            // Newsletter
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _acceptNewsletter,
                  onChanged: (value) {
                    setState(() {
                      _acceptNewsletter = value ?? false;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                const Expanded(
                  child: Text(
                    'Je souhaite recevoir les actualités et offres spéciales par email',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Messages d'erreur
            if (authController.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.medium),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Text(
                        authController.errorMessage!,
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
            ],
            
            // Bouton d'inscription
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: authController.isLoading ? null : _handleSignup,
                icon: authController.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.person_add),
                label: Text(
                  authController.isLoading ? 'Inscription...' : 'Créer mon compte',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.medium,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: AppSpacing.large),
            
            // Lien vers connexion
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Déjà un compte ? '),
                  TextButton(
                    onPressed: () {
                      _tabController.animateTo(0);
                    },
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Boutons de connexion sociale
  Widget _buildSocialLoginButtons(BuildContext context) {
    return Column(
      children: [
        // Google
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connexion Google non implémentée'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    'https://developers.google.com/identity/images/g-logo.png',
                  ),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            label: const Text('Continuer avec Google'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.medium,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        
        // Facebook
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connexion Facebook non implémentée'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(
              Icons.facebook,
              color: Color(0xFF1877F2),
            ),
            label: const Text('Continuer avec Facebook'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.medium,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Dialog de mot de passe oublié
  void _showForgotPasswordDialog(BuildContext context, AuthController authController) {
    final emailController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mot de passe oublié'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Entrez votre adresse email pour recevoir un lien de réinitialisation.',
            ),
            const SizedBox(height: AppSpacing.large),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'votre.email@exemple.com',
                prefixIcon: Icon(Icons.email),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.trim().isNotEmpty) {
                await authController.resetPassword(emailController.text.trim());
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Email de réinitialisation envoyé !'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );
  }
}