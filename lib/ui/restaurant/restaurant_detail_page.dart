import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/restaurant_display_helper.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/rating_section.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_detail_page.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_list_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:url_launcher/url_launcher.dart';

class RestaurantDetailPage extends StatefulWidget {
  final RestaurantModel restaurant;
  final bool? isAdminMode;

  const RestaurantDetailPage({
    super.key,
    required this.restaurant,
    this.isAdminMode,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  static const Color _bgColor = AppColors.pageBackground;
  static const Color _primaryGreen = AppColors.landingForest;
  static const Color _darkButton = AppColors.landingInk;
  static const Color _softIconBg = AppColors.mistChip;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  late final PageController _pageController;
  late RestaurantModel _restaurant;
  late bool _isAdmin;

  int _currentPhotoIndex = 0;
  bool _isAboutExpanded = false;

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
    _pageController = PageController();
    _restaurant = widget.restaurant;
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    unawaited(_recordHistory());
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
    context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
  }

  Future<void> _recordHistory() async {
    try {
      final lang = context.read<LanguageBloc>().state.locale.languageCode;
      await AppHistoryService.recordVisit(
        targetType: 'restaurant',
        targetId: _restaurant.id,
        title: _restaurant.localizedName(lang),
      );
    } catch (error) {
      debugPrint('RECORD RESTAURANT HISTORY ERROR: $error');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _hasValidRestaurantCoords =>
      _restaurant.latitude != null && _restaurant.longitude != null;

  LatLng get _restaurantPoint => LatLng(
    _restaurant.latitude ?? -7.7956,
    _restaurant.longitude ?? 110.3695,
  );

  List<String> _resolvePhotos(RestaurantModel resto) {
    if (resto.galleryImageUrls.isNotEmpty) return resto.galleryImageUrls;
    final primary = resto.primaryImageUrl;
    if (primary != null && primary.trim().isNotEmpty) return [primary.trim()];
    return const [];
  }

  Future<void> _onEditRestaurant() async {
    if (!_isAdmin) return;
    final isUpdated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantFormPage(restaurant: _restaurant),
      ),
    );

    if (isUpdated == true && mounted) {
      context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
      context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
    }
  }

  void _shareRestaurant(BuildContext context, String restoName) {
    final l10n = AppLocalizations.of(context)!;
    final halalLabel = localizedHalalLabel(_restaurant, l10n);
    final hoursText = localizedRestaurantHours(_restaurant, l10n);
    final details = [
      restoName,
      if (halalLabel.isNotEmpty) halalLabel,
      if (hoursText.isNotEmpty) hoursText,
    ].join(' · ');

    Clipboard.setData(ClipboardData(text: details));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _primaryGreen,
          content: Text(l10n.restaurantCopiedToClipboard(restoName)),
        ),
      );
  }

  Future<void> _openDirections(
    BuildContext context,
    String langCode,
    AppLocalizations l10n,
  ) async {
    final restoName = _restaurant.localizedName(langCode);

    if (!_hasValidRestaurantCoords) {
      final fallbackUrl = _restaurant.navigationUrl;
      if (fallbackUrl != null && fallbackUrl.trim().isNotEmpty) {
        final uri = Uri.tryParse(fallbackUrl.trim());
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.errorInvalidLocation)));
      }
      return;
    }

    final halalLabel = localizedHalalLabel(_restaurant, l10n);
    final hoursText = localizedRestaurantHours(_restaurant, l10n);
    final subtitle = [
      if (halalLabel.isNotEmpty) halalLabel,
      if (hoursText.isNotEmpty) hoursText,
    ].join(' · ');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _RestaurantOsmDirectionsPage(
          destination: _restaurantPoint,
          destinationTitle: restoName,
          destinationSubtitle: subtitle,
        ),
      ),
    );
  }

  Future<void> _openAllMenuPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuListPage(
          restaurant: _restaurant,
          isAdminMode: _isAdmin,
        ),
      ),
    );

    if (mounted) {
      context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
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
    final langCode = context
        .watch<LanguageBloc>()
        .state
        .locale
        .languageCode
        .toLowerCase();
    final isFavorite = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(_restaurant.id),
    );

    final photos = _resolvePhotos(_restaurant);
    final totalPhotos = photos.isNotEmpty ? photos.length : 1;
    final restoName = _restaurant.localizedName(langCode);
    final descriptionText = _restaurant.localizedDescription(langCode).trim();
    final localizedHalal = localizedHalalLabel(_restaurant, l10n);
    final halalText = localizedHalal.isNotEmpty
        ? localizedHalal
        : l10n.halalChip;
    final hoursText = localizedRestaurantHours(_restaurant, l10n);
    final menuItems = _restaurant.menuItems;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (widget.isAdminMode != null) return;
            if (authState is Authenticated) {
              final isAdmin =
                  authState.user.role?.trim().toLowerCase() == 'admin';
              if (isAdmin != _isAdmin) {
                setState(() => _isAdmin = isAdmin);
              }
            }
          },
        ),
        BlocListener<FavoriteBloc, FavoriteState>(
          listenWhen: (prev, curr) =>
              curr.error != null && prev.error != curr.error,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(AppErrorMessage.from(state.error!, l10n)),
                ),
              );
          },
        ),
        BlocListener<RestaurantBloc, RestaurantState>(
          listener: (context, state) {
            if (state is RestaurantLoaded &&
                state.restaurant.id == _restaurant.id) {
              setState(() {
                _restaurant = state.restaurant;
                if (_currentPhotoIndex >=
                    _resolvePhotos(state.restaurant).length) {
                  _currentPhotoIndex = 0;
                }
              });
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: _bgColor,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Photo Carousel (gaya HotelDetailScreen)
                    SizedBox(
                      height: 310,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: _pageController,
                            itemCount: totalPhotos,
                            onPageChanged: (index) {
                              setState(() => _currentPhotoIndex = index);
                            },
                            itemBuilder: (_, index) {
                              if (photos.isNotEmpty) {
                                return GestureDetector(
                                  onTap: () => _showPhotoPreview(photos[index]),
                                  child: Image.network(
                                    photos[index],
                                    width: double.infinity,
                                    height: 310,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const _HeroFallbackBanner(),
                                  ),
                                );
                              }
                              return const _HeroFallbackBanner();
                            },
                          ),

                          // Top Overlay Action Buttons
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
                                Row(
                                  children: [
                                    _CircleOverlayButton(
                                      icon: Icons.share_outlined,
                                      onTap: () =>
                                          _shareRestaurant(context, restoName),
                                    ),
                                    const SizedBox(width: 10),
                                    _CircleOverlayButton(
                                      icon: isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      iconColor: isFavorite
                                          ? AppColors.error
                                          : Colors.white,
                                      onTap: () {
                                        context.read<FavoriteBloc>().add(
                                          ToggleFavorite(_restaurant),
                                        );
                                      },
                                    ),
                                    if (_isAdmin) ...[
                                      const SizedBox(width: 10),
                                      _CircleOverlayButton(
                                        icon: Icons.edit_outlined,
                                        onTap: _onEditRestaurant,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Page Indicator Dots
                          Positioned(
                            left: 20,
                            bottom: 26,
                            child: Row(
                              children: List.generate(totalPhotos, (idx) {
                                final isActive = idx == _currentPhotoIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: isActive ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                );
                              }),
                            ),
                          ),

                          // Photo Counter Pill
                          Positioned(
                            right: 16,
                            bottom: 24,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${_currentPhotoIndex + 1}/$totalPhotos',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Rounded Content Sheet on _bgColor
                    Transform.translate(
                      offset: const Offset(0, -16),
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
                            // Title + Halal Status Badge
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    restoName,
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
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _restaurant.isCertifiedHalal
                                        ? AppColors.leafGreen
                                        : _primaryGreen,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _restaurant.isCertifiedHalal
                                            ? Icons.verified_rounded
                                            : Icons.restaurant_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        halalText,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Rating + Opening Hours Row
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 17,
                                  color: AppColors.warmOrange,
                                ),
                                Text(
                                  '${_restaurant.ratingAvg.toStringAsFixed(1)} (${_restaurant.reviewCount})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),
                                const Text(
                                  '·',
                                  style: TextStyle(color: _textMuted),
                                ),
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 15,
                                  color: _primaryGreen,
                                ),
                                Text(
                                  hoursText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Info Cards (gaya 2-kolom HotelDetailScreen)
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoHighlightCard(
                                    icon: Icons.access_time_rounded,
                                    title: l10n.openingHours,
                                    subtitle: hoursText,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _InfoHighlightCard(
                                    icon: _restaurant.isCertifiedHalal
                                        ? Icons.verified_outlined
                                        : Icons.restaurant_menu_outlined,
                                    title: l10n.halalGuarantee,
                                    subtitle: halalText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // About / Description Section
                            Text(
                              l10n.aboutSectionTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              descriptionText.isNotEmpty &&
                                      descriptionText != '-'
                                  ? descriptionText
                                  : l10n.description,
                              maxLines: _isAboutExpanded ? null : 3,
                              overflow: _isAboutExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: _textMuted,
                                height: 1.45,
                              ),
                            ),
                            if (descriptionText.length > 110) ...[
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  setState(
                                    () => _isAboutExpanded = !_isAboutExpanded,
                                  );
                                },
                                child: Text(
                                  _isAboutExpanded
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

                            // Rating Card
                            RatingSectionCard(
                              target: RatingTarget.restaurant,
                              targetId: _restaurant.id,
                              itemName: restoName,
                              initialRatingAvg: _restaurant.ratingAvg,
                              initialReviewCount: _restaurant.reviewCount,
                              onRatingUpdated: (_) {
                                context.read<RestaurantBloc>().add(
                                  FetchRestaurantById(_restaurant.id),
                                );
                              },
                            ),
                            const SizedBox(height: 22),

                            // Section Menu Restoran yang Lebih Menarik
                            _RestaurantMenuShowcaseSection(
                              restaurant: _restaurant,
                              menuItems: menuItems,
                              langCode: langCode,
                              isAdmin: _isAdmin,
                              l10n: l10n,
                              onOpenAllMenu: _openAllMenuPage,
                              onTapMenuItem: (item) async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RestaurantMenuDetailPage(
                                      restaurant: _restaurant,
                                      menuItem: item,
                                      isAdminMode: _isAdmin,
                                    ),
                                  ),
                                );
                                if (mounted) {
                                  context.read<RestaurantBloc>().add(
                                    FetchRestaurantById(_restaurant.id),
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: 18),

                            // Location / Route Card (sama seperti HotelDetailScreen)
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () =>
                                    _openDirections(context, langCode, l10n),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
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
                                          Icons.location_on_outlined,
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
                                              restoName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: _textMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              l10n.viewRouteOnMap,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: _textDark,
                                              ),
                                            ),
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
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom CTA Button (Get Directions - identik dengan HotelDetailScreen)
            Container(
              padding: EdgeInsets.fromLTRB(
                18,
                10,
                18,
                MediaQuery.of(context).padding.bottom + 14,
              ),
              color: _bgColor,
              child: PrimaryButton(
                text: l10n.getDirections,
                icon: Icons.directions_outlined,
                backgroundColor: _darkButton,
                textColor: Colors.white,
                borderRadius: 999,
                onPressed: () => _openDirections(context, langCode, l10n),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section Menu Restoran dengan tampilan visual kuliner yang menonjol
class _RestaurantMenuShowcaseSection extends StatelessWidget {
  final RestaurantModel restaurant;
  final List<dynamic> menuItems;
  final String langCode;
  final bool isAdmin;
  final AppLocalizations l10n;
  final VoidCallback onOpenAllMenu;
  final ValueChanged<dynamic> onTapMenuItem;

  const _RestaurantMenuShowcaseSection({
    required this.restaurant,
    required this.menuItems,
    required this.langCode,
    required this.isAdmin,
    required this.l10n,
    required this.onOpenAllMenu,
    required this.onTapMenuItem,
  });

  static const Color _primaryGreen = AppColors.landingForest;
  static const Color _softIconBg = AppColors.mistChip;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  @override
  Widget build(BuildContext context) {
    final previewItems = menuItems.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.softBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.landingForest.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Menu Restoran
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _softIconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: _primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.restaurantMenuTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _primaryGreen,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${menuItems.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      menuItems.isEmpty
                          ? l10n.noMenuForRestaurant
                          : l10n.restaurantMenuTagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: _textMuted),
                    ),
                  ],
                ),
              ),
              if (menuItems.isNotEmpty || isAdmin) ...[
                const SizedBox(width: 8),
                Material(
                  color: _softIconBg,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onOpenAllMenu,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isAdmin ? l10n.manageMenu : l10n.seeAll,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: _primaryGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 14),

          if (menuItems.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.pageBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: _softIconBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.no_meals_outlined,
                      color: _primaryGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.noMenuForRestaurant,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textMuted,
                    ),
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: onOpenAllMenu,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.manageMenu),
                    ),
                  ],
                ],
              ),
            )
          else ...[
            // Daftar Kartu Menu Pilihan
            ...List.generate(previewItems.length, (index) {
              final item = previewItems[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == previewItems.length - 1 ? 0 : 10,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.pageBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.softBorder),
                  ),
                  child: RestaurantMenuHorizontalCard(
                    menuItem: item,
                    restaurant: restaurant,
                    langCode: langCode,
                    onTap: () => onTapMenuItem(item),
                  ),
                ),
              );
            }),

            const SizedBox(height: 14),

            // CTA Button Eksplor Semua Menu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenAllMenu,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(
                  isAdmin
                      ? l10n.manageAllMenuWithCount(menuItems.length)
                      : l10n.viewAllMenuWithCount(menuItems.length),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RestaurantOsmDirectionsPage extends StatefulWidget {
  final LatLng destination;
  final String destinationTitle;
  final String destinationSubtitle;

  const _RestaurantOsmDirectionsPage({
    required this.destination,
    required this.destinationTitle,
    required this.destinationSubtitle,
  });

  @override
  State<_RestaurantOsmDirectionsPage> createState() =>
      _RestaurantOsmDirectionsPageState();
}

class _RestaurantOsmDirectionsPageState
    extends State<_RestaurantOsmDirectionsPage> {
  static const Color _primaryGreen = AppColors.landingForest;
  static const Color _altRouteColor = AppColors.mutedText;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSubscription;

  LatLng? _origin;
  List<OsmRouteOption> _routes = const [];
  int _selectedRouteIndex = 0;
  bool _isLoadingRoute = true;
  bool _isLiveTracking = false;
  String? _routeError;

  @override
  void initState() {
    super.initState();
    _initOriginAndFetchRoutes();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _ensureLocationPermission() async {
    final l10n = AppLocalizations.of(context)!;
    if (!await Geolocator.isLocationServiceEnabled()) {
      _snack(l10n.gpsServiceDisabled);
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack(l10n.locationPermissionDenied);
      return false;
    }
    return true;
  }

  Future<void> _initOriginAndFetchRoutes() async {
    setState(() {
      _isLoadingRoute = true;
      _routeError = null;
    });

    try {
      final mapsBloc = context.read<MapsBloc>();
      final currentState = mapsBloc.state;

      if (currentState is MapsLoadSuccess) {
        await _fetchOsmRoutes(currentState.userLocation);
        return;
      }

      mapsBloc.add(const LoadMapsData());
      final resolvedState = await mapsBloc.stream
          .firstWhere((s) => s is MapsLoadSuccess || s is MapsLoadFailure)
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      if (resolvedState is MapsLoadSuccess) {
        await _fetchOsmRoutes(resolvedState.userLocation);
        return;
      }
    } catch (_) {
      // Fallback ke Geolocator langsung jika MapsBloc belum siap / timeout
    }

    await _fallbackGeolocatorAndFetch();
  }

  Future<void> _fallbackGeolocatorAndFetch() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _isLoadingRoute = false;
          _routeError = l10n.gpsServiceDisabled;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _isLoadingRoute = false;
          _routeError = l10n.locationPermissionDenied;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      await _fetchOsmRoutes(LatLng(pos.latitude, pos.longitude));
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _isLoadingRoute = false;
        _routeError = l10n.currentLocationError;
      });
    }
  }

  Future<void> _fetchOsmRoutes(LatLng origin) async {
    try {
      final routes = await OsmRoutingService.getRoutes(
        origin: origin,
        destination: widget.destination,
      );

      if (!mounted) return;
      setState(() {
        _origin = origin;
        _routes = routes;
        _selectedRouteIndex = 0;
        _isLoadingRoute = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fitCameraToRoute();
      });
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _origin = origin;
        _isLoadingRoute = false;
        _routeError = l10n.osmRouteLoadError(e.toString());
      });
    }
  }

  Future<void> _startTracking() async {
    if (_isLoadingRoute || _routes.isEmpty) return;
    if (!await _ensureLocationPermission() || !mounted) return;

    setState(() => _isLiveTracking = true);
    if (_origin != null) {
      _mapController.move(_origin!, 17.0);
    }

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen(
      (Position pos) async {
        if (!mounted || !_isLiveTracking) return;
        final current = LatLng(pos.latitude, pos.longitude);

        setState(() => _origin = current);
        _mapController.move(current, 17.0);

        final routes = await OsmRoutingService.getRoutes(
          origin: current,
          destination: widget.destination,
        );
        if (!mounted || !_isLiveTracking) return;
        if (routes.isNotEmpty) {
          setState(() {
            _routes = routes;
            if (_selectedRouteIndex >= routes.length) {
              _selectedRouteIndex = 0;
            }
          });
        }
      },
      onError: (_) {
        if (mounted) _stopTracking();
      },
    );
  }

  void _stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    if (!mounted) return;
    setState(() => _isLiveTracking = false);
    _fitCameraToRoute();
  }

  void _fitCameraToRoute() {
    final points = <LatLng>[
      if (_origin != null) _origin!,
      widget.destination,
      if (_routes.isNotEmpty) ..._routes[_selectedRouteIndex].points,
    ];
    if (points.length < 2) return;

    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(48, 110, 48, 270),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeRoute = _routes.isNotEmpty
        ? _routes[_selectedRouteIndex]
        : null;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.destination,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.arabictour.app',
              ),
              if (_routes.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    for (int i = 0; i < _routes.length; i++)
                      if (i != _selectedRouteIndex)
                        Polyline(
                          points: _routes[i].points,
                          strokeWidth: 4.5,
                          color: _altRouteColor,
                        ),
                    Polyline(
                      points: _routes[_selectedRouteIndex].points,
                      strokeWidth: 6.0,
                      color: _primaryGreen,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_origin != null)
                    Marker(
                      point: _origin!,
                      width: 38,
                      height: 38,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _isLiveTracking
                              ? _primaryGreen
                              : AppColors.leafGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isLiveTracking
                              ? Icons.navigation_rounded
                              : Icons.my_location,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  Marker(
                    point: widget.destination,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.restaurant_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top Back + Restaurant Title Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(Icons.arrow_back, color: _textDark, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.destinationTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                        if (widget.destinationSubtitle.isNotEmpty)
                          Text(
                            widget.destinationSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Route Summary Card + Start Tracking CTA
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _isLoadingRoute
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: _primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          l10n.findingBestRoute,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ],
                    )
                  : _routeError != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _routeError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _initOriginAndFetchRoutes,
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (activeRoute != null)
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _isLiveTracking
                                      ? _primaryGreen
                                      : AppColors.mistChip,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _isLiveTracking
                                      ? Icons.navigation_rounded
                                      : Icons.directions_car_filled_rounded,
                                  color: _isLiveTracking
                                      ? Colors.white
                                      : _primaryGreen,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          activeRoute.formattedDuration,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: _textDark,
                                          ),
                                        ),
                                        if (_isLiveTracking) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.mistChip,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                                AppLocalizations.of(context)!.liveTracking,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _primaryGreen,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      l10n.distanceLabel(
                                        activeRoute.formattedDistance,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.centerRouteTooltip,
                                onPressed: _fitCameraToRoute,
                                icon: const Icon(
                                  Icons.center_focus_strong_rounded,
                                  color: _primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        if (_routes.length > 1) ...[
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(_routes.length, (i) {
                                final route = _routes[i];
                                final selected = i == _selectedRouteIndex;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: selected,
                                    showCheckmark: false,
                                    selectedColor: _primaryGreen,
                                    backgroundColor: AppColors.pageBackground,
                                    label: Text(
                                      l10n.routeOptionLabel(
                                        i + 1,
                                        route.formattedDuration,
                                        route.formattedDistance,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : _textDark,
                                      ),
                                    ),
                                    onSelected: (_) {
                                      setState(() => _selectedRouteIndex = i);
                                      if (!_isLiveTracking) {
                                        _fitCameraToRoute();
                                      }
                                    },
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                        if (activeRoute != null) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isLiveTracking
                                  ? _stopTracking
                                  : _startTracking,
                              style: FilledButton.styleFrom(
                                backgroundColor: _isLiveTracking
                                    ? AppColors.error
                                    : _primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: Icon(
                                _isLiveTracking
                                    ? Icons.stop_circle_outlined
                                    : Icons.navigation_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _isLiveTracking
                                    ? AppLocalizations.of(context)!.stopTracking
                                    : AppLocalizations.of(context)!.startTracking,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _CircleOverlayButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.28),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}

class _HeroFallbackBanner extends StatelessWidget {
  const _HeroFallbackBanner();

  static const Color _darkOliveHeader = AppColors.landingMoss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 310,
      color: _darkOliveHeader,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );
  }
}

class _InfoHighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoHighlightCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  static const Color _primaryGreen = AppColors.landingForest;
  static const Color _softIconBg = AppColors.mistChip;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: _softIconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: _primaryGreen),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: _textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
