import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/core/widget/custom_card.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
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
  @override
  void initState() {
    super.initState();
    context.read<DestinationBloc>().add(FetchDestinations());
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBE5E3),
      floatingActionButton: Padding(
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
          backgroundColor: const Color(0xFF7A4341),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Where do u want to go?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: BlocBuilder<MapsBloc, MapsState>(
                builder: (context, mapState) {
                  String displayedLocation = 'Mencari lokasi...';

                  if (mapState is MapsLoadSuccess) {
                    displayedLocation = mapState.cityName;
                  } else if (mapState is MapsLoadFailure) {
                    displayedLocation = 'Gagal deteksi lokasi';
                  }

                  return CustomSearchBar(
                    locationText: displayedLocation,
                    hintText: 'Search destination',
                    onChanged: (val) {
                      // Todo: Add search logic here
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: BlocBuilder<DestinationBloc, DestinationState>(
                builder: (context, state) {
                  if (state is DestinationLoading) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF7A4341)));
                  } else if (state is DestinationError) {
                    return Center(child: Text(state.message));
                  } else if (state is DestinationsLoaded) {
                    final destinations = state.destinations;

                    if (destinations.isEmpty) {
                      return const Center(child: Text('Data tidak ditemukan.'));
                    }

                    return RefreshIndicator(
                      color: const Color(0xFF7A4341),
                      onRefresh: () async {
                        context.read<DestinationBloc>().add(FetchDestinations(isRefresh: true));
                      },
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1,
                        ),
                        itemCount: destinations.length,
                        itemBuilder: (context, index) {
                          final destination = destinations[index];
                          return CustomCard(
                            fallbackColor: const Color(0xFF7A4341),
                            imageUrl: SupabaseServices.client.storage
                                .from('destination-image')
                                .getPublicUrl('destinations/${destination.id}.jpg'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DestinationDetailPage(destination: destination),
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