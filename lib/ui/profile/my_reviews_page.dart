import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyReviewsPage extends StatefulWidget {
  const MyReviewsPage({super.key});

  @override
  State<MyReviewsPage> createState() => _MyReviewsPageState();
}

class _MyReviewsPageState extends State<MyReviewsPage> {
  late Future<List<_MyReview>> _reviewsFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _reviewsFuture = _loadReviews();
  }

  Future<List<_MyReview>> _loadReviews() async {
    final languageCode = context
        .read<LanguageBloc>()
        .state
        .locale
        .languageCode
        .toLowerCase();
    final rows = await RatingService.getMyReviews();
    const tableByType = {
      'destination': 'destinations',
      'hotel': 'hotels',
      'restaurant': 'restaurants',
    };
    final idsByType = <String, Set<String>>{};

    for (final row in rows) {
      final type = row['target_type']?.toString() ?? '';
      final id = row['target_id']?.toString() ?? '';
      if (tableByType.containsKey(type) && id.isNotEmpty) {
        idsByType.putIfAbsent(type, () => <String>{}).add(id);
      }
    }

    final namesByTarget = <String, String>{};
    await Future.wait(
      idsByType.entries.map((entry) async {
        final table = tableByType[entry.key]!;
        final targets = await Supabase.instance.client
            .from(table)
            .select('id,name_id,name_en,name_ar')
            .inFilter('id', entry.value.toList());

        for (final target in targets) {
          final id = target['id']?.toString();
          final name = _localizedName(target, languageCode);
          if (id != null && name != null) {
            namesByTarget['${entry.key}:$id'] = name;
          }
        }
      }),
    );

    return rows.map((row) {
      final targetType = row['target_type']?.toString() ?? '';
      final targetId = row['target_id']?.toString() ?? '';
      return _MyReview(
        targetType: targetType,
        targetName: namesByTarget['$targetType:$targetId'],
        rating: (row['rating'] as num?)?.toDouble() ?? 0,
        comment: row['comment']?.toString().trim(),
      );
    }).toList();
  }

  String? _localizedName(Map<String, dynamic> target, String languageCode) {
    final preferredKey = switch (languageCode) {
      'ar' => 'name_ar',
      'en' => 'name_en',
      _ => 'name_id',
    };
    for (final key in [preferredKey, 'name_id', 'name_en', 'name_ar']) {
      final name = target[key]?.toString().trim();
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  void _reload() {
    setState(() => _reviewsFuture = _loadReviews());
  }

  String _targetTypeLabel(String type, AppLocalizations l10n) {
    switch (type) {
      case 'destination':
        return l10n.quickMenuDestination;
      case 'hotel':
        return l10n.hotelsTitle;
      case 'restaurant':
        return l10n.quickMenuRestaurant;
      default:
        return l10n.myReviews;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        title: Text(l10n.myReviews),
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: FutureBuilder<List<_MyReview>>(
        future: _reviewsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.errorGeneric),
                  TextButton(onPressed: _reload, child: Text(l10n.retry)),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.landingForest),
            );
          }

          final reviews = snapshot.data!;
          if (reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noReviewsYet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 15,
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: reviews.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final review = reviews[index];
              final typeLabel = _targetTypeLabel(review.targetType, l10n);
              final comment = review.comment;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.softBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.targetName ?? typeLabel,
                      style: const TextStyle(
                        color: AppColors.landingInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (review.targetName != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        typeLabel,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.warmOrange,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          review.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.landingInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (comment != null && comment.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        comment,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MyReview {
  final String targetType;
  final String? targetName;
  final double rating;
  final String? comment;

  const _MyReview({
    required this.targetType,
    required this.targetName,
    required this.rating,
    required this.comment,
  });
}
