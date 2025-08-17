import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../models/testimonial.dart';

/// Widget carte de témoignage client
class TestimonialCard extends StatefulWidget {
  final Testimonial testimonial;
  final bool isCompact;
  final VoidCallback? onTap;

  const TestimonialCard({
    super.key,
    required this.testimonial,
    this.isCompact = false,
    this.onTap,
  });

  @override
  State<TestimonialCard> createState() => _TestimonialCardState();
}

class _TestimonialCardState extends State<TestimonialCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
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
                elevation: _isHovered ? 8 : 2,
                shadowColor: AppColors.primary.withValues(alpha: 0.1),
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
                              AppColors.primary.withValues(alpha: 0.03),
                              AppColors.accent.withValues(alpha: 0.03),
                            ],
                          )
                        : null,
                    border: Border.all(
                      color: _isHovered
                          ? AppColors.primary.withValues(alpha: 0.2)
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
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec étoiles et badge vérifié
          Row(
            children: [
              _buildRatingStars(),
              const Spacer(),
              if (widget.testimonial.isVerified) _buildVerifiedBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          
          // Citation
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.format_quote,
                  size: 32,
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                const SizedBox(height: AppSpacing.small),
                Expanded(
                  child: Text(
                    widget.testimonial.content,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.9),
                    ),
                    maxLines: widget.isCompact ? 3 : null,
                    overflow: widget.isCompact ? TextOverflow.ellipsis : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Informations client
          Row(
            children: [
              _buildClientAvatar(),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: _buildClientInfo(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Contenu compact de la carte
  Widget _buildCompactContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              _buildRatingStars(size: 16),
              const Spacer(),
              if (widget.testimonial.isVerified) _buildVerifiedBadge(isSmall: true),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          
          // Citation courte
          Expanded(
            child: Text(
              '"${widget.testimonial.content}"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          
          // Client info compact
          Row(
            children: [
              _buildClientAvatar(size: 32),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.testimonial.clientName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.testimonial.clientFullTitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  /// Étoiles de notation
  Widget _buildRatingStars({double size = 20}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < widget.testimonial.rating
              ? Icons.star
              : Icons.star_border,
          size: size,
          color: index < widget.testimonial.rating
              ? AppColors.warning
              : AppColors.warning.withValues(alpha: 0.3),
        );
      }),
    );
  }

  /// Badge vérifié
  Widget _buildVerifiedBadge({bool isSmall = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? AppSpacing.small : AppSpacing.medium,
        vertical: isSmall ? AppSpacing.xs : AppSpacing.small,
      ),
      decoration: BoxDecoration(
        color: AppColors.success,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified,
            size: isSmall ? 12 : 14,
            color: Colors.white,
          ),
          SizedBox(width: isSmall ? AppSpacing.xs : AppSpacing.xs),
          Text(
            'Vérifié',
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

  /// Avatar du client
  Widget _buildClientAvatar({double size = 48}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: widget.testimonial.clientAvatar != null
          ? ClipOval(
              child: Image.network(
                widget.testimonial.clientAvatar!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildAvatarFallback(size);
                },
              ),
            )
          : _buildAvatarFallback(size),
    );
  }

  /// Avatar de fallback avec initiales
  Widget _buildAvatarFallback(double size) {
    return Center(
      child: Text(
        widget.testimonial.clientInitials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Informations du client
  Widget _buildClientInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.testimonial.clientName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: _isHovered
                ? AppColors.primary
                : Theme.of(context).textTheme.titleMedium?.color,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          widget.testimonial.clientFullTitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Icon(
              Icons.work_outline,
              size: 14,
              color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.5),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              widget.testimonial.projectType ?? '',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              widget.testimonial.formattedDate,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Widget carrousel de témoignages
class TestimonialsCarousel extends StatefulWidget {
  final List<Testimonial> testimonials;
  final Function(Testimonial)? onTestimonialTap;
  final bool autoPlay;
  final Duration autoPlayDuration;

  const TestimonialsCarousel({
    super.key,
    required this.testimonials,
    this.onTestimonialTap,
    this.autoPlay = true,
    this.autoPlayDuration = const Duration(seconds: 5),
  });

  @override
  State<TestimonialsCarousel> createState() => _TestimonialsCarouselState();
}

class _TestimonialsCarouselState extends State<TestimonialsCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.autoPlay && widget.testimonials.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(widget.autoPlayDuration, (timer) {
      if (mounted && widget.testimonials.isNotEmpty) {
        final nextIndex = (_currentIndex + 1) % widget.testimonials.length;
        _pageController.animateToPage(
          nextIndex,
          duration: AppDurations.medium,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  void _resumeAutoPlay() {
    if (widget.autoPlay && widget.testimonials.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.testimonials.isEmpty) {
      return const SizedBox.shrink();
    }

    return MouseRegion(
      onEnter: (_) => _stopAutoPlay(),
      onExit: (_) => _resumeAutoPlay(),
      child: Column(
        children: [
          SizedBox(
            height: context.responsiveValue(
              mobile: 280,
              tablet: 320,
              desktop: 360,
            ),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemCount: widget.testimonials.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
                  child: TestimonialCard(
                    testimonial: widget.testimonials[index],
                    onTap: () => widget.onTestimonialTap?.call(widget.testimonials[index]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Indicateurs de page
          if (widget.testimonials.length > 1) _buildPageIndicators(),
        ],
      ),
    );
  }

  /// Indicateurs de page
  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.testimonials.length,
        (index) => GestureDetector(
          onTap: () {
            _pageController.animateToPage(
              index,
              duration: AppDurations.medium,
              curve: Curves.easeInOut,
            );
          },
          child: AnimatedContainer(
            duration: AppDurations.fast,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            width: _currentIndex == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _currentIndex == index
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget liste de témoignages
class TestimonialsList extends StatelessWidget {
  final List<Testimonial> testimonials;
  final Function(Testimonial)? onTestimonialTap;
  final bool isCompact;
  final int? maxItems;

  const TestimonialsList({
    super.key,
    required this.testimonials,
    this.onTestimonialTap,
    this.isCompact = false,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final displayTestimonials = maxItems != null
        ? testimonials.take(maxItems!).toList()
        : testimonials;

    if (Responsive.isMobile(context)) {
      return Column(
        children: displayTestimonials.map((testimonial) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.medium),
            child: TestimonialCard(
              testimonial: testimonial,
              isCompact: isCompact,
              onTap: () => onTestimonialTap?.call(testimonial),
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
          desktop: 3,
        ),
        crossAxisSpacing: AppSpacing.large,
        mainAxisSpacing: AppSpacing.large,
        childAspectRatio: context.responsiveValue(
          mobile: 0.8,
          tablet: 0.9,
          desktop: 1.0,
        ),
      ),
      itemCount: displayTestimonials.length,
      itemBuilder: (context, index) {
        return TestimonialCard(
          testimonial: displayTestimonials[index],
          isCompact: isCompact,
          onTap: () => onTestimonialTap?.call(displayTestimonials[index]),
        );
      },
    );
  }
}