import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/responsive.dart';

/// Widget de navigation principal de l'application
class Navbar extends StatefulWidget implements PreferredSizeWidget {
  final String? currentRoute;

  const Navbar({
    super.key,
    this.currentRoute,
  });

  @override
  State<Navbar> createState() => _NavbarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _NavbarState extends State<Navbar> {
  bool _isDrawerOpen = false;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.95),
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      leading: Responsive.isMobile(context)
          ? IconButton(
              icon: AnimatedRotation(
                turns: _isDrawerOpen ? 0.5 : 0,
                duration: AppDurations.fast,
                child: const Icon(Icons.menu),
              ),
              onPressed: () {
                setState(() {
                  _isDrawerOpen = !_isDrawerOpen;
                });
                Scaffold.of(context).openDrawer();
              },
            )
          : null,
      automaticallyImplyLeading: false,
      title: _buildLogo(),
      actions: Responsive.isMobile(context)
          ? _buildMobileActions()
          : _buildDesktopActions(),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.95),
              Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.85),
            ],
          ),
        ),
      ),
    );
  }

  /// Logo de l'application
  Widget _buildLogo() {
    return GestureDetector(
      onTap: () => _navigateTo(context, '/'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.small),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: const Icon(
              Icons.rocket_launch,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          if (!Responsive.isMobile(context) || MediaQuery.of(context).size.width > 350)
            Text(
              AppText.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }

  /// Actions pour mobile
  List<Widget> _buildMobileActions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      IconButton(
        icon: Icon(
          isDark ? Icons.light_mode : Icons.dark_mode,
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
        onPressed: () {
          // TODO: Implémenter le toggle de thème via Provider
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Changement de thème à implémenter'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        tooltip: isDark ? 'Mode clair' : 'Mode sombre',
      ),
    ];
  }

  /// Actions pour desktop
  List<Widget> _buildDesktopActions() {
    return [
      _buildNavItem(AppText.navHome, '/', Icons.home_outlined),
      _buildNavItem(AppText.navServices, '/services', Icons.build_outlined),
      _buildNavItem(AppText.navAbout, '/about', Icons.info_outlined),
      _buildNavItem(AppText.navContact, '/contact', Icons.contact_mail_outlined),
      const SizedBox(width: AppSpacing.medium),
      
      // Toggle theme
      IconButton(
        icon: Icon(
          Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.textPrimary,
        ),
        onPressed: () {
          // TODO: Implémenter le toggle de thème via Provider
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Changement de thème à implémenter'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        tooltip: Theme.of(context).brightness == Brightness.dark ? 'Mode clair' : 'Mode sombre',
      ),
      
      const SizedBox(width: AppSpacing.small),
      
      // Login button
      _buildLoginButton(),
      
      const SizedBox(width: AppSpacing.medium),
    ];
  }

  /// Item de navigation pour desktop
  Widget _buildNavItem(String title, String route, IconData icon) {
    final isActive = widget.currentRoute == route;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: TextButton.icon(
        onPressed: () => _navigateTo(context, route),
        icon: Icon(
          icon,
          size: 18,
          color: isActive
              ? AppColors.primary
              : (Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : AppColors.textSecondary),
        ),
        label: Text(
          title,
          style: TextStyle(
            color: isActive
                ? AppColors.primary
                : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.white70
                    : AppColors.textSecondary),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.medium,
            vertical: AppSpacing.small,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.small),
          ),
          backgroundColor: isActive
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
        ),
      ),
    );
  }

  /// Bouton de connexion
  Widget _buildLoginButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () => _navigateTo(context, '/login'),
        icon: const Icon(
          Icons.person_outline,
          size: 18,
          color: Colors.white,
        ),
        label: const Text(
          AppText.navLogin,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.large,
            vertical: AppSpacing.small,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
    );
  }

  /// Navigation vers une route
  void _navigateTo(BuildContext context, String route) {
    if (widget.currentRoute != route) {
      Navigator.pushNamed(context, route);
    }
  }
}

/// Drawer pour mobile
class MobileDrawer extends StatelessWidget {
  final String? currentRoute;
  final VoidCallback? onThemeToggle;
  final bool isDarkMode;

  const MobileDrawer({
    super.key,
    this.currentRoute,
    this.onThemeToggle,
    this.isDarkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            // Header du drawer
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.large),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.small),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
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
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    AppText.tagline,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            
            // Navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
                children: [
                  _buildDrawerItem(
                    context,
                    AppText.navHome,
                    '/',
                    Icons.home_outlined,
                  ),
                  _buildDrawerItem(
                    context,
                    AppText.navServices,
                    '/services',
                    Icons.build_outlined,
                  ),
                  _buildDrawerItem(
                    context,
                    AppText.navAbout,
                    '/about',
                    Icons.info_outlined,
                  ),
                  _buildDrawerItem(
                    context,
                    AppText.navContact,
                    '/contact',
                    Icons.contact_mail_outlined,
                  ),
                  const Divider(height: AppSpacing.xl),
                  _buildDrawerItem(
                    context,
                    AppText.navLogin,
                    '/login',
                    Icons.person_outline,
                    isSpecial: true,
                  ),
                ],
              ),
            ),
            
            // Footer du drawer
            Container(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mode ${isDarkMode ? 'sombre' : 'clair'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Switch(
                    value: isDarkMode,
                    onChanged: (_) => onThemeToggle?.call(),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Item du drawer
  Widget _buildDrawerItem(
    BuildContext context,
    String title,
    String route,
    IconData icon, {
    bool isSpecial = false,
  }) {
    final isActive = currentRoute == route;
    
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive
              ? AppColors.primary
              : (isSpecial
                  ? AppColors.accent
                  : Theme.of(context).iconTheme.color),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isActive
                ? AppColors.primary
                : (isSpecial
                    ? AppColors.accent
                    : Theme.of(context).textTheme.bodyLarge?.color),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onTap: () {
          Navigator.pop(context); // Fermer le drawer
          if (currentRoute != route) {
            Navigator.pushNamed(context, route);
          }
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
    );
  }
}