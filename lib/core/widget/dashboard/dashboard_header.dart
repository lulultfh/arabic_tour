import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DashboardHeader extends StatelessWidget {
  static const Color _primaryBrown = AppColors.forestGreen;

  const DashboardHeader({super.key});

  String _greetingText(String langCode) {
    final hour = DateTime.now().hour;
    if (langCode == 'en') {
      if (hour < 11) return 'Good Morning';
      if (hour < 15) return 'Good Afternoon';
      if (hour < 18) return 'Good Evening';
      return 'Good Night';
    }
    if (langCode == 'ar') {
      if (hour < 12) return 'صباح الخير';
      return 'مساء الخير';
    }
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _resolveUserName(AuthState authState) {
    if (authState is Authenticated) {
      final fullName = authState.user.full_name.trim();
      if (fullName.isNotEmpty) return fullName;

      final email = authState.user.email.trim();
      if (email.isNotEmpty && email.contains('@')) {
        return email.split('@').first;
      }
    }

    final currentUser = Supabase.instance.client.auth.currentUser;
    final metaName = currentUser?.userMetadata?['full_name']?.toString().trim();
    if (metaName != null && metaName.isNotEmpty) {
      return metaName;
    }

    return 'Traveler';
  }

  String _detectingLocationText(String langCode) {
    if (langCode == 'en') return 'Detecting location...';
    if (langCode == 'ar') return 'جاري تحديد الموقع...';
    return 'Mendeteksi lokasi...';
  }

  @override
  Widget build(BuildContext context) {
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final userName = _resolveUserName(authState);

        return BlocBuilder<MapsBloc, MapsState>(
          builder: (context, mapsState) {
            final locationText = switch (mapsState) {
              MapsLoadSuccess s => s.cityName,
              MapsLoadInProgress _ => _detectingLocationText(langCode),
              _ => 'Indonesia',
            };

            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greetingText(langCode)},',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.landingInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: _primaryBrown,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              locationText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const _LanguageChip(),
              ],
            );
          },
        );
      },
    );
  }
}

class _LanguageChip extends StatelessWidget {
  static const Color _primaryBrown = AppColors.forestGreen;

  const _LanguageChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();
    final label = switch (currentCode) {
      'en' => 'EN',
      'ar' => 'AR',
      _ => 'ID',
    };

    const options = [
      {'code': 'id', 'label': '🇮🇩  Indonesia'},
      {'code': 'en', 'label': '🇬🇧  English'},
      {'code': 'ar', 'label': '🇸🇦  العربية'},
    ];

    return PopupMenuButton<String>(
      tooltip: l10n.language,
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (code) {
        context.read<LanguageBloc>().add(ChangeLanguageEvent(Locale(code)));
      },
      itemBuilder: (_) => options
          .map(
            (opt) => PopupMenuItem<String>(
              value: opt['code'],
              child: Row(
                children: [
                  Expanded(child: Text(opt['label']!)),
                  if (currentCode == opt['code'])
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: _primaryBrown,
                    ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.softBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, size: 16, color: _primaryBrown),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.landingInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardSearchShortcut extends StatelessWidget {
  static const Color _primaryBrown = AppColors.forestGreen;

  final VoidCallback? onTap;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSearchTap;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;

  const DashboardSearchShortcut({
    super.key,
    this.onTap,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onSearchTap,
    this.onClear,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isInteractive = controller != null || onChanged != null;

    if (!isInteractive) {
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.softBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: _primaryBrown,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.searchHotelOrCity,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const Icon(
                  Icons.tune_rounded,
                  color: AppColors.mutedText,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 8, right: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.softBorder),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.searchDestination,
            visualDensity: VisualDensity.compact,
            onPressed: onSearchTap,
            icon: const Icon(
              Icons.search_rounded,
              color: _primaryBrown,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                color: AppColors.landingInk,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: l10n.searchDestination,
                hintStyle: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (controller != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller!,
              builder: (_, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  tooltip: 'Hapus',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.mutedText,
                    size: 19,
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Eksplorasi',
            visualDensity: VisualDensity.compact,
            onPressed: onFilterTap ?? onTap,
            icon: const Icon(
              Icons.tune_rounded,
              color: AppColors.mutedText,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}