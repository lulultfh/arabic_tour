import 'dart:async';
import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/destination_card.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'destination_detail_page.dart';

class DestinationPage extends StatefulWidget {
  final String currentLocation;
  const DestinationPage({super.key, this.currentLocation = 'Yogyakarta'});

  @override
  State<DestinationPage> createState() => _DestinationPageState();
}

class _DestinationPageState extends State<DestinationPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<DestinationBloc>().add(FetchDestinations());

    final mapsBloc = context.read<MapsBloc>();
    if (mapsBloc.state is MapsInitial || mapsBloc.state is MapsLoadFailure) {
      mapsBloc.add(LoadMapsData());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _executeSearch(value);
    });
  }

  void _executeSearch(String query) {
    final trimmed = query.trim();
    if (_currentQuery == trimmed) return;

    _currentQuery = trimmed;
    context.read<DestinationBloc>().add(
          FetchDestinations(
            searchQuery: trimmed.isEmpty ? null : trimmed,
            isRefresh: true,
          ),
        );
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    _executeSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final isAdmin = authState is Authenticated &&
    authState.user.role.trim().toLowerCase() == 'admin';
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      floatingActionButton: isAdmin
        ? Padding(
            padding: const EdgeInsets.only(bottom: 90.0),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DestinationFormPage(),
                  ),
                );
              },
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
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                l10n.whereDoYouWantToGo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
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
                      _executeSearch(val);
                    },
                    onSearchTap: () {
                      _debounce?.cancel();
                      FocusScope.of(context).unfocus();
                      _executeSearch(_searchController.text);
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
                        color: Color(0xFF7A4341),
                      ),
                    );
                  } else if (state is DestinationError) {
                    return Center(child: Text(AppErrorMessage.from(state.error, l10n)));
                  } else if (state is DestinationsLoaded) {
                    final destinations = state.destinations;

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
                      color: const Color(0xFF7A4341),
                      onRefresh: () async {
                        context.read<DestinationBloc>().add(
                              FetchDestinations(
                                searchQuery: _currentQuery.isEmpty
                                    ? null
                                    : _currentQuery,
                                isRefresh: true,
                              ),
                            );
                        context.read<MapsBloc>().add(LoadMapsData());
                      },
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 110),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 268,
                        ),
                        itemCount: destinations.length,
                        itemBuilder: (context, index) {
                          final destination = destinations[index];
                          return DestinationCard(
                            destination: destination,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DestinationDetailPage(
                                    destination: destination,
                                  ),
                                ),
                              );
                            },
                          );
                        },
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
    );
  }
}