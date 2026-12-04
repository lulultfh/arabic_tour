import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/destination_display_helper.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/rating_section.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DestinationDetailPage extends StatefulWidget {
  final DestinationModel destination;
  final bool? isAdminMode;

  const DestinationDetailPage({
    super.key,
    required this.destination,
    this.isAdminMode,
  });

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  late final PageController _pageController;
  late DestinationModel _destination;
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
    _destination = widget.destination;
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    unawaited(_recordHistory());
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
  }

  Future<void> _recordHistory() async {
    try {
      final lang = context.read<LanguageBloc>().state.locale.languageCode;
      await AppHistoryService.recordVisit(
        targetType: 'destination',
        targetId: _destination.id,
        title: _getLocalizedName(_destination, lang),
      );
    } catch (error) {
      debugPrint('RECORD DESTINATION HISTORY ERROR: $error');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _hasValidDestinationCoords =>
      _destination.latitude != null && _destination.longitude != null;

  LatLng get _destinationPoint => LatLng(
    _destination.latitude ?? -7.7956,
    _destination.longitude ?? 110.3695,
  );

  List<String> _resolvePhotos(DestinationModel dest) {
    if (dest.galleryImageUrls.isNotEmpty) return dest.galleryImageUrls;
    final primary = dest.primaryImageUrl;
    if (primary != null && primary.trim().isNotEmpty) return [primary.trim()];
    return const [];
  }

  String _getLocalizedName(DestinationModel dest, String lang) {
    if (lang == 'ar' && dest.nameAr.trim().isNotEmpty) {
      return dest.nameAr.trim();
    }
    final String? enName = dest.nameEn;
    if (lang == 'en' && enName != null && enName.trim().isNotEmpty) {
      return enName.trim();
    }
    final String? idName = dest.nameId;
    if (idName != null && idName.trim().isNotEmpty) {
      return idName.trim();
    }
    return dest.nameAr;
  }

  String? _getLocalizedDescription(DestinationModel dest, String lang) {
    final String? arDesc = dest.descriptionAr;
    if (lang == 'ar' && arDesc != null && arDesc.trim().isNotEmpty) {
      return arDesc.trim();
    }
    final String? enDesc = dest.descriptionEn;
    if (lang == 'en' && enDesc != null && enDesc.trim().isNotEmpty) {
      return enDesc.trim();
    }
    final String? idDesc = dest.descriptionId;
    if (idDesc != null && idDesc.trim().isNotEmpty) {
      return idDesc.trim();
    }
    return null;
  }

  void _shareDestination(BuildContext context, String destName) {
    final l10n = AppLocalizations.of(context)!;
    final location = [
      _destination.city,
      _destination.country,
    ].where((e) => e.trim().isNotEmpty).join(', ');
    final shareText = location.isNotEmpty ? '$destName - $location' : destName;
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.forestGreen,
          content: Text(l10n.destinationCopiedToClipboard(destName)),
        ),
      );
  }

  Future<void> _onEditDestination() async {
    if (!_isAdmin) return;
    final isUpdated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationFormPage(destination: _destination),
      ),
    );

    if (isUpdated == true && mounted) {
      context.read<DestinationBloc>().add(
        FetchDestinationById(_destination.id),
      );
      context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
    }
  }

  Future<void> _onDeleteDestination() async {
    if (!_isAdmin) return;
    final l10n = AppLocalizations.of(context)!;
    final destName = _destination.nameId ?? _destination.nameAr;

    final confirmed = await CustomAlertDialog.showDeleteDialog(
      context: context,
      title: l10n.deleteDestination,
      content: l10n.confirmDeleteDestination(destName),
      isDelete: true,
    );

    if (confirmed == true && mounted) {
      context.read<DestinationBloc>().add(DeleteDestination(_destination.id));
    }
  }

  void _openDirectionsPage(BuildContext context, String lang) {
    final l10n = AppLocalizations.of(context)!;

    if (!_hasValidDestinationCoords) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorInvalidLocation)));
      return;
    }

    final subtitle = [
      if (_destination.city.trim().isNotEmpty) _destination.city.trim(),
      if (_destination.country.trim().isNotEmpty) _destination.country.trim(),
    ].join(', ');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DestinationOsmDirectionsPage(
          destination: _destinationPoint,
          destinationTitle: _getLocalizedName(_destination, lang),
          destinationSubtitle: subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = context
        .watch<LanguageBloc>()
        .state
        .locale
        .languageCode
        .toLowerCase();
    final isFavorite = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(_destination.id),
    );

    final photos = _resolvePhotos(_destination);
    final totalPhotos = photos.isNotEmpty ? photos.length : 1;
    final destName = _getLocalizedName(_destination, lang);
    final descriptionText = _getLocalizedDescription(_destination, lang);
    final categoryLabel = localizedDestinationType(
      l10n,
      _destination.destinationType,
    );
    final openingStatus = _openingHoursText(
      l10n,
      _destination.openingHours,
      lang,
    );
    final priceBadgeText = _destination.ticketPrice > 0
        ? CurrencyHelper.formatRupiah(_destination.ticketPrice)
        : l10n.freePrice;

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
      ],
      child: BlocConsumer<DestinationBloc, DestinationState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;

          if (state is DestinationLoaded) {
            setState(() {
              _destination = state.destination;
              _currentPhotoIndex = 0;
            });
          } else if (state is DestinationActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
            context.read<DestinationBloc>().add(
              FetchDestinations(isRefresh: true),
            );
            Navigator.pop(context);
          } else if (state is DestinationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
            );
          }
        },
        builder: (context, state) {
          final isDeleting =
              state is DestinationLoading &&
              ModalRoute.of(context)?.isCurrent == true;

          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hero Photo Carousel
                            SizedBox(
                              height: 310,
                              child: Stack(
                                children: [
                                  PageView.builder(
                                    controller: _pageController,
                                    itemCount: totalPhotos,
                                    onPageChanged: (index) {
                                      setState(
                                        () => _currentPhotoIndex = index,
                                      );
                                    },
                                    itemBuilder: (_, index) {
                                      if (photos.isNotEmpty) {
                                        return Image.network(
                                          photos[index],
                                          width: double.infinity,
                                          height: 310,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              const _HeroFallbackBanner(),
                                        );
                                      }
                                      return const _HeroFallbackBanner();
                                    },
                                  ),

                                  // Top Overlay Action Buttons
                                  Positioned(
                                    top:
                                        MediaQuery.of(context).padding.top + 10,
                                    left: 16,
                                    right: 16,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        _CircleOverlayButton(
                                          icon: Icons.arrow_back,
                                          onTap: () =>
                                              Navigator.of(context).maybePop(),
                                        ),
                                        Row(
                                          children: [
                                            _CircleOverlayButton(
                                              icon: Icons.share_outlined,
                                              onTap: () => _shareDestination(
                                                context,
                                                destName,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            _CircleOverlayButton(
                                              icon: isFavorite
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                        .favorite_border_rounded,
                                              iconColor: isFavorite
                                                  ? AppColors.warmOrange
                                                  : AppColors.white,
                                              onTap: () {
                                                context
                                                    .read<FavoriteBloc>()
                                                    .add(
                                                      ToggleFavorite(
                                                        _destination,
                                                      ),
                                                    );
                                              },
                                            ),
                                            if (_isAdmin) ...[
                                              const SizedBox(width: 10),
                                              Material(
                                                color: Colors.black.withValues(
                                                  alpha: 0.32,
                                                ),
                                                shape: const CircleBorder(),
                                                child: PopupMenuButton<String>(
                                                  icon: const Icon(
                                                    Icons.more_vert,
                                                    color: AppColors.white,
                                                    size: 20,
                                                  ),
                                                  color: AppColors.white,
                                                  elevation: 6,
                                                  offset: const Offset(0, 44),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                  ),
                                                  onSelected: (value) {
                                                    if (value == 'edit') {
                                                      _onEditDestination();
                                                    } else if (value ==
                                                        'delete') {
                                                      _onDeleteDestination();
                                                    }
                                                  },
                                                  itemBuilder: (context) => [
                                                    PopupMenuItem<String>(
                                                      value: 'edit',
                                                      child: Row(
                                                        children: [
                                                          const Icon(
                                                            Icons.edit_outlined,
                                                            size: 20,
                                                            color: AppColors
                                                                .forestGreen,
                                                          ),
                                                          const SizedBox(
                                                            width: 10,
                                                          ),
                                                          Text(
                                                            l10n.editDestination,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color:
                                                                      _textDark,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const PopupMenuDivider(
                                                      height: 1,
                                                    ),
                                                    PopupMenuItem<String>(
                                                      value: 'delete',
                                                      child: Row(
                                                        children: [
                                                          const Icon(
                                                            Icons
                                                                .delete_outline,
                                                            size: 20,
                                                            color:
                                                                AppColors.error,
                                                          ),
                                                          const SizedBox(
                                                            width: 10,
                                                          ),
                                                          Text(
                                                            l10n.deleteDestination,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color:
                                                                      AppColors
                                                                          .error,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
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
                                      children: List.generate(totalPhotos, (
                                        idx,
                                      ) {
                                        final isActive =
                                            idx == _currentPhotoIndex;
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          margin: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          width: isActive ? 18 : 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? AppColors.warmOrange
                                                : AppColors.white.withValues(
                                                    alpha: 0.65,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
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
                                        color: AppColors.forestGreen.withValues(
                                          alpha: 0.85,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${_currentPhotoIndex + 1}/$totalPhotos',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Rounded Content Sheet on pageBackground
                            Transform.translate(
                              offset: const Offset(0, -16),
                              child: Container(
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  color: AppColors.pageBackground,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  22,
                                  18,
                                  16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title + Price Badge
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            destName,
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
                                            color: _destination.ticketPrice > 0
                                                ? AppColors.warmOrange
                                                : AppColors.leafGreen,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            priceBadgeText,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Location + Rating + Category Chip
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: AppColors.forestGreen,
                                        ),
                                        Text(
                                          '${_destination.city}, ${_destination.country}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: _textMuted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 17,
                                          color: AppColors.warmOrange,
                                        ),
                                        Text(
                                          '${_destination.ratingAvg.toStringAsFixed(1)} (${_destination.reviewCount})',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: _textDark,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.leafGreen
                                                .withValues(alpha: 0.16),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            categoryLabel,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.forestGreen,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),

                                    // Section: Informasi & Fasilitas (2x2 Grid)
                                    Text(
                                      l10n.destinationInformationFacilities,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: _textDark,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: _FacilityCard(
                                            icon: Icons.access_time_rounded,
                                            title: l10n.openingHours,
                                            subtitle: openingStatus,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _FacilityCard(
                                            icon: Icons.category_outlined,
                                            title: l10n.category,
                                            subtitle: categoryLabel,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _FacilityCard(
                                            icon: Icons.mosque_outlined,
                                            title: l10n.facilityPrayerRoom,
                                            subtitle: l10n.visitorPrayerAreaAvailable,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _FacilityCard(
                                            icon: Icons.local_parking_outlined,
                                            title: l10n.facilityParkingArea,
                                            subtitle:
                                                l10n.restaurantAndParkingAvailable,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),

                                    // Section: Tentang / Deskripsi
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
                                      descriptionText != null &&
                                              descriptionText.isNotEmpty
                                          ? descriptionText
                                          : l10n.noDestinationDescription,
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
                                    if (descriptionText != null &&
                                        descriptionText.length > 110) ...[
                                      const SizedBox(height: 4),
                                      GestureDetector(
                                        onTap: () {
                                          setState(
                                            () => _isAboutExpanded =
                                                !_isAboutExpanded,
                                          );
                                        },
                                        child: Text(
                                          _isAboutExpanded
                                              ? l10n.showLess
                                              : l10n.readMore,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.forestGreen,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 22),

                                    // Rating Card
                                    RatingSectionCard(
                                      target: RatingTarget.destination,
                                      targetId: _destination.id,
                                      itemName: destName,
                                      initialRatingAvg: _destination.ratingAvg,
                                      initialReviewCount:
                                          _destination.reviewCount,
                                      onRatingUpdated: (_) {
                                        context.read<DestinationBloc>().add(
                                          FetchDestinationById(_destination.id),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 16),

                                    // Route / Location Card
                                    Material(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(18),
                                        onTap: () =>
                                            _openDirectionsPage(context, lang),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 42,
                                                height: 42,
                                                decoration: BoxDecoration(
                                                  color: AppColors.leafGreen
                                                      .withValues(alpha: 0.16),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.location_on_outlined,
                                                  size: 21,
                                                  color: AppColors.forestGreen,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${_destination.city}, ${_destination.country}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: _textMuted,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      l10n.viewRouteOnMap,
                                                      style: const TextStyle(
                                                        fontSize: 13.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _textDark,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Icon(
                                                Icons.chevron_right_rounded,
                                                color: AppColors.forestGreen,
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

                    // Sticky Bottom CTA Button (Get Directions)
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        10,
                        18,
                        MediaQuery.of(context).padding.bottom + 14,
                      ),
                      color: AppColors.pageBackground,
                      child: PrimaryButton(
                        text: l10n.getDirections,
                        icon: Icons.directions_outlined,
                        backgroundColor: AppColors.forestGreen,
                        textColor: AppColors.white,
                        borderRadius: 999,
                        onPressed: () => _openDirectionsPage(context, lang),
                      ),
                    ),
                  ],
                ),

                if (isDeleting)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.warmOrange,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Halaman Peta & Petunjuk Arah Destinasi (identik dengan _HotelOsmDirectionsPage)
class _DestinationOsmDirectionsPage extends StatefulWidget {
  final LatLng destination;
  final String destinationTitle;
  final String destinationSubtitle;

  const _DestinationOsmDirectionsPage({
    required this.destination,
    required this.destinationTitle,
    required this.destinationSubtitle,
  });

  @override
  State<_DestinationOsmDirectionsPage> createState() =>
      _DestinationOsmDirectionsPageState();
}

class _DestinationOsmDirectionsPageState
    extends State<_DestinationOsmDirectionsPage> {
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
                        Icons.place_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top Back + Destination Title Bar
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
    this.iconColor = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.32),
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

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 310,
      color: AppColors.forestGreen,
      alignment: Alignment.center,
      child: const Icon(
        Icons.landscape_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FacilityCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.leafGreen.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.forestGreen),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.landingInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.mutedText,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Teks jam buka sesuai bahasa aktif. Data baru disusun ulang dari field
/// terstruktur (days, open, close); data lama hanya punya `status` dan
/// tetap ditampilkan apa adanya.
String _openingHoursText(
  AppLocalizations l10n,
  Map<String, dynamic> hours,
  String langCode,
) {
  if (hours['is_24_hours'] == true) return l10n.hours24;

  final days = hours['days']?.toString();
  final open = hours['open']?.toString();
  final close = hours['close']?.toString();
  if (days == null || open == null || close == null) {
    final status = (hours['status'] ?? '').toString().trim();
    if (status.isEmpty) return l10n.openNowStatus;
    if (status.toLowerCase() == '24 jam') return l10n.hours24;
    return status;
  }

  // Nilai hari disimpan dalam bahasa Indonesia di database; diterjemahkan di sini.
  final dayLabel = switch (days) {
    'Setiap Hari' => l10n.everyDay,
    'Senin - Minggu' => l10n.mondayToSunday,
    'Senin - Jumat' => l10n.mondayToFriday,
    'Sabtu - Minggu' => l10n.saturdayToSunday,
    _ => days,
  };
  return '$dayLabel (${_localizeDigits(open, langCode)} - '
      '${_localizeDigits(close, langCode)})';
}

/// Arab memakai angka Arab-Timur (٠-٩), bahasa lain memakai angka Latin.
String _localizeDigits(String text, String langCode) {
  if (langCode != 'ar') return text;
  const western = '0123456789';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  return text.split('').map((c) {
    final i = western.indexOf(c);
    return i >= 0 ? arabic[i] : c;
  }).join();
}
