import 'package:supabase_flutter/supabase_flutter.dart';

enum RatingTarget {
  hotel('hotel'),
  destination('destination'),
  restaurant('restaurant');

  final String value;
  const RatingTarget(this.value);
}

class RatingResult {
  final double ratingAvg;
  final int reviewCount;

  const RatingResult({
    required this.ratingAvg,
    required this.reviewCount,
  });
}

class RatingService {
  RatingService._();

  static final SupabaseClient _supabase = Supabase.instance.client;

  static Future<RatingResult> rate({
    required RatingTarget target,
    required String targetId,
    required double rating,
    String? comment,
  }) async {
    final response = await _supabase.rpc(
      'submit_rating',
      params: {
        'p_target_type': target.value,
        'p_target_id': targetId,
        'p_rating': rating,
        'p_comment': comment,
      },
    );

    final row = (response is List && response.isNotEmpty)
        ? Map<String, dynamic>.from(response.first as Map)
        : (response is Map ? Map<String, dynamic>.from(response) : <String, dynamic>{});

    return RatingResult(
      ratingAvg: (row['rating_avg'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (row['review_count'] as num?)?.toInt() ?? 0,
    );
  }

  static Future<double?> getMyRating({
    required RatingTarget target,
    required String targetId,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final data = await _supabase
        .from('reviews')
        .select('rating')
        .eq('profile_id', userId)
        .eq('target_type', target.value)
        .eq('target_id', targetId)
        .maybeSingle();

    return (data?['rating'] as num?)?.toDouble();
  }

  static Future<List<Map<String, dynamic>>> getMyReviews() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return const [];

    final data = await _supabase
        .from('reviews')
        .select()
        .eq('profile_id', userId);

    return data.map((row) => Map<String, dynamic>.from(row)).toList();
  }
}