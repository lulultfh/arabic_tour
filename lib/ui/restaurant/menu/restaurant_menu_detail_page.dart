import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/helper/restaurant_display_helper.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class RestaurantMenuDetailPage extends StatefulWidget {
  final RestaurantModel restaurant;
  final RestaurantMenuItemModel menuItem;
  final bool? isAdminMode;
  final VoidCallback? onBackToRestaurant;

  const RestaurantMenuDetailPage({
    super.key,
    required this.restaurant,
    required this.menuItem,
    this.isAdminMode,
    this.onBackToRestaurant,
  });

  @override
  State<RestaurantMenuDetailPage> createState() =>
      _RestaurantMenuDetailPageState();
}

class _RestaurantMenuDetailPageState extends State<RestaurantMenuDetailPage> {
  static const Color _bgColor = AppColors.pageBackground;
  static const Color _primaryGreen = AppColors.landingForest;
  static const Color _darkOliveHeader = AppColors.landingMoss;
  static const Color _darkButton = AppColors.landingInk;
  static const Color _softIconBg = AppColors.mistChip;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  late RestaurantModel _restaurant;
  late RestaurantMenuItemModel _menuItem;
  late bool _isAdmin;
  bool _isDescriptionExpanded = false;

  bool _checkSyncAdmin() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final role = authState.user.role?.trim().toLowerCase();
      if (role == 'admin') return true;
      if (role != null && role.isNotEmpty) return false;
    }

    final metaRole = Supabase
        .instance
        .client
        .auth
        .currentUser
        ?.userMetadata?['role']
        ?.toString()
        .trim()
        .toLowerCase();
    return metaRole == 'admin';
  }

  Future<void> _resolveAdminFromStorage() async {
    if (_isAdmin) return;
    const storage = FlutterSecureStorage();
    final storedRole = (await storage.read(
      key: 'user_role',
    ))?.trim().toLowerCase();
    if (storedRole == 'admin' && mounted) {
      setState(() => _isAdmin = true);
    }
  }

  @override
  void initState() {
    super.initState();
    _restaurant = widget.restaurant;
    _menuItem = widget.menuItem;
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
  }

  Future<void> _onEditMenu() async {
    if (!_isAdmin) return;
    final savedMenu = await Navigator.push<RestaurantMenuItemModel>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuFormPage(
          restaurantId: _restaurant.id,
          existingMenu: _menuItem,
        ),
      ),
    );

    if (savedMenu == null || !mounted) return;

    final updatedMenus = List<RestaurantMenuItemModel>.of(
      _restaurant.menuItems,
    );
    final idx = updatedMenus.indexWhere((m) => m.id == _menuItem.id);
    if (idx >= 0) {
      updatedMenus[idx] = savedMenu;
    }

    setState(() {
      _menuItem = savedMenu;
      _restaurant = _restaurant.copyWith(menuItems: updatedMenus);
    });

    final existingRemotePhotos = _restaurant.media
        .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
        .map(RestaurantPhotoItem.remote)
        .toList();

    context.read<RestaurantBloc>().add(
      UpdateRestaurant(_restaurant, photos: existingRemotePhotos),
    );
  }

  void _handleBackToRestaurant() {
    if (widget.onBackToRestaurant != null) {
      widget.onBackToRestaurant!();
    } else {
      Navigator.pop(context);
    }
  }

  void _showPhotoPreview(String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = l10n.localeName;
    final imageUrl = _menuItem.resolvedImageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final rawDesc = _menuItem.localizedDescription(langCode).trim();
    final restaurantName = _restaurant.localizedName(langCode);
    final description = rawDesc.isNotEmpty
        ? rawDesc
        : l10n.defaultMenuDescription(restaurantName);
    final availabilityLabel = _menuItem.isAvailable
        ? l10n.menuAvailable
        : l10n.menuSoldOut;
    final halalLabel = localizedHalalLabel(_restaurant, l10n);
    final priceText = _menuItem.price > 0
        ? _menuItem.formattedPrice
        : l10n.freePrice;

    return BlocListener<RestaurantBloc, RestaurantState>(
      listener: (context, state) {
        if (state is RestaurantLoaded &&
            state.restaurant.id == _restaurant.id) {
          final updatedItem = state.restaurant.menuItems
              .where((m) => m.id == _menuItem.id)
              .firstOrNull;
          setState(() {
            _restaurant = state.restaurant;
            if (updatedItem != null) _menuItem = updatedItem;
          });
        } else if (state is RestaurantActionSuccess &&
            ModalRoute.of(context)?.isCurrent == true) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.menuListUpdated)));
          context.read<RestaurantBloc>().add(
            FetchRestaurantById(_restaurant.id),
          );
        } else if (state is RestaurantError &&
            ModalRoute.of(context)?.isCurrent == true) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: _bgColor,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full-Bleed Hero Image (matching HotelDetailScreen)
                    SizedBox(
                      height: 310,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: hasImage
                                  ? () => _showPhotoPreview(imageUrl)
                                  : null,
                              child: hasImage
                                  ? Image.network(
                                      imageUrl,
                                      width: double.infinity,
                                      height: 310,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _heroFallbackBanner(),
                                    )
                                  : _heroFallbackBanner(),
                            ),
                          ),

                          // Top Overlay Controls
                          Positioned(
                            top: MediaQuery.of(context).padding.top + 10,
                            left: 16,
                            right: 16,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _CircleOverlayButton(
                                  icon: Icons.arrow_back,
                                  onTap: () => Navigator.of(context).maybePop(),
                                ),
                                if (_isAdmin)
                                  _CircleOverlayButton(
                                    icon: Icons.edit_outlined,
                                    tooltip: l10n.edit,
                                    onTap: _onEditMenu,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Overlapping Rounded Content Sheet
                    Transform.translate(
                      offset: const Offset(0, -20),
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: _bgColor,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title + Price Pill Badge (matching HotelDetailScreen)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    _menuItem.localizedName(langCode),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: _textDark,
                                      letterSpacing: -0.5,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _primaryGreen,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    priceText,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Compact Metadata Line (Category · Status · Halal)
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Text(
                                  _menuItem.categoryLabel(langCode),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Text(
                                  '·',
                                  style: TextStyle(color: _textMuted),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _menuItem.isAvailable
                                            ? AppColors.leafGreen
                                            : AppColors.error,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      availabilityLabel,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _menuItem.isAvailable
                                            ? _primaryGreen
                                            : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                                if (halalLabel.isNotEmpty) ...[
                                  const Text(
                                    '·',
                                    style: TextStyle(color: _textMuted),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _softIconBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      halalLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _primaryGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 22),

                            // Description Section
                            Text(
                              l10n.description,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              description,
                              maxLines: _isDescriptionExpanded ? null : 4,
                              overflow: _isDescriptionExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: _textMuted,
                                height: 1.45,
                              ),
                            ),
                            if (description.length > 130) ...[
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  setState(
                                    () => _isDescriptionExpanded =
                                        !_isDescriptionExpanded,
                                  );
                                },
                                child: Text(
                                  _isDescriptionExpanded
                                      ? l10n.showLess
                                      : l10n.readMore,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),

                            // Restaurant Card (matching Location Card in HotelDetailScreen)
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: _handleBackToRestaurant,
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(
                                          color: _softIconBg,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.storefront_outlined,
                                          size: 20,
                                          color: _primaryGreen,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              restaurantName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: _textDark,
                                              ),
                                            ),
                                            if ((_restaurant.address ?? '')
                                                .trim()
                                                .isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                _restaurant.address!.trim(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: _textMuted,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: _textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Admin Availability Toggle
                            if (_isAdmin) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      availabilityLabel,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: _textDark,
                                      ),
                                    ),
                                    Switch(
                                      value: _menuItem.isAvailable,
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: _primaryGreen,
                                      onChanged: (newValue) {
                                        context.read<RestaurantBloc>().add(
                                          ToggleMenuItemAvailability(
                                            restaurantId: _restaurant.id,
                                            menuItemId: _menuItem.id,
                                            isAvailable: newValue,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar (matching HotelDetailScreen)
            Container(
              padding: EdgeInsets.fromLTRB(
                18,
                10,
                18,
                MediaQuery.of(context).padding.bottom + 14,
              ),
              color: _bgColor,
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _handleBackToRestaurant,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkButton,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.storefront_outlined, size: 19),
                  label: Text(
                    l10n.viewRestaurant,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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

  Widget _heroFallbackBanner() {
    return Container(
      width: double.infinity,
      height: 310,
      color: _darkOliveHeader,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _CircleOverlayButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.black.withValues(alpha: 0.28),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
