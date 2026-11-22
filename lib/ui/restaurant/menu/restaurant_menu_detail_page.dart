import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  late RestaurantModel _restaurant;
  late RestaurantMenuItemModel _menuItem;
  late bool _isAdmin;
  int _portionCount = 1;

  bool _checkSyncAdmin() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final role = authState.user.role?.trim().toLowerCase();
      if (role == 'admin') return true;
      if (role != null && role.isNotEmpty) return false;
    }

    final metaRole = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['role']
        ?.toString()
        .trim()
        .toLowerCase();
    return metaRole == 'admin';
  }

  Future<void> _resolveAdminFromStorage() async {
    if (_isAdmin) return;
    const storage = FlutterSecureStorage();
    final storedRole =
        (await storage.read(key: 'user_role'))?.trim().toLowerCase();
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
          UpdateRestaurant(
            _restaurant,
            photos: existingRemotePhotos,
          ),
        );
  }

  String _formattedTotalPrice(AppLocalizations l10n) {
    if (_menuItem.price <= 0) return l10n.freePrice;
    final total = (_menuItem.price * _portionCount).round();
    final formatted = total.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => '.',
        );
    final symbol = _menuItem.currency.trim() == 'IDR'
        ? 'Rp '
        : '${_menuItem.currency.trim()} ';
    return '$symbol$formatted';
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
    final description = _menuItem.localizedDescription(langCode);
    final restaurantName = _restaurant.localizedName(langCode);
    final availabilityLabel =
        _menuItem.isAvailable ? l10n.menuAvailable : l10n.menuSoldOut;

    return BlocListener<RestaurantBloc, RestaurantState>(
      listener: (context, state) {
        if (state is RestaurantLoaded && state.restaurant.id == _restaurant.id) {
          final updatedItem = state.restaurant.menuItems
              .where((m) => m.id == _menuItem.id)
              .firstOrNull;
          setState(() {
            _restaurant = state.restaurant;
            if (updatedItem != null) _menuItem = updatedItem;
          });
        } else if (state is RestaurantActionSuccess &&
            ModalRoute.of(context)?.isCurrent == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Menu berhasil diperbarui')),
          );
          context.read<RestaurantBloc>().add(
                FetchRestaurantById(_restaurant.id),
              );
        } else if (state is RestaurantError &&
            ModalRoute.of(context)?.isCurrent == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F1EF),
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 20, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFF7A4341),
                            size: 26,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            restaurantName,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF7A4341),
                            ),
                          ),
                        ),
                        if (_isAdmin)
                          IconButton(
                            tooltip: 'Edit Menu',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF7A4341),
                              size: 23,
                            ),
                            onPressed: _onEditMenu,
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: imageUrl != null
                          ? () => _showPhotoPreview(imageUrl)
                          : null,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.white,
                            width: 5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7A4341)
                                  .withValues(alpha: 0.18),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: (imageUrl != null && imageUrl.isNotEmpty)
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _dishFallback(),
                                )
                              : _dishFallback(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              _menuItem.localizedName(langCode),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2B1817),
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _restaurant.isCertifiedHalal
                                  ? const Color(0xFF1E8E3E)
                                      .withValues(alpha: 0.12)
                                  : const Color(0xFF7A4341)
                                      .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _restaurant.isCertifiedHalal
                                  ? Icons.verified_rounded
                                  : Icons.restaurant_menu_rounded,
                              color: _restaurant.isCertifiedHalal
                                  ? const Color(0xFF1E8E3E)
                                  : const Color(0xFF7A4341),
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF7A4341),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _menuItem.isAvailable
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFFF87171),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _menuItem.categoryLabel(langCode),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              availabilityLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_restaurant.halalLabel.isNotEmpty) ...[
                              const Text(
                                '  •  ',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  _restaurant.halalLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: 12),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: Color(0xFFFFD700),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _restaurant.isOpenNow
                                      ? l10n.restaurantOpenShort
                                      : l10n.restaurantClosedShort,
                                  style: const TextStyle(
                                    color: Color(0xFFFFD700),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Divider(
                          color: Colors.white.withValues(alpha: 0.18),
                          height: 24,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  description.isNotEmpty
                                      ? description
                                      : l10n.defaultMenuDescription(
                                          restaurantName,
                                        ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  [
                                    l10n.servedAtRestaurant(restaurantName),
                                    if ((_restaurant.address ?? '')
                                        .trim()
                                        .isNotEmpty)
                                      _restaurant.address!.trim(),
                                    _restaurant.todayHoursText,
                                  ].join(' • '),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (!_isAdmin &&
                                  _portionCount > 1 &&
                                  _menuItem.price > 0)
                                Text(
                                  l10n.portionTimesPrice(
                                    _portionCount,
                                    _menuItem.formattedPrice,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              Text(
                                _formattedTotalPrice(l10n),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            if (_isAdmin)
                              Container(
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.white54),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      availabilityLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Switch(
                                      value: _menuItem.isAvailable,
                                      activeTrackColor: AppColors.mediumBrown,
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
                              )
                            else
                              Container(
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.remove_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      onPressed: _portionCount > 1
                                          ? () =>
                                              setState(() => _portionCount--)
                                          : null,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        '$_portionCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          setState(() => _portionCount++),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (widget.onBackToRestaurant != null) {
                                      widget.onBackToRestaurant!();
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF9A8A6),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: Text(
                                    l10n.viewRestaurant,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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

  Widget _dishFallback() {
    return Container(
      color: const Color(0xFF7A4341).withValues(alpha: 0.12),
      child: const Icon(
        Icons.fastfood_rounded,
        size: 72,
        color: Color(0xFF7A4341),
      ),
    );
  }
}