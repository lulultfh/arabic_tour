import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/destination_card.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:arabic_tour/ui/destination/destination_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DestinationPage extends StatefulWidget {
  final String currentLocation;
  final bool? isAdminMode;
  final Future<bool?> Function()? onOpenDestinationForm;
  final Future<void> Function(DestinationModel destination)? onDestinationTap;

  const DestinationPage({
    super.key,
    this.currentLocation = 'Yogyakarta',
    this.isAdminMode,
    this.onOpenDestinationForm,
    this.onDestinationTap,
  });

  @override
  State<DestinationPage> createState() => _DestinationPageState();
}

class _DestinationPageState extends State<DestinationPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  String _currentQuery = '';
  late bool _isAdmin;

  bool _checkSyncAdmin() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final role = authState.user.role?.toLowerCase().trim();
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
        .toLowerCase()
        .trim();
    return metaRole == 'admin';
  }

  Future<void> _resolveAdminFromStorage() async {
    if (_isAdmin) return;
    const storage = FlutterSecureStorage();
    final storedRole = (await storage.read(
      key: 'user_role',
    ))?.toLowerCase().trim();
    if (storedRole == 'admin' && mounted) {
      setState(() => _isAdmin = true);
      context.read<DestinationBloc>().add(
        FetchDestinations(
          searchQuery: _currentQuery.isEmpty ? null : _currentQuery,
          includeInactive: true,
          isRefresh: true,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }

    _scrollController.addListener(_onScroll);
    context.read<DestinationBloc>().add(
      FetchDestinations(includeInactive: _isAdmin, isRefresh: true),
    );

    final mapsBloc = context.read<MapsBloc>();
    if (mapsBloc.state is MapsInitial || mapsBloc.state is MapsLoadFailure) {
      mapsBloc.add(LoadMapsData());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<DestinationBloc>().state;
      if (state is DestinationsLoaded &&
          !state.hasReachedMax &&
          !state.isLoadingMore) {
        context.read<DestinationBloc>().add(
          FetchDestinations(
            searchQuery: _currentQuery.isEmpty ? null : _currentQuery,
            includeInactive: _isAdmin,
            page: state.currentPage + 1,
          ),
        );
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _executeSearch(value);
    });
  }

  Future<void> _executeSearch(
    String query, {
    bool saveToHistory = false,
  }) async {
    final trimmed = query.trim();
    if (saveToHistory && trimmed.isNotEmpty) {
      unawaited(_recordSearchHistory(trimmed));
    }
    if (_currentQuery == trimmed) return;

    _currentQuery = trimmed;
    context.read<DestinationBloc>().add(
      FetchDestinations(
        searchQuery: trimmed.isEmpty ? null : trimmed,
        includeInactive: _isAdmin,
        isRefresh: true,
      ),
    );
  }

  Future<void> _recordSearchHistory(String query) async {
    try {
      await AppHistoryService.recordSearch(query);
    } catch (error) {
      debugPrint('RECORD SEARCH HISTORY ERROR: $error');
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    _executeSearch('');
  }

  Future<void> _openAddDestination() async {
    if (!_isAdmin) return;
    final created = widget.onOpenDestinationForm != null
        ? await widget.onOpenDestinationForm!()
        : await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const DestinationFormPage()),
          );
    if (created == true && mounted) {
      context.read<DestinationBloc>().add(
        FetchDestinations(
          searchQuery: _currentQuery.isEmpty ? null : _currentQuery,
          includeInactive: _isAdmin,
          isRefresh: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canPop = Navigator.canPop(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (widget.isAdminMode != null) return;
        if (authState is Authenticated) {
          final isAdmin = authState.user.role?.trim().toLowerCase() == 'admin';
          if (isAdmin != _isAdmin) {
            setState(() => _isAdmin = isAdmin);
            context.read<DestinationBloc>().add(
              FetchDestinations(
                searchQuery: _currentQuery.isEmpty ? null : _currentQuery,
                includeInactive: isAdmin,
                isRefresh: true,
              ),
            );
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        floatingActionButton: _isAdmin
            ? Padding(
                padding: EdgeInsets.only(bottom: canPop ? 8.0 : 90.0),
                child: FloatingActionButton(
                  onPressed: _openAddDestination,
                  backgroundColor: AppColors.landingInk,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              )
            : null,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  l10n.whereDoYouWantToGo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.landingInk,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: BlocBuilder<MapsBloc, MapsState>(
                  builder: (context, mapState) {
                    String displayedLocation = l10n.searchingLocation;

                    if (mapState is MapsLoadSuccess) {
                      displayedLocation = mapState.cityName;
                    } else if (mapState is MapsLoadFailure) {
                      displayedLocation = mapState.errorMessage;
                    }

                    return CustomSearchBar(
                      controller: _searchController,
                      locationText: displayedLocation,
                      hintText: l10n.searchDestination,
                      onLocationTap: () {
                        if (mapState is MapsLoadFailure) {
                          context.read<MapsBloc>().add(LoadMapsData());
                        }
                      },
                      onChanged: _onSearchChanged,
                      onSubmitted: (val) {
                        _debounce?.cancel();
                        _executeSearch(val, saveToHistory: true);
                      },
                      onSearchTap: () {
                        _debounce?.cancel();
                        FocusScope.of(context).unfocus();
                        _executeSearch(
                          _searchController.text,
                          saveToHistory: true,
                        );
                      },
                      onClearTap: _clearSearch,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BlocBuilder<DestinationBloc, DestinationState>(
                  builder: (context, state) {
                    if (state is DestinationLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      );
                    } else if (state is DestinationError) {
                      return Center(
                        child: Text(AppErrorMessage.from(state.error, l10n)),
                      );
                    } else if (state is DestinationsLoaded) {
                      final destinations = _isAdmin
                          ? state.destinations
                          : state.destinations
                                .where((d) => d.isActive)
                                .toList();

                      if (destinations.isEmpty) {
                        return Center(
                          child: Text(
                            _currentQuery.isNotEmpty
                                ? l10n.destinationQueryNotFound(_currentQuery)
                                : l10n.dataNotFound,
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: AppColors.forestGreen,
                        onRefresh: () async {
                          context.read<DestinationBloc>().add(
                            FetchDestinations(
                              searchQuery: _currentQuery.isEmpty
                                  ? null
                                  : _currentQuery,
                              includeInactive: _isAdmin,
                              isRefresh: true,
                            ),
                          );
                          context.read<MapsBloc>().add(LoadMapsData());
                        },
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                24,
                                8,
                                24,
                                state.isLoadingMore ? 16 : 110,
                              ),
                              sliver: SliverGrid(
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final destination = destinations[index];
                                  return DestinationCard(
                                    destination: destination,
                                    onTap: () async {
                                      if (widget.onDestinationTap != null) {
                                        await widget.onDestinationTap!(
                                          destination,
                                        );
                                      } else {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DestinationDetailPage(
                                                  destination: destination,
                                                  isAdminMode: _isAdmin,
                                                ),
                                          ),
                                        );
                                      }
                                    },
                                  );
                                }, childCount: destinations.length),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent: 268,
                                    ),
                              ),
                            ),
                            if (state.isLoadingMore)
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(0, 8, 0, 110),
                                  child: Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
