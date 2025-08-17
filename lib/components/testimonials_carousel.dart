import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../models/testimonial.dart';
import 'testimonial_card.dart';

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

class _TestimonialsCarouselState extends State<TestimonialsCarousel>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentIndex = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );
    
    if (widget.autoPlay && widget.testimonials.isNotEmpty) {
      _startAutoPlay();
    }
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    _animationController.dispose();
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

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.testimonials.isEmpty) {
      return const Center(
        child: Text('Aucun témoignage disponible'),
      );
    }

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _animationController,
          child: Column(
            children: [
              // Carrousel principal
              SizedBox(
                height: context.responsiveValue(
                  mobile: 300,
                  tablet: 350,
                  desktop: 400,
                ),
                child: GestureDetector(
                  onPanStart: (_) => _stopAutoPlay(),
                  onPanEnd: (_) {
                    if (widget.autoPlay) {
                      _startAutoPlay();
                    }
                  },
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    itemCount: widget.testimonials.length,
                    itemBuilder: (context, index) {
                      final testimonial = widget.testimonials[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.responsiveValue(
                            mobile: AppSpacing.small,
                            tablet: AppSpacing.medium,
                            desktop: AppSpacing.large,
                          ),
                        ),
                        child: TestimonialCard(
                          testimonial: testimonial,
                          onTap: () => widget.onTestimonialTap?.call(testimonial),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: AppSpacing.large),
              
              // Indicateurs de page
              _buildPageIndicators(),
              
              const SizedBox(height: AppSpacing.medium),
              
              // Contrôles de navigation
              if (!Responsive.isMobile(context))
                _buildNavigationControls(),
            ],
          ),
        );
      },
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
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  /// Contrôles de navigation
  Widget _buildNavigationControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentIndex > 0
              ? () {
                  _pageController.previousPage(
                    duration: AppDurations.medium,
                    curve: Curves.easeInOut,
                  );
                }
              : null,
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Précédent',
        ),
        const SizedBox(width: AppSpacing.medium),
        Text(
          '${_currentIndex + 1} / ${widget.testimonials.length}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        IconButton(
          onPressed: _currentIndex < widget.testimonials.length - 1
              ? () {
                  _pageController.nextPage(
                    duration: AppDurations.medium,
                    curve: Curves.easeInOut,
                  );
                }
              : null,
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Suivant',
        ),
      ],
    );
  }
}

/// Widget carrousel horizontal simple
class HorizontalTestimonialsCarousel extends StatelessWidget {
  final List<Testimonial> testimonials;
  final Function(Testimonial)? onTestimonialTap;

  const HorizontalTestimonialsCarousel({
    super.key,
    required this.testimonials,
    this.onTestimonialTap,
  });

  @override
  Widget build(BuildContext context) {
    if (testimonials.isEmpty) {
      return const Center(
        child: Text('Aucun témoignage disponible'),
      );
    }

    return SizedBox(
      height: context.responsiveValue(
        mobile: 280,
        tablet: 320,
        desktop: 350,
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: context.responsivePadding,
        ),
        itemCount: testimonials.length,
        itemBuilder: (context, index) {
          final testimonial = testimonials[index];
          return Container(
            width: context.responsiveValue(
              mobile: 280,
              tablet: 320,
              desktop: 350,
            ),
            margin: const EdgeInsets.only(right: AppSpacing.large),
            child: TestimonialCard(
              testimonial: testimonial,
              onTap: () => onTestimonialTap?.call(testimonial),
            ),
          );
        },
      ),
    );
  }
}