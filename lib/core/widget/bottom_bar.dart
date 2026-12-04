import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/user_model.dart';
import 'package:arabic_tour/data/repositories/user_repository.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/dashboard_page.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:arabic_tour/ui/destination/destination_form_page.dart';
import 'package:arabic_tour/ui/destination/destination_page.dart';
import 'package:arabic_tour/ui/favorite/favorite_page.dart';
import 'package:arabic_tour/ui/hotel/detail_hotel.dart';
import 'package:arabic_tour/ui/hotel/form_hotel.dart';
import 'package:arabic_tour/ui/hotel/home_admin_hotel.dart';
import 'package:arabic_tour/ui/hotel/home_user_hotel.dart';
import 'package:arabic_tour/ui/prayer/prayer_page.dart';
import 'package:arabic_tour/ui/profile/profile_page.dart';
import 'package:arabic_tour/ui/qibla/qibla_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_detail_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_form_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  final bool isGuest;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
    this.isGuest = false,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int currentIndex;
  bool showBottomBar = true;
  bool isLoading = true;
  late final BottomBarController bottomBarController;
  UserModel? user;

  void toggleBottomBar(bool visible) {
    if (showBottomBar == visible) return;
    setState(() {
      showBottomBar = visible;
    });
  }

  Future<void> _showLoginPrompt() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldLogin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.loginTitle),
        content: Text(l10n.guestAccessPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.signIn),
          ),
        ],
      ),
    );

    if (shouldLogin == true && mounted) {
      await Navigator.pushNamed(context, '/login');
    }
  }

  void _openExplore({String? category, bool openSearch = false}) {
    setState(() => currentIndex = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DestinationBloc>().add(
            FetchDestinations(
              destinationType: category,
              isRefresh: true,
            ),
          );
    });
  }

  void _openPrayer() {
    setState(() => currentIndex = 2);
  }

  void _openQibla() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QiblaPage()),
    );
  }

  bool get _isAdminSync {
    final loadedRole = user?.role?.toLowerCase().trim();
    if (loadedRole == 'admin') return true;
    if (loadedRole != null && loadedRole.isNotEmpty) return false;

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final authRole = authState.user.role?.toLowerCase().trim();
      if (authRole == 'admin') return true;
      if (authRole != null && authRole.isNotEmpty) return false;
    }

    final metaRole = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['role']
        ?.toString()
        .toLowerCase()
        .trim();
    return metaRole == 'admin';
  }

  Future<bool> _resolveIsAdmin() async {
    final loadedRole = user?.role?.toLowerCase().trim();
    if (loadedRole == 'admin') return true;
    if (loadedRole != null && loadedRole.isNotEmpty) return false;

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final authRole = authState.user.role?.toLowerCase().trim();
      if (authRole == 'admin') return true;
      if (authRole != null && authRole.isNotEmpty) return false;
    }

    final metaRole = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['role']
        ?.toString()
        .toLowerCase()
        .trim();
    if (metaRole == 'admin') return true;
    if (metaRole != null && metaRole.isNotEmpty) return false;

    const storage = FlutterSecureStorage();
    final storedRole =
        (await storage.read(key: 'user_role'))?.toLowerCase().trim();
    return storedRole == 'admin';
  }

  Future<void> _openDestinationDetail(
    DestinationModel destination, {
    required bool isAdmin,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationDetailPage(
          destination: destination,
          isAdminMode: isAdmin,
        ),
      ),
    );
  }

  Future<bool?> _openDestinationForm([DestinationModel? existingDestination]) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationFormPage(destination: existingDestination),
      ),
    );
  }

  Future<void> _openRestaurantDetail(
    RestaurantModel restaurant, {
    required bool isAdmin,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantDetailPage(
          restaurant: restaurant,
          isAdminMode: isAdmin,
        ),
      ),
    );
  }

  Future<bool?> _openRestaurantForm([RestaurantModel? existingRestaurant]) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantFormPage(restaurant: existingRestaurant),
      ),
    );
  }

  Future<void> _openRestaurant() async {
    final isAdmin = await _resolveIsAdmin();
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantPage(
          isAdminMode: isAdmin,
          onOpenRestaurantForm: isAdmin ? () => _openRestaurantForm() : null,
          onRestaurantTap: (restaurant) => _openRestaurantDetail(
            restaurant,
            isAdmin: isAdmin,
          ),
        ),
      ),
    );
  }

  void _openHotelDetail(HotelModel hotel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelDetailScreen(
          hotelId: hotel.id,
          profileId: user?.id,
          initialHotel: hotel,
        ),
      ),
    );
  }

  void _openHotelForm(HotelModel? existingHotel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelFormScreen(existingHotel: existingHotel),
      ),
    );
  }

  Future<void> _openHotels() async {
    final isAdmin = await _resolveIsAdmin();
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isAdmin
            ? ManageHotelsScreen(
                onOpenHotelForm: _openHotelForm,
                onHotelTap: _openHotelDetail,
              )
            : HotelsHomeScreen(
                profileId: user?.id,
                onHotelTap: _openHotelDetail,
                onMapViewTap: () => Navigator.pushNamed(context, '/maps'),
              ),
      ),
    );
  }

  void _openMasjid() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrayerPage()),
    );
  }

  Widget _buildDashboard() {
    return DashboardPage(
      onRestrictedAction: widget.isGuest ? _showLoginPrompt : null,
      onOpenExplore: widget.isGuest ? null : _openExplore,
      onOpenDestination: widget.isGuest ? null : () => _openExplore(),
      onOpenRestaurant: widget.isGuest ? null : _openRestaurant,
      onOpenHotels: widget.isGuest ? null : _openHotels,
      onOpenMasjid: widget.isGuest ? null : _openMasjid,
      onOpenPrayer: widget.isGuest ? null : _openPrayer,
      onOpenQibla: widget.isGuest ? null : _openQibla,
      onOpenHotelDetail: widget.isGuest ? null : _openHotelDetail,
    );
  }

  Widget _buildCurrentPage() {
    final isAdmin = _isAdminSync;
    switch (currentIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return DestinationPage(
          isAdminMode: isAdmin,
          onOpenDestinationForm:
              isAdmin ? () => _openDestinationForm() : null,
          onDestinationTap: (destination) => _openDestinationDetail(
            destination,
            isAdmin: isAdmin,
          ),
        );
      case 2:
        return const PrayerPage();
      case 3:
        return const FavoritePage();
      case 4:
        return ProfilePage(
          onOpenFavorites: () => setState(() => currentIndex = 3),
        );
      default:
        return _buildDashboard();
    }
  }

  @override
  void initState() {
    super.initState();
    bottomBarController = BottomBarController();
    currentIndex = widget.isGuest ? 0 : widget.initialIndex.clamp(0, 4).toInt();
    if (widget.isGuest) {
      isLoading = false;
    } else {
      loadUser();
    }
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
    final l10n = AppLocalizations.of(context)!;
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
        child: _buildCurrentPage(),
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
              label: l10n.navHome,
              index: 0,
            ),
            _buildNavigationItem(
              icon: LucideIcons.compass,
              label: l10n.navExplore,
              index: 1,
            ),
            _buildNavigationItem(
              icon: Icons.mosque_rounded,
              label: l10n.navPrayer,
              index: 2,
            ),
            _buildNavigationItem(
              icon: LucideIcons.heart,
              label: l10n.navFavorites,
              index: 3,
            ),
            _buildNavigationItem(
              icon: LucideIcons.user,
              label: l10n.navProfile,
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
          if (widget.isGuest) {
            if (index != 0) _showLoginPrompt();
            return;
          }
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
