import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RatingSectionCard extends StatefulWidget {
  final RatingTarget target;
  final String targetId;
  final String itemName;
  final double initialRatingAvg;
  final int initialReviewCount;
  final ValueChanged<RatingResult>? onRatingUpdated;

  const RatingSectionCard({
    super.key,
    required this.target,
    required this.targetId,
    required this.itemName,
    required this.initialRatingAvg,
    required this.initialReviewCount,
    this.onRatingUpdated,
  });

  @override
  State<RatingSectionCard> createState() => _RatingSectionCardState();
}

class _RatingSectionCardState extends State<RatingSectionCard> {
  late double _ratingAvg;
  late int _reviewCount;
  double? _myRating;

  @override
  void initState() {
    super.initState();
    _ratingAvg = widget.initialRatingAvg;
    _reviewCount = widget.initialReviewCount;
    _loadMyRating();
  }

  @override
  void didUpdateWidget(covariant RatingSectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetId != widget.targetId) {
      _ratingAvg = widget.initialRatingAvg;
      _reviewCount = widget.initialReviewCount;
      _myRating = null;
      _loadMyRating();
    } else if (oldWidget.initialRatingAvg != widget.initialRatingAvg ||
        oldWidget.initialReviewCount != widget.initialReviewCount) {
      _ratingAvg = widget.initialRatingAvg;
      _reviewCount = widget.initialReviewCount;
    }
  }

  Future<void> _loadMyRating() async {
    try {
      final mine = await RatingService.getMyRating(
        target: widget.target,
        targetId: widget.targetId,
      );
      if (mounted) {
        setState(() => _myRating = mine);
      }
    } catch (_) {}
  }

  Future<void> _openRateSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = Supabase.instance.client.auth.currentUser;

    if (currentUser == null || currentUser.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loginRequiredToRate)),
      );
      return;
    }

    final result = await showRatingBottomSheet(
      context,
      target: widget.target,
      targetId: widget.targetId,
      itemName: widget.itemName,
      initialRating: _myRating ?? 5.0,
    );

    if (result != null && mounted) {
      setState(() {
        _ratingAvg = result.ratingAvg;
        _reviewCount = result.reviewCount;
      });
      await _loadMyRating();
      widget.onRatingUpdated?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasRated = _myRating != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.softBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.mistChip,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB800),
                      size: 24,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _ratingAvg.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.landingInk,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.reviewsCountLabel(_reviewCount),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasRated
                      ? l10n.yourRatingLabel(_myRating!.toStringAsFixed(1))
                      : l10n.tapStarToRate,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.landingInk,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    onPressed: _openRateSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.landingForest,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      hasRated ? Icons.edit_outlined : Icons.star_outline_rounded,
                      size: 17,
                    ),
                    label: Text(
                      hasRated ? l10n.updateYourRating : l10n.rateThisPlace,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<RatingResult?> showRatingBottomSheet(
  BuildContext context, {
  required RatingTarget target,
  required String targetId,
  required String itemName,
  double initialRating = 5.0,
}) {
  return showModalBottomSheet<RatingResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.pageBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _RatingBottomSheetContent(
      target: target,
      targetId: targetId,
      itemName: itemName,
      initialRating: initialRating,
    ),
  );
}

class _RatingBottomSheetContent extends StatefulWidget {
  final RatingTarget target;
  final String targetId;
  final String itemName;
  final double initialRating;

  const _RatingBottomSheetContent({
    required this.target,
    required this.targetId,
    required this.itemName,
    required this.initialRating,
  });

  @override
  State<_RatingBottomSheetContent> createState() =>
      _RatingBottomSheetContentState();
}

class _RatingBottomSheetContentState extends State<_RatingBottomSheetContent> {
  late double _selectedRating;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.initialRating.clamp(1.0, 5.0);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSubmitting = true);

    try {
      final result = await RatingService.rate(
        target: widget.target,
        targetId: widget.targetId,
        rating: _selectedRating,
        comment: _commentController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.ratingSubmittedSuccess)),
      );
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.softBorder,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.itemName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.landingInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.tapStarToRate,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starValue = (index + 1).toDouble();
              final isSelected = starValue <= _selectedRating;
              return IconButton(
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() => _selectedRating = starValue),
                icon: Icon(
                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                  color: const Color(0xFFFFB800),
                  size: 38,
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          CustomTextField(
            controller: _commentController,
            hintText: l10n.ratingCommentHint,
            borderColor: AppColors.softBorder,
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.landingForest,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      l10n.submitRating,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}