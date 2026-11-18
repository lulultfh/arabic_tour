import 'package:arabic_tour/ui/destination/destination_page.dart';
import 'package:arabic_tour/ui/favorite/favorite_page.dart';
import 'package:arabic_tour/ui/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/user_model.dart';
import 'package:arabic_tour/data/repositories/user_repository.dart';
import 'package:arabic_tour/ui/dashboard_page.dart';
import 'package:arabic_tour/ui/prayer/prayer_page.dart';


class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int currentIndex;
  bool showBottomBar = true;
  bool isLoading = true;
  late final BottomBarController bottomBarController;
  UserModel? user;
  final List<Widget> pages = const [
    DashboardPage(),
    DestinationPage(),
    PrayerPage(),
    FavoritePage(),
    ProfilePage()
  ];

  void toggleBottomBar(bool visible) {
    if (showBottomBar == visible) return;
    setState(() {
      showBottomBar = visible;
    });
  }

  @override
  void initState() {
    super.initState();
    bottomBarController = BottomBarController();
    currentIndex = widget.initialIndex.clamp(0, 0).toInt();
    loadUser();
  }

  @override
  void dispose() {
    bottomBarController.dispose();
    super.dispose();
  }

  Future<void> loadUser() async {
    try {
      final currentUser = await AuthRepository().getCurrentUser();
      if (currentUser == null) {
        throw Exception("User tidak ditemukan");
      }
      user = currentUser;
    } catch (e) {
      debugPrint("LOAD USER ERROR: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BottomBar(
      width: MediaQuery.of(context).size.width - 32,
      borderRadius: BorderRadius.circular(99),
      offset: 16,
      controller: bottomBarController,
      showIcon: false,
      barColor: Colors.transparent,
      onVisibilityChanged: (visible) {
        if (mounted && showBottomBar != visible) {
          setState(() => showBottomBar = visible);
        }
      },
      body: (context, scrollController) =>
          NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.direction == ScrollDirection.reverse) {
                bottomBarController.hide();
              } else if (notification.direction == ScrollDirection.forward) {
                bottomBarController.show();
              }
              return false;
            },
            child: pages[currentIndex],
          ),
      child: AnimatedContainer(
        height: 72,
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavigationItem(
              icon: LucideIcons.home,
              label: 'Home',
              index: 0,
            ),
            _buildNavigationItem(
              icon: LucideIcons.compass,
              label: 'Explore',
              index: 1,
            ),
            _buildNavigationItem(
              icon: Icons.mosque_rounded,
              label: 'Prayer',
              index: 2,
            ),
            _buildNavigationItem(
              icon: LucideIcons.heart,
              label: 'Favorite',
              index: 3,
            ),
            _buildNavigationItem(
              icon: LucideIcons.user,
              label: 'Profile',
              index: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : AppColors.earthTan;

    return Expanded(
      child: InkWell(
        onTap: () {
          if (currentIndex == index) return;
          setState(() => currentIndex = index);
        },
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 23),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
