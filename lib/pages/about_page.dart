import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../components/navbar.dart';
import '../components/footer.dart';

/// Page À propos de l'application
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final ScrollController _scrollController = ScrollController();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(
        currentRoute: '/about',
      ),
      drawer: Responsive.isMobile(context)
          ? const MobileDrawer(currentRoute: '/about')
          : null,
      body: AnimatedBuilder(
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
                    
                    // Section Mission
                    _buildMissionSection(context),
                    
                    // Section Timeline
                    _buildTimelineSection(context),
                    
                    // Section Équipe
                    _buildTeamSection(context),
                    
                    // Section Valeurs
                    _buildValuesSection(context),
                    
                    // Section Technologies
                    _buildTechnologiesSection(context),
                    
                    // Footer
                    const Footer(),
                  ],
                ),
              ),
            ),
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
        mobile: 300,
        tablet: 400,
        desktop: 500,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1522071820081-009f0129c71c?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80',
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
              'À Propos de Nous',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.large),
            Container(
              constraints: BoxConstraints(
                maxWidth: Responsive.responsiveValue(
                  context: context,
                  mobile: MediaQuery.of(context).size.width * 0.9,
                  tablet: 600,
                  desktop: 800,
                ),
              ),
              child: Text(
                'Découvrez notre histoire, notre mission et l\'équipe passionnée qui fait de ${AppText.appName} une référence dans le développement d\'applications.',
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

  /// Section Mission
  Widget _buildMissionSection(BuildContext context) {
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
      child: Column(
        children: [
          // Titre de section
          _buildSectionHeader(
            context,
            'Notre Mission',
            'Transformer vos idées en solutions digitales innovantes',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          Row(
            children: [
              if (!Responsive.isMobile(context)) ...[
                // Icône à gauche (desktop/tablet)
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 300,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                    child: Icon(
                      Icons.rocket_launch,
                      size: 120,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xl),
              ],
              
              // Contenu à droite
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (Responsive.isMobile(context)) ...[
                      // Icône en haut (mobile)
                      Center(
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.large),
                          ),
                          child: Icon(
                            Icons.rocket_launch,
                            size: 50,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.large),
                    ],
                    
                    Text(
                      'Nous créons des expériences digitales exceptionnelles',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    
                    Text(
                      'Chez ${AppText.appName}, nous croyons que chaque entreprise mérite une présence digitale qui reflète son unicité. Notre équipe de développeurs passionnés et de designers créatifs travaille main dans la main pour transformer vos idées en solutions concrètes et performantes.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    
                    Text(
                      'Nous nous engageons à fournir des applications Flutter de haute qualité, en respectant les meilleures pratiques de développement et en privilégiant l\'expérience utilisateur.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section Timeline
  Widget _buildTimelineSection(BuildContext context) {
    final timelineEvents = [
      {
        'year': '2020',
        'title': 'Création de l\'entreprise',
        'description': 'Lancement de ${AppText.appName} avec une vision claire : démocratiser le développement d\'applications mobiles.',
      },
      {
        'year': '2021',
        'title': 'Premiers succès',
        'description': 'Livraison de nos 10 premières applications et constitution d\'une équipe de développeurs experts.',
      },
      {
        'year': '2022',
        'title': 'Expansion des services',
        'description': 'Élargissement de notre offre avec des services de design UX/UI et de conseil en transformation digitale.',
      },
      {
        'year': '2023',
        'title': 'Innovation continue',
        'description': 'Adoption des dernières technologies Flutter et intégration de l\'IA dans nos processus de développement.',
      },
      {
        'year': '2024',
        'title': 'Aujourd\'hui',
        'description': 'Plus de 100 projets réalisés et une équipe de 15 experts passionnés au service de vos ambitions.',
      },
    ];
    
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
            'Notre Histoire',
            'Un parcours jalonné d\'innovations et de succès',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Timeline
          Container(
            constraints: BoxConstraints(
              maxWidth: context.maxContentWidth,
            ),
            child: Column(
              children: timelineEvents.asMap().entries.map((entry) {
                final index = entry.key;
                final event = entry.value;
                final isLast = index == timelineEvents.length - 1;
                
                return _buildTimelineItem(
                  context,
                  event['year']!,
                  event['title']!,
                  event['description']!,
                  isLast,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Item de timeline
  Widget _buildTimelineItem(
    BuildContext context,
    String year,
    String title,
    String description,
    bool isLast,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Année
          SizedBox(
            width: 80,
            child: Text(
              year,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          // Timeline visuelle
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 80,
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
            ],
          ),
          
          const SizedBox(width: AppSpacing.large),
          
          // Contenu
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Section Équipe
  Widget _buildTeamSection(BuildContext context) {
    final teamMembers = [
      {
        'name': 'Sarah Martin',
        'role': 'CEO & Fondatrice',
        'photo': 'https://images.unsplash.com/photo-1494790108755-2616b612b786?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80',
        'description': 'Visionnaire et leader, Sarah guide l\'équipe vers l\'excellence.',
      },
      {
        'name': 'Thomas Dubois',
        'role': 'Lead Developer Flutter',
        'photo': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80',
        'description': 'Expert Flutter avec 5 ans d\'expérience dans le développement mobile.',
      },
      {
        'name': 'Emma Rodriguez',
        'role': 'UX/UI Designer',
        'photo': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80',
        'description': 'Créative et passionnée, Emma conçoit des interfaces utilisateur exceptionnelles.',
      },
      {
        'name': 'Lucas Chen',
        'role': 'Backend Developer',
        'photo': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80',
        'description': 'Spécialiste des architectures backend robustes et scalables.',
      },
    ];
    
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
      child: Column(
        children: [
          // Titre de section
          _buildSectionHeader(
            context,
            'Notre Équipe',
            'Rencontrez les talents qui donnent vie à vos projets',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Grille d'équipe
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: context.responsiveValue(
                mobile: 1,
                tablet: 2,
                desktop: 4,
              ),
              crossAxisSpacing: AppSpacing.large,
              mainAxisSpacing: AppSpacing.large,
              childAspectRatio: 0.8,
            ),
            itemCount: teamMembers.length,
            itemBuilder: (context, index) {
              final member = teamMembers[index];
              return _buildTeamMemberCard(context, member);
            },
          ),
        ],
      ),
    );
  }

  /// Carte de membre d'équipe
  Widget _buildTeamMemberCard(BuildContext context, Map<String, String> member) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [AppShadows.medium],
      ),
      child: Column(
        children: [
          // Photo
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.large),
                ),
                image: DecorationImage(
                  image: NetworkImage(member['photo']!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
          // Informations
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    member['name']!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    member['role']!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    member['description']!,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Section Valeurs
  Widget _buildValuesSection(BuildContext context) {
    final values = [
      {
        'icon': Icons.lightbulb_outline,
        'title': 'Innovation',
        'description': 'Nous restons à la pointe des technologies pour offrir des solutions avant-gardistes.',
      },
      {
        'icon': Icons.verified_user,
        'title': 'Qualité',
        'description': 'Chaque ligne de code est écrite avec soin pour garantir des applications robustes.',
      },
      {
        'icon': Icons.people_outline,
        'title': 'Collaboration',
        'description': 'Nous travaillons en étroite collaboration avec nos clients pour comprendre leurs besoins.',
      },
      {
        'icon': Icons.speed,
        'title': 'Agilité',
        'description': 'Notre approche agile nous permet de livrer rapidement et de s\'adapter aux changements.',
      },
    ];
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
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
          Text(
            'Nos Valeurs',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Les principes qui guident notre travail au quotidien',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Grille de valeurs
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: context.responsiveValue(
                mobile: 1,
                tablet: 2,
                desktop: 4,
              ),
              crossAxisSpacing: AppSpacing.large,
              mainAxisSpacing: AppSpacing.large,
              childAspectRatio: 1.1,
            ),
            itemCount: values.length,
            itemBuilder: (context, index) {
              final value = values[index];
              return _buildValueCard(context, value);
            },
          ),
        ],
      ),
    );
  }

  /// Carte de valeur
  Widget _buildValueCard(BuildContext context, Map<String, dynamic> value) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            value['icon'],
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            value['title'],
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            value['description'],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Section Technologies
  Widget _buildTechnologiesSection(BuildContext context) {
    final technologies = [
      {
        'name': 'Flutter',
        'description': 'Framework de développement cross-platform',
        'icon': Icons.phone_android,
      },
      {
        'name': 'Dart',
        'description': 'Langage de programmation moderne et performant',
        'icon': Icons.code,
      },
      {
        'name': 'Git',
        'description': 'Contrôle de version et collaboration',
        'icon': Icons.source,
      },
      {
        'name': 'CI/CD',
        'description': 'Intégration et déploiement continus',
        'icon': Icons.sync,
      },
      {
        'name': 'Firebase',
        'description': 'Backend-as-a-Service pour applications mobiles',
        'icon': Icons.cloud,
      },
      {
        'name': 'REST API',
        'description': 'Intégration de services web',
        'icon': Icons.api,
      },
    ];
    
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
            'Technologies Utilisées',
            'Les outils et frameworks qui alimentent nos créations',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Grille de technologies
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: context.responsiveValue(
                mobile: 2,
                tablet: 3,
                desktop: 6,
              ),
              crossAxisSpacing: AppSpacing.large,
              mainAxisSpacing: AppSpacing.large,
              childAspectRatio: 1.0,
            ),
            itemCount: technologies.length,
            itemBuilder: (context, index) {
              final tech = technologies[index];
              return _buildTechnologyCard(context, tech);
            },
          ),
        ],
      ),
    );
  }

  /// Carte de technologie
  Widget _buildTechnologyCard(BuildContext context, Map<String, dynamic> tech) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        boxShadow: [AppShadows.small],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            tech['icon'],
            size: 32,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            tech['name'],
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            tech['description'],
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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
}