import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../components/navbar.dart';
import '../components/footer.dart';
import '../components/service_card.dart';
import '../models/service.dart';

/// Page des services de l'application
class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final ScrollController _scrollController = ScrollController();
  
  List<Service> _allServices = [];
  List<Service> _filteredServices = [];
  ServiceCategory? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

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
    
    _loadServices();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
    });
    
    // Simuler un délai de chargement
    await Future.delayed(const Duration(milliseconds: 500));
    
    setState(() {
      _allServices = MockServices.getAllServices();
      _filteredServices = _allServices;
      _isLoading = false;
    });
    
    _animationController.forward();
  }

  void _filterServices() {
    setState(() {
      if (_searchQuery.isNotEmpty) {
        _filteredServices = MockServices.searchServices(_searchQuery)
            .where((service) => _selectedCategory == null || service.category == _selectedCategory)
            .toList();
      } else if (_selectedCategory != null) {
        _filteredServices = _allServices
            .where((service) => service.category == _selectedCategory)
            .toList();
      } else {
        _filteredServices = _allServices;
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterServices();
  }

  void _onCategorySelected(ServiceCategory? category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterServices();
  }

  void _showServiceDetails(Service service) {
    showDialog(
      context: context,
      builder: (context) => _ServiceDetailModal(service: service),
    );
  }

  /// État de chargement
  Widget _buildLoadingState(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animation de chargement personnalisée
          Stack(
            alignment: Alignment.center,
            children: [
              // Cercle extérieur
              SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              // Cercle intérieur
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
                ),
              ),
              // Icône centrale
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
                child: Icon(
                  Icons.business_center,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Texte de chargement avec style
          Text(
            'Chargement des services...',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          
          Text(
            'Nous préparons notre catalogue de services pour vous',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Indicateurs de progression avec icônes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLoadingStep(context, Icons.web, 'Web', true),
              _buildLoadingStep(context, Icons.phone_android, 'Mobile', true),
              _buildLoadingStep(context, Icons.palette, 'Design', false),
              _buildLoadingStep(context, Icons.campaign, 'Marketing', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingStep(BuildContext context, IconData icon, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive 
                ? AppColors.primary.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.1),
            border: Border.all(
              color: isActive 
                  ? AppColors.primary 
                  : Colors.grey.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isActive 
                ? AppColors.primary 
                : Colors.grey.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isActive 
                ? AppColors.primary 
                : Colors.grey.withValues(alpha: 0.5),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(
        currentRoute: '/services',
      ),
      drawer: Responsive.isMobile(context)
          ? const MobileDrawer(currentRoute: '/services')
          : null,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: _isLoading
                  ? _buildLoadingState(context)
                  : SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          // Section Hero
                          _buildHeroSection(context),
                          
                          // Filtres et recherche
                          _buildFiltersSection(context),
                          
                          // Section Services
                          _buildServicesSection(context),
                          
                          // Section CTA
                          _buildCTASection(context),
                          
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
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Container(
      width: double.infinity,
      height: context.responsiveValue(
        mobile: screenHeight * 0.3,
        tablet: screenHeight * 0.35,
        desktop: screenHeight * 0.4,
      ).clamp(200.0, 400.0), // Limite min/max pour éviter les débordements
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
      child: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.responsivePadding,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'Nos Services',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: context.maxContentWidth * 0.8,
                  ),
                  child: Text(
                    'Découvrez notre gamme complète de services pour transformer vos idées en applications exceptionnelles.',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section Filtres
  Widget _buildFiltersSection(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.cardBackground.withValues(alpha: 0.5)
          : AppColors.lightBackground,
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.large,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Important: évite l'expansion excessive
        children: [
          // Barre de recherche
          Container(
            constraints: BoxConstraints(
              maxWidth: context.responsiveValue(
                mobile: double.infinity,
                tablet: 500,
                desktop: 600,
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Rechercher un service...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Filtres par catégorie
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Bouton "Tous"
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.medium),
                  child: FilterChip(
                    label: const Text('Tous'),
                    selected: _selectedCategory == null,
                    onSelected: (selected) {
                      if (selected) _onCategorySelected(null);
                    },
                    backgroundColor: Theme.of(context).cardColor,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                  ),
                ),
                
                // Boutons par catégorie
                ...ServiceCategory.values.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.medium),
                    child: FilterChip(
                      label: Text(category.displayName),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        _onCategorySelected(selected ? category : null);
                      },
                      backgroundColor: Theme.of(context).cardColor,
                      selectedColor: category.color.withValues(alpha: 0.2),
                      checkmarkColor: category.color,
                      avatar: Icon(
                        category.icon,
                        size: 18,
                        color: _selectedCategory == category
                            ? category.color
                            : Theme.of(context).iconTheme.color,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          
          // Résultats de recherche
          if (_searchQuery.isNotEmpty || _selectedCategory != null) ...[
            const SizedBox(height: AppSpacing.medium),
            Text(
              '${_filteredServices.length} service(s) trouvé(s)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Section Services
  Widget _buildServicesSection(BuildContext context) {
    if (_filteredServices.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsivePadding,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animation et illustration
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.secondary.withValues(alpha: 0.1),
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Cercles animés en arrière-plan
                  ...List.generate(3, (index) {
                    return Container(
                      width: 60.0 + (index * 40),
                      height: 60.0 + (index * 40),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2 - (index * 0.05)),
                          width: 2,
                        ),
                      ),
                    );
                  }),
                  // Icône principale
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Titre avec style
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.large,
                vertical: AppSpacing.medium,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.large),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Aucun service trouvé',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            
            // Message explicatif avec icônes
            Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.accent,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  Expanded(
                    child: Text(
                      'Essayez de modifier vos critères de recherche ou de filtrage.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Suggestions rapides
            Text(
              'Suggestions populaires :',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              alignment: WrapAlignment.center,
              children: ServiceCategory.values.take(4).map((category) {
                return InkWell(
                  onTap: () => _onCategorySelected(category),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small,
                    ),
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(
                        color: category.color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          category.icon,
                          size: 16,
                          color: category.color,
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Text(
                          category.displayName,
                          style: TextStyle(
                            color: category.color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Boutons d'action
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                    _onCategorySelected(null);
                  },
                  icon: Icon(Icons.refresh, size: 20),
                  label: const Text('Réinitialiser'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.large,
                      vertical: AppSpacing.medium,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/contact'),
                  icon: Icon(Icons.help_outline, size: 20),
                  label: const Text('Besoin d\'aide ?'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.large,
                      vertical: AppSpacing.medium,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Introduction
          if (_searchQuery.isEmpty && _selectedCategory == null) ...[
            _buildServicesIntroduction(context),
            const SizedBox(height: AppSpacing.xl),
          ] else ...[
            _buildFilteredResultsHeader(context),
            const SizedBox(height: AppSpacing.large),
          ],
          
          // Grille de services
          ServicesGrid(
            services: _filteredServices,
            onServiceTap: _showServiceDetails,
            isCompact: false,
          ),
        ],
      ),
    );
  }

  /// Section CTA
  Widget _buildCTASection(BuildContext context) {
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Prêt à Démarrer Votre Projet ?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.large),
          Container(
            constraints: BoxConstraints(
              maxWidth: context.maxContentWidth * 0.7,
            ),
            child: Text(
              'Contactez-nous dès aujourd\'hui pour discuter de votre projet et obtenir un devis personnalisé.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          
          Wrap(
            spacing: AppSpacing.medium,
            runSpacing: AppSpacing.medium,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/contact'),
                icon: const Icon(Icons.message, color: Colors.white),
                label: const Text(
                  'Demander un Devis',
                  style: TextStyle(color: Colors.white),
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
                label: const Text(
                  'En Savoir Plus',
                  style: TextStyle(color: Colors.white),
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
        ],
      ),
    );
  }

  /// Introduction des services
  Widget _buildServicesIntroduction(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.05),
            AppColors.secondary.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.medium),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Icon(
                  Icons.business_center,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: AppSpacing.large),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tous Nos Services',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      'Choisissez le service qui correspond le mieux à vos besoins',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Statistiques rapides
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  Icons.star,
                  '50+',
                  'Projets réalisés',
                  AppColors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: _buildStatCard(
                  context,
                  Icons.speed,
                  '24h',
                  'Réponse garantie',
                  AppColors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: _buildStatCard(
                  context,
                  Icons.verified,
                  '100%',
                  'Satisfaction client',
                  AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// En-tête pour résultats filtrés
  Widget _buildFilteredResultsHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.large),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          if (_selectedCategory != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.medium),
              decoration: BoxDecoration(
                color: _selectedCategory!.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                _selectedCategory!.icon,
                color: _selectedCategory!.color,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_searchQuery.isNotEmpty)
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.titleLarge,
                      children: [
                        const TextSpan(text: 'Recherche : "'),
                        TextSpan(
                          text: _searchQuery,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const TextSpan(text: '"'),
                      ],
                    ),
                  )
                else if (_selectedCategory != null)
                  Text(
                    'Catégorie : ${_selectedCategory!.displayName}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: AppSpacing.small),
                Text(
                  '${_filteredServices.length} service(s) trouvé(s)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Modal de détail de service
class _ServiceDetailModal extends StatelessWidget {
  final Service service;
  
  const _ServiceDetailModal({required this.service});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: context.responsiveValue(
            mobile: MediaQuery.of(context).size.width * 0.95,
            tablet: 600,
            desktop: 700,
          ),
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header avec image
            if (service.imageUrl != null)
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.large),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(service.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.large),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.large),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              service.icon,
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(width: AppSpacing.medium),
                            Expanded(
                              child: Text(
                                service.title,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (service.isPopular)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.small,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(AppRadius.small),
                                ),
                                child: const Text(
                                  'Populaire',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              // Header sans image
              Container(
                padding: const EdgeInsets.all(AppSpacing.large),
                decoration: BoxDecoration(
                  color: service.category.color.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.large),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      service.icon,
                      color: service.category.color,
                      size: 32,
                    ),
                    const SizedBox(width: AppSpacing.medium),
                    Expanded(
                      child: Text(
                        service.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (service.isPopular)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.small,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: const Text(
                          'Populaire',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            
            // Contenu
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Description
                    Text(
                      service.detailedDescription,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    
                    // Informations clés
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            context,
                            'Prix',
                            service.formattedPrice,
                            Icons.attach_money,
                            AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.medium),
                        Expanded(
                          child: _buildInfoCard(
                            context,
                            'Durée',
                            service.formattedDuration,
                            Icons.schedule,
                            AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.large),
                    
                    // Fonctionnalités
                    if (service.features.isNotEmpty) ...[
                      Text(
                        'Fonctionnalités incluses',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      ...service.features.map((feature) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.small),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.medium),
                              Expanded(
                                child: Text(
                                  feature,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(AppSpacing.large),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.cardBackground.withValues(alpha: 0.5)
                    : AppColors.lightBackground,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.large),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Fermer'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/contact');
                      },
                      icon: const Icon(Icons.message),
                      label: const Text('Demander un Devis'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}