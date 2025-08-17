import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../components/navbar.dart';
import '../components/footer.dart';
import '../controllers/contact_controller.dart';

/// Page de contact de l'application
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final ScrollController _scrollController = ScrollController();
  
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  ContactType _selectedContactType = ContactType.general;

  @override
  void initState() {
    super.initState();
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
    _animationController.dispose();
    _scrollController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final contactController = context.read<ContactController>();
    
    final formData = ContactFormData(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      subject: _subjectController.text.trim(),
      message: _messageController.text.trim(),
      type: _selectedContactType,
    );
    
    final success = await contactController.submitContactForm(formData);
    
    if (success && mounted) {
      // Réinitialiser le formulaire
      _formKey.currentState!.reset();
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _subjectController.clear();
      _messageController.clear();
      setState(() {
        _selectedContactType = ContactType.general;
      });
      
      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Message envoyé avec succès !'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(
        currentRoute: '/contact',
      ),
      drawer: Responsive.isMobile(context)
          ? const MobileDrawer(currentRoute: '/contact')
          : null,
      body: Consumer<ContactController>(
        builder: (context, controller, child) {
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        // Section Hero
                        _buildHeroSection(context),
                        
                        // Section principale
                        _buildMainSection(context, controller),
                        
                        // Section FAQ
                        _buildFAQSection(context, controller),
                        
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
        mobile: 250,
        tablet: 300,
        desktop: 350,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1423666639041-f56000c27a9a?ixlib=rb-4.0.3&auto=format&fit=crop&w=2074&q=80',
          ),
          fit: BoxFit.cover,
          opacity: 0.1,
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.responsiveValue(
            context: context,
            mobile: AppSpacing.medium,
            tablet: AppSpacing.large,
            desktop: AppSpacing.xl,
          ),
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Contactez-Nous',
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
                'Nous sommes là pour vous aider. N\'hésitez pas à nous contacter pour discuter de votre projet.',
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
  Widget _buildMainSection(BuildContext context, ContactController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.responsiveValue(
          context: context,
          mobile: AppSpacing.medium,
          tablet: AppSpacing.large,
          desktop: AppSpacing.xl,
        ),
        vertical: AppSpacing.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Formulaire de contact
          Expanded(
            flex: Responsive.isMobile(context) ? 1 : 3,
            child: _buildContactForm(context, controller),
          ),
          
          if (!Responsive.isMobile(context)) ...[
            const SizedBox(width: AppSpacing.xl),
            // Informations de contact
            Expanded(
              flex: 2,
              child: _buildContactInfo(context, controller),
            ),
          ],
        ],
      ),
    );
  }

  /// Formulaire de contact
  Widget _buildContactForm(BuildContext context, ContactController controller) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [AppShadows.medium],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Envoyez-nous un message',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Type de contact
            Text(
              'Type de demande',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: ContactType.values.map((type) {
                return ChoiceChip(
                  label: Text(_getContactTypeLabel(type)),
                  selected: _selectedContactType == type,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedContactType = type;
                      });
                    }
                  },
                  backgroundColor: Theme.of(context).cardColor,
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Nom
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet *',
                hintText: 'Votre nom et prénom',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le nom est requis';
                }
                if (value.trim().length < 2) {
                  return 'Le nom doit contenir au moins 2 caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.medium),
            
            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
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
            const SizedBox(height: AppSpacing.medium),
            
            // Téléphone
            TextFormField(
              controller: _phoneController,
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
            const SizedBox(height: AppSpacing.medium),
            
            // Sujet
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Sujet *',
                hintText: 'Objet de votre message',
                prefixIcon: Icon(Icons.subject),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le sujet est requis';
                }
                if (value.trim().length < 5) {
                  return 'Le sujet doit contenir au moins 5 caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.medium),
            
            // Message
            TextFormField(
              controller: _messageController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Message *',
                hintText: 'Décrivez votre projet ou votre demande...',
                prefixIcon: Icon(Icons.message),
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le message est requis';
                }
                if (value.trim().length < 10) {
                  return 'Le message doit contenir au moins 10 caractères';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Messages d'erreur/succès
            if (controller.errorMessage != null) ...[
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
                        controller.errorMessage!,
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
            
            if (controller.successMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.medium),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Text(
                        controller.successMessage!,
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
            ],
            
            // Bouton d'envoi
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.isLoading ? null : _submitForm,
                icon: controller.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  controller.isLoading ? 'Envoi en cours...' : 'Envoyer le message',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.medium,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: AppSpacing.medium),
            
            // Note
            Text(
              '* Champs obligatoires',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Informations de contact
  Widget _buildContactInfo(BuildContext context, ContactController controller) {
    return Column(
      children: [
        // Coordonnées
        Container(
          padding: const EdgeInsets.all(AppSpacing.large),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [AppShadows.medium],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nos Coordonnées',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              
              // Email
              _buildContactInfoItem(
                context,
                Icons.email,
                'Email',
                controller.contactInfo['email']!,
                AppColors.primary,
              ),
              const SizedBox(height: AppSpacing.medium),
              
              // Téléphone
              _buildContactInfoItem(
                context,
                Icons.phone,
                'Téléphone',
                controller.contactInfo['phone']!,
                AppColors.success,
              ),
              const SizedBox(height: AppSpacing.medium),
              
              // Adresse
              _buildContactInfoItem(
                context,
                Icons.location_on,
                'Adresse',
                "${controller.contactInfo['address']['street']}, ${controller.contactInfo['address']['city']}, ${controller.contactInfo['address']['postalCode']}",
                AppColors.secondary,
              ),
              const SizedBox(height: AppSpacing.medium),
              
              // Horaires
              _buildContactInfoItem(
                context,
                Icons.schedule,
                'Horaires',
                "${controller.contactInfo['businessHours']['weekdays']}",
                AppColors.warning,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppSpacing.large),
        
        // Carte Google Maps
        Container(
          height: 250,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [AppShadows.medium],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.large),
            child: Container(
              color: AppColors.primary.withValues(alpha: 0.1),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map,
                      size: 64,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Text(
                      'Carte Google Maps',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      'Trouvez-nous facilement',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: AppSpacing.large),
        
        // Réseaux sociaux
        Container(
          padding: const EdgeInsets.all(AppSpacing.large),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [AppShadows.medium],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Suivez-nous',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSocialButton(
                    context,
                    Icons.facebook,
                    'Facebook',
                    const Color(0xFF1877F2),
                  ),
                  _buildSocialButton(
                    context,
                    Icons.alternate_email,
                    'Twitter',
                    const Color(0xFF1DA1F2),
                  ),
                  _buildSocialButton(
                    context,
                    Icons.work,
                    'LinkedIn',
                    const Color(0xFF0A66C2),
                  ),
                  _buildSocialButton(
                    context,
                    Icons.camera_alt,
                    'Instagram',
                    const Color(0xFFE4405F),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Section FAQ
  Widget _buildFAQSection(BuildContext context, ContactController controller) {
    if (Responsive.isMobile(context)) {
      // Afficher les infos de contact sur mobile
      return Container(
        width: double.infinity,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardBackground.withValues(alpha: 0.5)
            : AppColors.lightBackground,
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.responsiveValue(
            context: context,
            mobile: AppSpacing.medium,
            tablet: AppSpacing.large,
            desktop: AppSpacing.xl,
          ),
          vertical: AppSpacing.xl,
        ),
        child: _buildContactInfo(context, controller),
      );
    }
    
    return Container(
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.cardBackground.withValues(alpha: 0.5)
          : AppColors.lightBackground,
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.responsiveValue(
            context: context,
            mobile: AppSpacing.medium,
            tablet: AppSpacing.large,
            desktop: AppSpacing.xl,
          ),
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          // Titre de section
          _buildSectionHeader(
            context,
            'Questions Fréquentes',
            'Trouvez rapidement les réponses à vos questions',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Liste des FAQ
          Container(
            constraints: BoxConstraints(
              maxWidth: context.maxContentWidth,
            ),
            child: Column(
              children: controller.faq.asMap().entries.map((entry) {
                final index = entry.key;
                final faq = entry.value;
                return _buildFAQItem(context, faq, index);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Item de FAQ
  Widget _buildFAQItem(BuildContext context, Map<String, String> faq, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.medium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        boxShadow: [AppShadows.small],
      ),
      child: ExpansionTile(
        title: Text(
          faq['question']!,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.medium,
              0,
              AppSpacing.medium,
              AppSpacing.medium,
            ),
            child: Text(
              faq['answer']!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Item d'information de contact
  Widget _buildContactInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Bouton de réseau social
  Widget _buildSocialButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: IconButton(
            icon: Icon(
              icon,
              color: color,
              size: 24,
            ),
            onPressed: () {
              // Ouvrir le lien du réseau social
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Ouverture de $label...'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  /// Header de section
  Widget _buildSectionHeader(BuildContext context, String title, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.medium),
        Container(
          constraints: BoxConstraints(
            maxWidth: context.maxContentWidth * 0.7,
          ),
          child: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  /// Obtenir le label du type de contact
  String _getContactTypeLabel(ContactType type) {
    switch (type) {
      case ContactType.general:
        return 'Général';
      case ContactType.quote:
        return 'Devis';
      case ContactType.support:
        return 'Support';
      case ContactType.partnership:
        return 'Partenariat';
      case ContactType.career:
        return 'Carrière';
    }
  }
}