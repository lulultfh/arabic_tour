import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';

/// Foto statis yang dipakai semua kartu masjid (sementara, belum per masjid).
/// Taruh file-nya di assets/images/ lalu daftarkan di pubspec.yaml.
const String kMosqueCardPhotoAsset = 'assets/images/mosque_placeholder.jpg';

/// Kartu masjid berbentuk kotak (satu baris bisa dua card).
/// Mendukung mode terpilih (checklist) dan long-press.
class MosqueCard extends StatelessWidget {
  final MosqueModel mosque;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const MosqueCard({
    super.key,
    required this.mosque,
    this.isSelected = false,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();
    final location = [mosque.city, mosque.country]
        .where((s) => s.isNotEmpty)
        .join(', ');

    return AspectRatio(
      aspectRatio: 1,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: isSelected ? AppColors.darkOlive.withOpacity(0.1) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? AppColors.darkOlive : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          kMosqueCardPhotoAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.mediumBrown.withOpacity(0.15),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.mosque_outlined,
                              size: 36,
                              color: AppColors.mediumBrown,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white,
                            child: Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.mosque_outlined,
                              size: 16,
                              color: isSelected
                                  ? AppColors.darkOlive
                                  : AppColors.mediumBrown,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mosque.localizedName(langCode),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.darkOlive,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.mediumBrown,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    if (mosque.womenPrayerArea)
                      _Tag(label: l10n.womenPrayerArea),
                    if (mosque.ablutionFacility)
                      _Tag(label: l10n.ablutionFacility),
                    if (!mosque.isActive)
                      _Tag(label: l10n.inactive, danger: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final bool danger;

  const _Tag({required this.label, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.darkOlive;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color),
      ),
    );
  }
}
