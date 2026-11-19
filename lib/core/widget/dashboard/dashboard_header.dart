import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DashboardHeader extends StatelessWidget {
  static const Color _primaryBrown = Color(0xFF7A4341);

  const DashboardHeader({super.key});

  String _greetingText() {
    final hour = DateTime.now().hour;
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final userName = _resolveUserName(authState);

        return BlocBuilder<MapsBloc, MapsState>(
          builder: (context, mapsState) {
            final locationText = switch (mapsState) {
              MapsLoadSuccess s => s.cityName,
              MapsLoadInProgress _ => 'Mendeteksi lokasi...',
              _ => 'Indonesia',
            };

            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greetingText()},',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF777777),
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
                          color: Color(0xFF1A1A1A),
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
                                color: Color(0xFF5C4B49),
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
  static const Color _primaryBrown = Color(0xFF7A4341);

  const _LanguageChip();

  @override
  Widget build(BuildContext context) {
    final currentCode = context.watch<LanguageBloc>().state.locale.languageCode;
    final label = switch (currentCode) {
      'en' => 'EN',
      'ar' => 'AR',
      _ => 'ID',
    };

    return PopupMenuButton<String>(
      tooltip: 'Pilih bahasa',
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (_) {},
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'id', child: Text('🇮🇩  Indonesia')),
        PopupMenuItem(value: 'en', child: Text('🇬🇧  English')),
        PopupMenuItem(value: 'ar', child: Text('🇸🇦  العربية')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE4DCD8)),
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
                color: Color(0xFF2B2B2B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardSearchShortcut extends StatelessWidget {
  static const Color _primaryBrown = Color(0xFF7A4341);

  final VoidCallback? onTap;

  const DashboardSearchShortcut({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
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
            border: Border.all(color: const Color(0xFFE6DEDB)),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: _primaryBrown, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Cari destinasi, kuliner halal, masjid...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xFF8C827E), fontSize: 13.5),
                ),
              ),
              Icon(Icons.tune_rounded, color: Color(0xFF9C8F8B), size: 19),
            ],
          ),
        ),
      ),
    );
  }
}