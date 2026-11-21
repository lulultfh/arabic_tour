import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/widget/favorite_destination_card.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoriteBloc>().add(LoadFavorites());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFEBE5E3),
      body: SafeArea(
        child: BlocConsumer<FavoriteBloc, FavoriteState>(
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
          builder: (context, state) {
            final items = state.favoriteDestinations;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      const Text(
                        'Favorit',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111111),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${items.length} destinasi',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF777777),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (state.isLoading && items.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF7A4341),
                          ),
                        );
                      }

                      if (items.isEmpty) {
                        return RefreshIndicator(
                          color: const Color(0xFF7A4341),
                          onRefresh: () async {
                            context.read<FavoriteBloc>().add(
                              LoadFavorites(showLoading: false),
                            );
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 160),
                              Icon(
                                Icons.favorite_border_rounded,
                                size: 54,
                                color: Color(0xFF9A9A9A),
                              ),
                              SizedBox(height: 12),
                              Center(
                                child: Text(
                                  'Belum ada destinasi favorit',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF444444),
                                  ),
                                ),
                              ),
                              SizedBox(height: 4),
                              Center(
                                child: Text(
                                  'Ketuk ikon hati pada destinasi untuk menyimpannya',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF777777),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: const Color(0xFF7A4341),
                        onRefresh: () async {
                          context.read<FavoriteBloc>().add(
                            LoadFavorites(showLoading: false),
                          );
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 110),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final destination = items[index];
                            return FavoriteDestinationCard(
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
                              onRemoveFavorite: () {
                                context.read<FavoriteBloc>().add(
                                  ToggleFavorite(destination),
                                );
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 2),
                                      content: const Text(
                                        'Dihapus dari favorit',
                                      ),
                                      action: SnackBarAction(
                                        label: 'Batal',
                                        textColor: const Color(0xFFF9A8A6),
                                        onPressed: () {
                                          context.read<FavoriteBloc>().add(
                                            ToggleFavorite(destination),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}