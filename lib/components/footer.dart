import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';

/// Widget Footer de l'application
class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Responsive.isMobile(context)
          ? _buildMobileFooter(context)
          : _buildDesktopFooter(context),
    );
  }

  /// Footer pour mobile
  Widget _buildMobileFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        children: [
          // Logo et description
          _buildBrandSection(context),
          const SizedBox(height: AppSpacing.xl),
          
          // Liens rapides
          _buildQuickLinks(context),
          const SizedBox(height: AppSpacing.large),
          
          // Services
          _buildServicesSection(context),
          const SizedBox(height: AppSpacing.large),
          
          // Contact
          _buildContactSection(context),
          const SizedBox(height: AppSpacing.large),
          
          // Réseaux sociaux
          _buildSocialMedia(context),
          const SizedBox(height: AppSpacing.xl),
          
          // Copyright
          _buildCopyright(context),
        ],
      ),
    );
  }

  /// Footer pour desktop
  Widget _buildDesktopFooter(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.responsiveValue(
          context: context,
          mobile: AppSpacing.medium,
          tablet: AppSpacing.xl,
          desktop: AppSpacing.xxxl,
        ),
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand section (40%)
              Expanded(
                flex: 4,
                child: _buildBrandSection(context),
              ),
              const SizedBox(width: AppSpacing.xl),
              
              // Quick links (20%)
              Expanded(
                flex: 2,
                child: _buildQuickLinks(context),
              ),
              const SizedBox(width: AppSpacing.large),
              
              // Services (20%)
              Expanded(
                flex: 2,
                child: _buildServicesSection(context),
              ),
              const SizedBox(width: AppSpacing.large),
              
              // Contact (20%)
              Expanded(
                flex: 2,
                child: _buildContactSection(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          
          // Divider
          Divider(
            color: Colors.white.withValues(alpha: 0.2),
            thickness: 1,
          ),
          const SizedBox(height: AppSpacing.large),
          
          // Bottom row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCopyright(context),
              _buildSocialMedia(context),
            ],
          ),
        ],
      ),
    );
  }

  /// Section marque et description
  Widget _buildBrandSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.small),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: const Icon(
                Icons.rocket_launch,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Text(
              AppText.appName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        
        // Description
        Text(
          AppText.footerDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            height: 1.6,
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        
        // Newsletter
        if (!Responsive.isMobile(context)) _buildNewsletterSignup(context),
      ],
    );
  }

  /// Liens rapides
  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Navigation',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        _buildFooterLink(context, AppText.navHome, '/'),
        _buildFooterLink(context, AppText.navServices, '/services'),
        _buildFooterLink(context, AppText.navAbout, '/about'),
        _buildFooterLink(context, AppText.navContact, '/contact'),
        _buildFooterLink(context, 'Blog', '/blog'),
      ],
    );
  }

  /// Section services
  Widget _buildServicesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Services',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        _buildFooterLink(context, 'Développement Web', '/services/web'),
        _buildFooterLink(context, 'Applications Mobile', '/services/mobile'),
        _buildFooterLink(context, 'Consulting IT', '/services/consulting'),
        _buildFooterLink(context, 'Support Technique', '/services/support'),
      ],
    );
  }

  /// Section contact
  Widget _buildContactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        _buildContactItem(
          context,
          Icons.email_outlined,
          'contact@startup-vitrine.com',
        ),
        _buildContactItem(
          context,
          Icons.phone_outlined,
          '+221 77 123 45 67',
        ),
        _buildContactItem(
          context,
          Icons.location_on_outlined,
          'Dakar, Sénégal',
        ),
        _buildContactItem(
          context,
          Icons.access_time_outlined,
          'Lun-Ven: 8h-18h',
        ),
      ],
    );
  }

  /// Lien du footer
  Widget _buildFooterLink(BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.small),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
            height: 1.5,
          ),
        ),
      ),
    );
  }

  /// Item de contact
  Widget _buildContactItem(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.small),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.white.withValues(alpha: 0.7),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Réseaux sociaux
  Widget _buildSocialMedia(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSocialIcon(context, Icons.facebook, 'https://facebook.com'),
        const SizedBox(width: AppSpacing.medium),
        _buildSocialIcon(context, Icons.link, 'https://linkedin.com'),
        const SizedBox(width: AppSpacing.medium),
        _buildSocialIcon(context, Icons.alternate_email, 'https://twitter.com'),
        const SizedBox(width: AppSpacing.medium),
        _buildSocialIcon(context, Icons.camera_alt, 'https://instagram.com'),
      ],
    );
  }

  /// Icône de réseau social
  Widget _buildSocialIcon(BuildContext context, IconData icon, String url) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: IconButton(
        onPressed: () {
          // TODO: Ouvrir l'URL
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ouverture de $url'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        icon: Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.8),
          size: 20,
        ),
        tooltip: 'Suivez-nous',
      ),
    );
  }

  /// Newsletter signup
  Widget _buildNewsletterSignup(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Newsletter',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Restez informé de nos dernières actualités',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Votre email',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: const BorderSide(
                        color: Colors.white,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Inscription à la newsletter réussie !'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                    vertical: AppSpacing.small,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Copyright
  Widget _buildCopyright(BuildContext context) {
    return Text(
      '© ${DateTime.now().year} ${AppText.appName}. Tous droits réservés.',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Colors.white.withValues(alpha: 0.7),
      ),
      textAlign: Responsive.isMobile(context) ? TextAlign.center : TextAlign.left,
    );
  }
}