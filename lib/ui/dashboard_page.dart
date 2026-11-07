import 'package:flutter/material.dart';

import 'package:arabic_tour/core/theme/colors.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _destinations = [
    _Destination(
      name: 'Bali',
      subtitle: 'Beaches & culture',
      icon: Icons.beach_access_rounded,
      color: Color(0xFF78A98C),
    ),
    _Destination(
      name: 'Jakarta',
      subtitle: 'City adventures',
      icon: Icons.location_city_rounded,
      color: Color(0xFF7794B5),
    ),
    _Destination(
      name: 'Lombok',
      subtitle: 'Nature escape',
      icon: Icons.landscape_rounded,
      color: Color(0xFFC28D66),
    ),
  ];

  static const _services = [
    _Service(
      title: 'Destinations',
      subtitle: 'Explore places',
      icon: Icons.explore_rounded,
      color: Color(0xFF4D8A5A),
    ),
    _Service(
      title: 'Halal Food',
      subtitle: 'Find nearby',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFD8904A),
    ),
    _Service(
      title: 'Prayer',
      subtitle: 'Prayer times',
      icon: Icons.mosque_rounded,
      color: Color(0xFF6D82B6),
    ),
    _Service(
      title: 'Hotels',
      subtitle: 'Muslim-friendly',
      icon: Icons.hotel_rounded,
      color: Color(0xFF9B6AA6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(theme),
                  const SizedBox(height: 24),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  _buildHeroCard(theme),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    title: 'Quick access',
                    subtitle: 'Everything you need for your trip',
                  ),
                  const SizedBox(height: 14),
                  _buildServices(),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    title: 'Popular destinations',
                    subtitle: 'Discover Indonesia with confidence',
                    action: 'See all',
                  ),
                  const SizedBox(height: 14),
                  _buildDestinations(),
                  const SizedBox(height: 28),
                  _buildPrayerCard(theme),
                  const SizedBox(height: 16),
                  _buildEmergencyCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.deepForestGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOLO LUTHFIAH',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.deepForestGreen,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: AppColors.oliveGreen,
                          size: 14,
                        ),
                        SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            'Jakarta, Indonesia',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.earthTan,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _HeaderButton(icon: Icons.mail_outline_rounded, onPressed: () {}),
        const SizedBox(width: 8),
        const _LanguageButton(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.search_rounded, color: AppColors.oliveGreen),
          SizedBox(width: 12),
          Text(
            'Search destinations, food, hotels...',
            style: TextStyle(color: AppColors.earthTan, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF315D3E), Color(0xFF78A98C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your perfect trip\nstarts here',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
              ),
              const Icon(
                Icons.travel_explore_rounded,
                color: Color(0xFFA8D4A8),
                size: 66,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Plan a memorable Muslim-friendly journey across Indonesia.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Plan my trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.deepForestGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
    String? action,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.deepForestGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.earthTan, fontSize: 12),
              ),
            ],
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              foregroundColor: AppColors.oliveGreen,
              padding: EdgeInsets.zero,
            ),
            child: Text(action),
          ),
      ],
    );
  }

  Widget _buildServices() {
    return SizedBox(
      height: 126,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _services.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final service = _services[index];
          return SizedBox(
            width: 112,
            child: _ServiceCard(service: service, onTap: () {}),
          );
        },
      ),
    );
  }

  Widget _buildDestinations() {
    return SizedBox(
      height: 178,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _destinations.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (_, index) {
          final destination = _destinations[index];
          return _DestinationCard(destination: destination, onTap: () {});
        },
      ),
    );
  }

  Widget _buildPrayerCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.lightSage.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.lightSage.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: AppColors.deepForestGreen,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next prayer Â· Asr',
                  style: TextStyle(
                    color: AppColors.deepForestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Today, 15:18 Â· Jakarta',
                  style: TextStyle(color: AppColors.earthTan, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '02:14:32',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.oliveGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF4C7BC)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_rounded, color: Color(0xFFC95743), size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need emergency help?',
                  style: TextStyle(
                    color: Color(0xFF8F3728),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Police Â· Ambulance Â· Embassy',
                  style: TextStyle(color: Color(0xFFB36B5D), fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.arrow_forward_rounded),
            color: const Color(0xFFC95743),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _HeaderButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.deepForestGreen),
        tooltip: 'Notifications',
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Select language',
      onSelected: (_) {},
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'id', child: Text('🇮🇩  Bahasa Indonesia')),
        PopupMenuItem(value: 'en', child: Text('🇬🇧  English')),
        PopupMenuItem(value: 'ar', child: Text('🇸🇦  العربية')),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🇮🇩', style: TextStyle(fontSize: 18)),
            SizedBox(width: 5),
            Text(
              'ID',
              style: TextStyle(
                color: AppColors.deepForestGreen,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            SizedBox(width: 3),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.deepForestGreen,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final _Service service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: service.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(service.icon, color: service.color),
              ),
              const Spacer(),
              Text(
                service.title,
                style: const TextStyle(
                  color: AppColors.deepForestGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                service.subtitle,
                style: const TextStyle(color: AppColors.earthTan, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  final _Destination destination;
  final VoidCallback onTap;

  const _DestinationCard({required this.destination, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: destination.color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 156,
          child: Stack(
            children: [
              Positioned(
                right: -14,
                bottom: -14,
                child: Icon(
                  destination.icon,
                  size: 105,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Align(
                      alignment: Alignment.topRight,
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      destination.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      destination.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Service {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _Service({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _Destination {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _Destination({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
