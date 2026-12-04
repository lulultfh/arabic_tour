import 'dart:io';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/helper/restaurant_display_helper.dart';
import 'package:arabic_tour/core/widget/custom_filter_dropdown.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_detail_page.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RestaurantMenuListPage extends StatefulWidget {
  final RestaurantModel restaurant;
  final bool? isAdminMode;
  final bool isFormDraftMode;

  const RestaurantMenuListPage({
    super.key,
    required this.restaurant,
    this.isAdminMode,
    this.isFormDraftMode = false,
  });

  @override
  State<RestaurantMenuListPage> createState() => _RestaurantMenuListPageState();
}

class _RestaurantMenuListPageState extends State<RestaurantMenuListPage> {
  final TextEditingController _searchController = TextEditingController();
  late RestaurantModel _restaurant;
  late bool _canManage;
  final List<String> _removedMenuIds = [];
  String _searchQuery = '';
  String _selectedCategory = 'all';

  List<FilterDropdownOption<String>> _buildCategoryOptions(
    AppLocalizations l10n,
  ) {
    return [
      FilterDropdownOption(
        value: 'all',
        label: l10n.allLabel,
        icon: Icons.apps_rounded,
      ),
      FilterDropdownOption(
        value: 'makanan',
        label: l10n.menuCategoryFood,
        icon: Icons.dinner_dining_rounded,
      ),
      FilterDropdownOption(
        value: 'minuman',
        label: l10n.menuCategoryDrink,
        icon: Icons.local_cafe_rounded,
      ),
      FilterDropdownOption(
        value: 'snack',
        label: l10n.menuCategorySnack,
        icon: Icons.bakery_dining_rounded,
      ),
    ];
  }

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
    if (_canManage) return;
    const storage = FlutterSecureStorage();
    final storedRole =
        (await storage.read(key: 'user_role'))?.trim().toLowerCase();
    if (storedRole == 'admin' && mounted) {
      setState(() => _canManage = true);
    }
  }

  @override
  void initState() {
    super.initState();
    _restaurant = widget.restaurant;
    _canManage = widget.isFormDraftMode
        ? true
        : (widget.isAdminMode ?? _checkSyncAdmin());
    if (!widget.isFormDraftMode && widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RestaurantMenuItemModel> _filteredMenus(String langCode) {
    return _restaurant.menuItems.where((item) {
      if (_selectedCategory != 'all' &&
          RestaurantMenuItemModel.normalizeCategory(item.categoryMenu) !=
              _selectedCategory) {
        return false;
      }

      if (_searchQuery.trim().isEmpty) return true;

      final q = _searchQuery.trim().toLowerCase();
      final name = item.localizedName(langCode).toLowerCase();
      final desc = item.localizedDescription(langCode).toLowerCase();
      return name.contains(q) || desc.contains(q);
    }).toList();
  }

  void _popDraftResult() {
    Navigator.pop(context, (_restaurant.menuItems, _removedMenuIds));
  }

  void _syncMenus(
    List<RestaurantMenuItemModel> updatedMenus, {
    List<String> removedMenuIds = const [],
  }) {
    if (widget.isFormDraftMode) {
      setState(() {
        _restaurant = _restaurant.copyWith(menuItems: updatedMenus);
        _removedMenuIds.addAll(removedMenuIds);
      });
      return;
    }

    final updatedRestaurant = _restaurant.copyWith(menuItems: updatedMenus);
    final existingRemotePhotos = _restaurant.media
        .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
        .map(RestaurantPhotoItem.remote)
        .toList();

    context.read<RestaurantBloc>().add(
          UpdateRestaurant(
            updatedRestaurant,
            photos: existingRemotePhotos,
            removedMenuIds: removedMenuIds,
          ),
        );
  }

  Future<void> _openMenuForm({
    RestaurantMenuItemModel? existingMenu,
    int? targetIndex,
  }) async {
    if (!_canManage) return;
    final savedMenu = await Navigator.push<RestaurantMenuItemModel>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuFormPage(
          restaurantId: _restaurant.id,
          existingMenu: existingMenu,
        ),
      ),
    );

    if (savedMenu == null || !mounted) return;

    final currentMenus =
        List<RestaurantMenuItemModel>.of(_restaurant.menuItems);

    if (existingMenu != null) {
      final idx = existingMenu.id.isNotEmpty
          ? currentMenus.indexWhere((m) => m.id == existingMenu.id)
          : (targetIndex ?? -1);
      if (idx >= 0 && idx < currentMenus.length) {
        currentMenus[idx] = savedMenu;
      }
    } else {
      currentMenus.add(savedMenu);
    }

    _syncMenus(currentMenus);
  }

  Future<void> _confirmDeleteMenu(
    RestaurantMenuItemModel item,
    int index,
    AppLocalizations l10n,
  ) async {
    if (!_canManage) return;
    final langCode = l10n.localeName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.deleteMenuTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n.confirmDeleteMenuContent(item.localizedName(langCode)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancelAction,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final updatedMenus =
        List<RestaurantMenuItemModel>.of(_restaurant.menuItems);
    if (item.id.isNotEmpty) {
      updatedMenus.removeWhere((m) => m.id == item.id);
    } else if (index >= 0 && index < updatedMenus.length) {
      updatedMenus.removeAt(index);
    }

    _syncMenus(
      updatedMenus,
      removedMenuIds: item.id.isNotEmpty ? [item.id] : const [],
    );
  }

  void _openMenuDetail(RestaurantMenuItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuDetailPage(
          restaurant: _restaurant,
          menuItem: item,
          isAdminMode: _canManage && !widget.isFormDraftMode,
          onBackToRestaurant: () {
            Navigator.of(context)
              ..pop()
              ..pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = l10n.localeName;
    final menus = _filteredMenus(langCode);
    final restaurantName = _restaurant.localizedName(langCode);

    return PopScope(
      canPop: !widget.isFormDraftMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.isFormDraftMode) {
          _popDraftResult();
        }
      },
      child: BlocConsumer<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (widget.isFormDraftMode) return;

          if (state is RestaurantLoaded &&
              state.restaurant.id == _restaurant.id) {
            setState(() => _restaurant = state.restaurant);
          } else if (state is RestaurantActionSuccess &&
              ModalRoute.of(context)?.isCurrent == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.menuListUpdated)),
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
        builder: (context, state) {
          final isSaving = !widget.isFormDraftMode &&
              state is RestaurantLoading &&
              ModalRoute.of(context)?.isCurrent == true;

          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black87),
              leading: widget.isFormDraftMode
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black87),
                      onPressed: _popDraftResult,
                    )
                  : null,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.menuListTitle,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (restaurantName != '-')
                    Text(
                      restaurantName,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            floatingActionButton: _canManage
                ? FloatingActionButton(
                    onPressed: isSaving ? null : () => _openMenuForm(),
                    backgroundColor: AppColors.forestGreen,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.add, size: 28),
                  )
                : null,
            body: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomSearchBar(
                              showLocation: false,
                              hintText: l10n.searchMenuHint,
                              controller: _searchController,
                              onChanged: (val) =>
                                  setState(() => _searchQuery = val),
                              onClearTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              onSearchTap: () =>
                                  FocusScope.of(context).unfocus(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CustomFilterDropdown<String>(
                            value: _selectedCategory,
                            defaultValue: 'all',
                            items: _buildCategoryOptions(l10n),
                            tooltip: l10n.filterCategoryTooltip,
                            onChanged: (val) =>
                                setState(() => _selectedCategory = val),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: menus.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.restaurant_menu_rounded,
                                      size: 52,
                                      color: AppColors.forestGreen
                                          .withValues(alpha: 0.45),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      l10n.menuNotFound,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _canManage
                                          ? l10n.emptyMenuAdminHint
                                          : l10n.hotelMenuEmpty,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                              itemCount: menus.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = menus[index];
                                final originalIndex =
                                    _restaurant.menuItems.indexOf(item);
                                return RestaurantMenuHorizontalCard(
                                  menuItem: item,
                                  restaurant: _restaurant,
                                  langCode: langCode,
                                  onTap: () => _openMenuDetail(item),
                                  onEditTap: _canManage
                                      ? () => _openMenuForm(
                                            existingMenu: item,
                                            targetIndex: originalIndex,
                                          )
                                      : null,
                                  onDeleteTap: _canManage
                                      ? () => _confirmDeleteMenu(
                                            item,
                                            originalIndex,
                                            l10n,
                                          )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
                if (isSaving)
                  Container(
                    color: AppColors.black.withValues(alpha: 0.26),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forestGreen,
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

class RestaurantMenuHorizontalCard extends StatelessWidget {
  final RestaurantMenuItemModel menuItem;
  final RestaurantModel restaurant;
  final String langCode;
  final VoidCallback onTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const RestaurantMenuHorizontalCard({
    super.key,
    required this.menuItem,
    required this.restaurant,
    required this.langCode,
    required this.onTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  Widget _buildThumbnail() {
    final rawPath = menuItem.imageUrl;
    if (rawPath != null &&
        rawPath.isNotEmpty &&
        !rawPath.startsWith('http://') &&
        !rawPath.startsWith('https://') &&
        (rawPath.startsWith('/') || rawPath.contains(':\\'))) {
      final file = File(rawPath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackThumbnail(),
        );
      }
    }

    final imageUrl = menuItem.resolvedImageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackThumbnail(),
      );
    }

    return _fallbackThumbnail();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final halalLabel = localizedHalalLabel(restaurant, l10n);
    final description = menuItem.localizedDescription(langCode);
    final isAvailable = menuItem.isAvailable;
    final hasActions = onEditTap != null || onDeleteTap != null;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: _buildThumbnail(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            menuItem.localizedName(langCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                        if (hasActions)
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            iconSize: 20,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            icon: const Icon(
                              Icons.more_vert_rounded,
                              size: 20,
                              color: AppColors.forestGreen,
                            ),
                            onSelected: (action) {
                              if (action == 'edit') {
                                onEditTap?.call();
                              } else if (action == 'delete') {
                                onDeleteTap?.call();
                              }
                            },
                            itemBuilder: (_) => [
                              if (onEditTap != null)
                                PopupMenuItem<String>(
                                  value: 'edit',
                                  height: 40,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: AppColors.forestGreen,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        l10n.editMenu,
                                        style: const TextStyle(fontSize: 13.5),
                                      ),
                                    ],
                                  ),
                                ),
                              if (onDeleteTap != null)
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  height: 40,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: AppColors.error,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        l10n.deleteMenuTitle,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          )
                        else
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.forestGreen,
                          ),
                      ],
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.restaurant_menu_rounded,
                          size: 13,
                          color: AppColors.forestGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          menuItem.categoryLabel(langCode),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.forestGreen,
                          ),
                        ),
                        if (halalLabel.isNotEmpty) ...[
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              halalLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.leafGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            menuItem.price > 0
                                ? menuItem.formattedPrice
                                : l10n.freePrice,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isAvailable
                                ? AppColors.leafGreen
                                : AppColors.mutedText,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isAvailable ? l10n.menuAvailable : l10n.menuSoldOut,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isAvailable
                                ? AppColors.leafGreen
                                : AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackThumbnail() {
    return Container(
      color: AppColors.forestGreen.withValues(alpha: 0.15),
      child: const Icon(
        Icons.fastfood_rounded,
        color: AppColors.forestGreen,
        size: 28,
      ),
    );
  }
}