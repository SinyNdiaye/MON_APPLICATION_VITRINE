import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../components/navbar.dart';
import '../components/footer.dart';
import '../components/services_grid.dart';
import '../components/testimonials_carousel.dart';
import '../controllers/home_controller.dart';
import '../models/service.dart';
import '../models/testimonial.dart';

/// Page d'accueil de l'application
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _showFloatingButton = false;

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
    
    _scrollController.addListener(_onScroll);
    
    // Initialiser les données et démarrer l'animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeController>().initialize();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final showButton = _scrollController.offset > 200;
    if (showButton != _showFloatingButton) {
      setState(() {
        _showFloatingButton = showButton;
      });
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: AppDurations.medium,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(
        currentRoute: '/',
      ),
      drawer: Responsive.isMobile(context)
          ? const MobileDrawer(currentRoute: '/')
          : null,
      body: Consumer<HomeController>(
        builder: (context, controller, child) {
          if (controller.state == HomeState.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          
          if (controller.state == HomeState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    'Erreur de chargement',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    controller.errorMessage ?? 'Une erreur est survenue',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.large),
                  ElevatedButton(
                    onPressed: () => controller.initialize(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          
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
                        _buildHeroSection(context, controller),
                        
                        // Section Services
                        _buildServicesSection(context, controller),
                        
                        // Section À propos (teaser)
                        _buildAboutSection(context, controller),
                        
                        // Section Témoignages
                        _buildTestimonialsSection(context, controller),
                        
                        // Section Statistiques
                        _buildStatsSection(context, controller),
                        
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
      floatingActionButton: AnimatedScale(
        scale: _showFloatingButton ? 1.0 : 0.0,
        duration: AppDurations.fast,
        child: Stack(
          children: [
            // Bouton de contact fixe
            Positioned(
              bottom: 80,
              right: 0,
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.pushNamed(context, '/contact'),
                backgroundColor: AppColors.accent,
                icon: const Icon(Icons.message, color: Colors.white),
                label: const Text(
                  'Contact',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            // Bouton scroll to top
            FloatingActionButton(
              onPressed: _scrollToTop,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  /// Section Hero avec bannière
  Widget _buildHeroSection(BuildContext context, HomeController controller) {
    return Container(
      width: double.infinity,
      height: context.responsiveValue(
        mobile: 500,
        tablet: 600,
        desktop: 700,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.accent.withValues(alpha: 0.6),
          ],
        ),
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
            // Titre principal
            Text(
              AppText.heroTitle,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Sous-titre
            Container(
              constraints: BoxConstraints(
                maxWidth: context.maxContentWidth * 0.8,
              ),
              child: Text(
                AppText.heroSubtitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Boutons CTA
            Wrap(
              spacing: AppSpacing.medium,
              runSpacing: AppSpacing.medium,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/services'),
                  icon: const Icon(Icons.rocket_launch, color: Colors.white),
                  label: Text(
                    controller.heroData['primaryCTA'] ?? AppText.btnGetStarted,
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.medium,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/about'),
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                  label: Text(
                    controller.heroData['secondaryCTA'] ?? AppText.btnLearnMore,
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white, width: 2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.medium,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Features highlights
            if (controller.heroData['features'] != null)
              _buildHeroFeatures(context, controller.heroData['features']),
          ],
        ),
      ),
    );
  }

  /// Features du hero
  Widget _buildHeroFeatures(BuildContext context, List<String> features) {
    return Wrap(
      spacing: AppSpacing.large,
      runSpacing: AppSpacing.medium,
      alignment: WrapAlignment.center,
      children: features.map((feature) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.medium,
            vertical: AppSpacing.small,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: AppSpacing.small),
              Text(
                feature,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Section Services
  Widget _buildServicesSection(BuildContext context, HomeController controller) {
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
            'Nos Services',
            'Découvrez notre gamme complète de services pour faire grandir votre entreprise',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Grille de services
          if (controller.featuredServices.isNotEmpty)
            ServicesGrid(
              services: controller.featuredServices,
              maxItems: 4,
              onServiceTap: (service) {
                _showServiceModal(context, service);
              },
            )
          else
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.large),
                child: Text('Aucun service à afficher pour le moment.'),
              ),
            ),
          
          const SizedBox(height: AppSpacing.xl),
          
          // Bouton voir tous les services
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/services'),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Voir tous nos services'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Section À propos (teaser)
  Widget _buildAboutSection(BuildContext context, HomeController controller) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.cardBackground.withValues(alpha: 0.5)
          : AppColors.lightBackground,
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.xl,
      ),
      child: Row(
        children: [
          if (!Responsive.isMobile(context)) ...[
            // Image à gauche (desktop/tablet)
            Expanded(
              flex: 5,
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://images.unsplash.com/photo-1522071820081-009f0129c71c?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80',
                    ),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [AppShadows.medium],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
          ],
          
          // Contenu à droite
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.aboutTeaser['title'] ?? 'À Propos de Nous',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.large),
                Text(
                  controller.aboutTeaser['description'] ?? 
                      'Nous sommes une équipe passionnée de développeurs et de designers...',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                
                // Points clés
                ...controller.aboutTeaser['points']?.map<Widget>((point) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.medium),
                        Expanded(
                          child: Text(
                            point,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList() ?? [],
                
                const SizedBox(height: AppSpacing.xl),
                
                // Bouton en savoir plus
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/about'),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    controller.aboutTeaser['cta'] ?? 'En savoir plus',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Section Témoignages
  Widget _buildTestimonialsSection(BuildContext context, HomeController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          // Titre de section
          _buildSectionHeader(
            context,
            'Témoignages Clients',
            'Découvrez ce que nos clients disent de nos services',
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Carrousel de témoignages
          if (controller.testimonials.isNotEmpty)
            TestimonialsCarousel(
              testimonials: controller.testimonials,
              onTestimonialTap: (testimonial) {
                _showTestimonialModal(context, testimonial);
              },
            )
          else
            const Center(
              child: Text('Aucun témoignage disponible'),
            ),
        ],
      ),
    );
  }

  /// Section Statistiques
  Widget _buildStatsSection(BuildContext context, HomeController controller) {
    final stats = controller.stats;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          Text(
            'Nos Résultats en Chiffres',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Grille de statistiques
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: context.responsiveValue(
              mobile: 2,
              tablet: 4,
              desktop: 4,
            ),
            crossAxisSpacing: AppSpacing.large,
            mainAxisSpacing: AppSpacing.large,
            childAspectRatio: 1.2,
            children: [
              _buildStatCard(context, '${stats['projects']}+', 'Projets Réalisés'),
              _buildStatCard(context, '${stats['clients']}+', 'Clients Satisfaits'),
              _buildStatCard(context, '${stats['experience']}+', 'Années d\'Expérience'),
              _buildStatCard(context, '${stats['rating']}/5', 'Note Moyenne'),
            ],
          ),
        ],
      ),
    );
  }

  /// Carte de statistique
  Widget _buildStatCard(BuildContext context, String value, String label) {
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
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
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

  /// Modal de détail de service
  void _showServiceModal(BuildContext context, Service service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(service.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(service.detailedDescription),
              const SizedBox(height: AppSpacing.medium),
              Text(
                'Prix: ${service.formattedPrice}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (service.estimatedDuration.inMilliseconds > 0) ...[
                const SizedBox(height: AppSpacing.small),
                Text('Durée: ${service.formattedDuration}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/contact');
            },
            child: const Text('Demander un devis'),
          ),
        ],
      ),
    );
  }

  /// Modal de détail de témoignage
  void _showTestimonialModal(BuildContext context, Testimonial testimonial) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Témoignage de ${testimonial.clientName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '"${testimonial.content}"',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                '— ${testimonial.clientFullTitle}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Row(
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      index < testimonial.rating ? Icons.star : Icons.star_border,
                      color: AppColors.warning,
                      size: 20,
                    );
                  }),
                  const SizedBox(width: AppSpacing.small),
                  Text('${testimonial.rating}/5'),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}