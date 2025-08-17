import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';
import '../models/service.dart';
import 'service_card.dart';

/// Widget grille de services responsive
class ServicesGrid extends StatelessWidget {
  final List<Service> services;
  final int? maxItems;
  final Function(Service)? onServiceTap;
  final bool isCompact;

  const ServicesGrid({
    super.key,
    required this.services,
    this.maxItems,
    this.onServiceTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final displayServices = maxItems != null 
        ? services.take(maxItems!).toList() 
        : services;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.responsiveValue(
          mobile: 1,
          tablet: 2,
          desktop: maxItems != null && maxItems! <= 4 ? maxItems! : 4,
        ),
        crossAxisSpacing: AppSpacing.large,
        mainAxisSpacing: AppSpacing.large,
        childAspectRatio: context.responsiveValue(
          mobile: 1.2,
          tablet: 1.1,
          desktop: 1.0,
        ),
      ),
      itemCount: displayServices.length,
      itemBuilder: (context, index) {
        final service = displayServices[index];
        return ServiceCard(
          service: service,
          onTap: () => onServiceTap?.call(service),
          isCompact: isCompact,
        );
      },
    );
  }
}

/// Widget grille de services avec animation d'apparition
class AnimatedServicesGrid extends StatefulWidget {
  final List<Service> services;
  final int? maxItems;
  final Function(Service)? onServiceTap;
  final bool isCompact;

  const AnimatedServicesGrid({
    super.key,
    required this.services,
    this.maxItems,
    this.onServiceTap,
    this.isCompact = false,
  });

  @override
  State<AnimatedServicesGrid> createState() => _AnimatedServicesGridState();
}

class _AnimatedServicesGridState extends State<AnimatedServicesGrid>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    final itemCount = widget.maxItems != null 
        ? widget.services.take(widget.maxItems!).length 
        : widget.services.length;

    _controllers = List.generate(
      itemCount,
      (index) => AnimationController(
        duration: Duration(milliseconds: 300 + (index * 100)),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ));
    }).toList();

    // Démarrer les animations avec un délai
    _startAnimations();
  }

  void _startAnimations() {
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 100), () {
        if (mounted) {
          _controllers[i].forward();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayServices = widget.maxItems != null 
        ? widget.services.take(widget.maxItems!).toList() 
        : widget.services;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.responsiveValue(
          mobile: 1,
          tablet: 2,
          desktop: widget.maxItems != null && widget.maxItems! <= 4 ? widget.maxItems! : 4,
        ),
        crossAxisSpacing: AppSpacing.large,
        mainAxisSpacing: AppSpacing.large,
        childAspectRatio: context.responsiveValue(
          mobile: 1.2,
          tablet: 1.1,
          desktop: 1.0,
        ),
      ),
      itemCount: displayServices.length,
      itemBuilder: (context, index) {
        if (index >= _animations.length) {
          return const SizedBox.shrink();
        }

        final service = displayServices[index];
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Transform.scale(
              scale: _animations[index].value,
              child: Opacity(
                opacity: _animations[index].value,
                child: ServiceCard(
                  service: service,
                  onTap: () => widget.onServiceTap?.call(service),
                  isCompact: widget.isCompact,
                ),
              ),
            );
          },
        );
      },
    );
  }
}