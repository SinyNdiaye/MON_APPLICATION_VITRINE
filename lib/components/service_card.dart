import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../models/service.dart';

/// Widget carte de service avec animations et effets hover
class ServiceCard extends StatefulWidget {
  final Service service;
  final VoidCallback? onTap;
  final bool isCompact;

  const ServiceCard({
    super.key,
    required this.service,
    this.onTap,
    this.isCompact = false,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _elevationAnimation = Tween<double>(
      begin: 2.0,
      end: 8.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onHover(bool isHovered) {
    if (mounted) {
      setState(() {
        _isHovered = isHovered;
      });
      
      if (isHovered) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: MouseRegion(
            onEnter: (_) => _onHover(true),
            onExit: (_) => _onHover(false),
            child: GestureDetector(
              onTap: widget.onTap,
              child: Card(
                elevation: _elevationAnimation.value,
                shadowColor: AppColors.primary.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    gradient: _isHovered
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary.withValues(alpha: 0.05),
                              AppColors.accent.withValues(alpha: 0.05),
                            ],
                          )
                        : null,
                    border: Border.all(
                      color: _isHovered
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: widget.isCompact
                      ? _buildCompactContent(context)
                      : _buildFullContent(context),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Contenu complet de la carte
  Widget _buildFullContent(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Header avec icône et badge
          Row(
            children: [
              _buildServiceIcon(),
              const Spacer(),
              if (widget.service.isPopular) _buildPopularBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Titre
          Text(
            widget.service.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: _isHovered
                  ? AppColors.primary
                  : Theme.of(context).textTheme.titleLarge?.color,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.medium),
          
          // Description
          Flexible(
            child: Text(
              widget.service.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Features (max 3)
          if (widget.service.features.isNotEmpty) ..._buildFeatures(context),
          const SizedBox(height: AppSpacing.large),
          
          // Footer avec prix et bouton
          Row(
            children: [
              Expanded(
                child: _buildPriceSection(context),
              ),
              const SizedBox(width: AppSpacing.medium),
              _buildActionButton(context),
            ],
          ),
        ],
      ),
    ),
    );
  }

  /// Contenu compact de la carte
  Widget _buildCompactContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Row(
        children: [
          _buildServiceIcon(size: 40),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.service.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _isHovered
                              ? AppColors.primary
                              : Theme.of(context).textTheme.titleMedium?.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (widget.service.isPopular) _buildPopularBadge(isSmall: true),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.service.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.small),
                Row(
                  children: [
                    Text(
                      widget.service.formattedPrice,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _isHovered
                          ? AppColors.primary
                          : Theme.of(context).iconTheme.color?.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Icône du service
  Widget _buildServiceIcon({double size = 48}) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: _isHovered
            ? AppColors.primaryGradient
            : LinearGradient(
                colors: [
                  widget.service.category.color.withValues(alpha: 0.2),
                  widget.service.category.color.withValues(alpha: 0.1),
                ],
              ),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: _isHovered
              ? Colors.transparent
              : widget.service.category.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Icon(
        widget.service.category.icon,
        size: size * 0.5,
        color: _isHovered
            ? Colors.white
            : widget.service.category.color,
      ),
    );
  }

  /// Badge populaire
  Widget _buildPopularBadge({bool isSmall = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? AppSpacing.small : AppSpacing.medium,
        vertical: isSmall ? AppSpacing.xs : AppSpacing.small,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star,
            size: isSmall ? 12 : 14,
            color: Colors.white,
          ),
          SizedBox(width: isSmall ? AppSpacing.xs : AppSpacing.xs),
          Text(
            'Populaire',
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 10 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Features du service
  List<Widget> _buildFeatures(BuildContext context) {
    final features = widget.service.features.take(3).toList();
    
    return features.map((feature) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 16,
              color: AppColors.success,
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Text(
                feature,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.8),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  /// Section prix
  Widget _buildPriceSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'À partir de',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
          ),
        ),
        Text(
          widget.service.formattedPrice,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          widget.service.formattedDuration,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  /// Bouton d'action
  Widget _buildActionButton(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      decoration: BoxDecoration(
        gradient: _isHovered
            ? AppColors.primaryGradient
            : null,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: _isHovered
              ? Colors.transparent
              : AppColors.primary,
          width: 1,
        ),
      ),
      child: IconButton(
        onPressed: widget.onTap,
        icon: Icon(
          Icons.arrow_forward,
          color: _isHovered
              ? Colors.white
              : AppColors.primary,
        ),
        tooltip: 'Voir les détails',
      ),
    );
  }
}

/// Widget grille de services responsive
class ServicesGrid extends StatelessWidget {
  final List<Service> services;
  final Function(Service)? onServiceTap;
  final bool isCompact;
  final int? maxItems;

  const ServicesGrid({
    super.key,
    required this.services,
    this.onServiceTap,
    this.isCompact = false,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final displayServices = maxItems != null
        ? services.take(maxItems!).toList()
        : services;

    if (isCompact) {
      return Column(
        children: displayServices.map((service) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.medium),
            child: ServiceCard(
              service: service,
              isCompact: true,
              onTap: () => onServiceTap?.call(service),
            ),
          );
        }).toList(),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.responsiveValue(
          mobile: 1,
          tablet: 2,
          desktop: displayServices.length >= 4 ? 4 : displayServices.length,
        ),
        crossAxisSpacing: AppSpacing.large,
        mainAxisSpacing: AppSpacing.large,
        childAspectRatio: context.responsiveValue(
          mobile: 0.8,
          tablet: 0.85,
          desktop: 0.9,
        ),
      ),
      itemCount: displayServices.length,
      itemBuilder: (context, index) {
        return ServiceCard(
          service: displayServices[index],
          onTap: () => onServiceTap?.call(displayServices[index]),
        );
      },
    );
  }
}