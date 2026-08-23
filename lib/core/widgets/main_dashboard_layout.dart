import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/users/presentation/pages/users_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/messages/presentation/pages/chat_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../injection_container.dart' as di;
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../theme/app_theme.dart';

class MainDashboardLayout extends StatefulWidget {
  const MainDashboardLayout({super.key});

  @override
  State<MainDashboardLayout> createState() => _MainDashboardLayoutState();
}

class _MainDashboardLayoutState extends State<MainDashboardLayout>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isSidebarHovered = false;

  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotificationSocket();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _initNotificationSocket() {
    final prefs = di.sl<SharedPreferences>();
    final userId = prefs.getInt('userId');
    if (userId != null) {
      context.read<NotificationProvider>().initSocket(userId);
    }
  }

  // Pages corresponding to navigation items
  final List<Widget> _pages = [
    const UsersPage(),
    const NotificationsPage(),
    const ChatPage(),
  ];

  // Navigation items data
  final List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.people_outline,
      activeIcon: Icons.people,
      title: 'Users',
      subtitle: 'Management',
    ),
    _NavItem(
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications,
      title: 'Notifications',
      subtitle: 'Alerts & Updates',
    ),
    _NavItem(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      title: 'Messages',
      subtitle: 'Conversations',
    ),
  ];

  final List<String> _pageTitles = [
    'Users Management',
    'Notifications',
    'Messages',
  ];

  void _onItemTapped(int index, bool isDrawer) {
    setState(() {
      _selectedIndex = index;
    });
    if (isDrawer) {
      Navigator.pop(context); // Close the drawer on mobile
    }
  }

  // ─── Sidebar ─────────────────────────────────────────────
  Widget _buildSidebar({required bool isDrawer}) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isSidebarHovered = true),
      onExit: (_) => setState(() => _isSidebarHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 280,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border(
            right: BorderSide(
              color: AppTheme.borderLight,
              width: 1,
            ),
          ),
          boxShadow: _isSidebarHovered && !isDrawer
              ? AppTheme.shadowMd
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Logo Area ──
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 28.0,
                horizontal: 24.0,
              ),
              child: Row(
                children: [
                  // Logo icon with gradient background
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: AppTheme.gradientRed,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Optimiza',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Dashboard',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textTertiary,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppTheme.borderLight,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Section Label ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'MAIN MENU',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textTertiary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Navigation Items ──
            ...List.generate(_navItems.length, (index) {
              return _buildNavItem(
                index: index,
                item: _navItems[index],
                isDrawer: isDrawer,
              );
            }),

            const Spacer(),

            // ── Bottom User Info ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppTheme.borderLight,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusSm,
                            ),
                          ),
                          child: const Icon(
                            Icons.logout_rounded,
                            color: AppTheme.error,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Logout',
                                style: GoogleFonts.poppins(
                                  color: AppTheme.error,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'End your session',
                                style: GoogleFonts.poppins(
                                  color: AppTheme.textTertiary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: AppTheme.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required _NavItem item,
    required bool isDrawer,
  }) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          onTap: () => _onItemTapped(index, isDrawer),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryRed.withOpacity(0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              children: [
                // Active indicator bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 3,
                  height: isSelected ? 28 : 0,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                ),
                SizedBox(width: isSelected ? 12 : 0),

                // Icon with background
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryRed
                        : AppTheme.surfaceDim,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: isSelected
                        ? Colors.white
                        : AppTheme.textTertiary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),

                // Title + subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.poppins(
                          color: isSelected
                              ? AppTheme.primaryRed
                              : AppTheme.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        item.subtitle,
                        style: GoogleFonts.poppins(
                          color: AppTheme.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                // Notification badge for notifications tab
                if (index == 1)
                  Consumer<NotificationProvider>(
                    builder: (context, notifProvider, _) {
                      if (notifProvider.unreadCount == 0) {
                        return const SizedBox.shrink();
                      }
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryRed,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusFull,
                          ),
                        ),
                        child: Text(
                          notifProvider.unreadCount > 99
                              ? '99+'
                              : '${notifProvider.unreadCount}',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Desktop Top Bar ─────────────────────────────────────
  Widget _buildDesktopTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          bottom: BorderSide(color: AppTheme.borderLight),
        ),
      ),
      child: Row(
        children: [
          // Page title + breadcrumb
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Breadcrumb
              Row(
                children: [
                  Icon(
                    Icons.home_outlined,
                    size: 14,
                    color: AppTheme.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Dashboard',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.textTertiary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.chevron_right,
                      size: 14,
                      color: AppTheme.textTertiary,
                    ),
                  ),
                  Text(
                    _pageTitles[_selectedIndex],
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.primaryRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _pageTitles[_selectedIndex],
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),

          // ── Notification Bell ──
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              final unread = notifProvider.unreadCount;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  onTap: () {
                    setState(() => _selectedIndex = 1);
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceDim,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: AppTheme.textSecondary,
                          size: 22,
                        ),
                        if (unread > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryRed,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.surface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),

          // ── User Info ──
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              final user = auth.currentUser;
              final name = user?.name ?? 'Admin User';

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              );
          },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check screen width to determine if it's Desktop or Mobile/Tablet
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Directionality(
      textDirection: TextDirection.ltr, // Enforce LTR for English Dashboard
      child: Scaffold(
        backgroundColor: AppTheme.background,
        // Only show AppBar on Mobile/Tablet since Desktop has a custom TopBar
        appBar: isDesktop
            ? null
            : AppBar(
                title: Text(
                  _pageTitles[_selectedIndex],
                  style: GoogleFonts.poppins(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: AppTheme.surface,
                iconTheme: const IconThemeData(color: AppTheme.textPrimary),
                elevation: 0,
                scrolledUnderElevation: 1,
                actions: [
                  // Notification bell with badge
                  Consumer<NotificationProvider>(
                    builder: (context, notifProvider, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_none_rounded),
                            onPressed: () {
                              setState(() => _selectedIndex = 1);
                            },
                          ),
                          if (notifProvider.unreadCount > 0)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      final user = auth.currentUser;
                      final name = user?.name ?? 'Admin User';
                      final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: CircleAvatar(
                          backgroundColor: AppTheme.primaryRed,
                          radius: 16,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
        // Drawer is only available on Mobile/Tablet
        drawer:
            isDesktop ? null : Drawer(child: _buildSidebar(isDrawer: true)),
        body: isDesktop
            ? Row(
                children: [
                  // Fixed Sidebar for Desktop
                  _buildSidebar(isDrawer: false),
                  // Main Content Area
                  Expanded(
                    child: Column(
                      children: [
                        _buildDesktopTopBar(),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: KeyedSubtree(
                              key: ValueKey(_selectedIndex),
                              child: _pages[_selectedIndex],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            // On mobile, just show the page content directly
            : _pages[_selectedIndex],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final String subtitle;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.subtitle,
  });
}
