import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/emergency/emergency_page.dart';
import 'package:arabic_tour/ui/profile/edit_profile_page.dart';
import 'package:arabic_tour/ui/setting/about_page.dart';
import 'package:arabic_tour/ui/setting/faq_page.dart';
import 'package:arabic_tour/ui/setting/language/language_page.dart';
import 'package:arabic_tour/ui/setting/location_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool _isLoading = true;
  bool _isGuest = false;
  String _name = '';
  String _email = '';
  String? _avatarUrl;
  String _role = 'traveler';

  static const _languageNames = {
    'ar': 'العربية',
    'en': 'English',
    'id': 'Indonesia',
  };

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      if (user.isAnonymous) {
        if (mounted) {
          setState(() {
            _isGuest = true;
            _isLoading = false;
          });
        }
        return;
      }

      final response = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final meta = user.userMetadata ?? {};
      final fallbackName = (meta['full_name'] ??
              meta['name'] ??
              user.email?.split('@')[0] ??
              'User')
          .toString();
      final fallbackAvatar =
          (meta['avatar_url'] ?? meta['picture'])?.toString();

      if (!mounted) return;
      setState(() {
        _isGuest = false;
        _name = (response?['full_name'] as String?)?.trim().isNotEmpty == true
            ? response!['full_name'] as String
            : fallbackName;
        _email = user.email ?? '';
        _avatarUrl =
            (response?['avatar_url'] as String?)?.trim().isNotEmpty == true
                ? response!['avatar_url'] as String
                : fallbackAvatar;
        _role = (response?['role'] as String?) ?? 'traveler';
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfilePage()),
    );
    if (result == true) _loadUserProfile();
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: Text(
          l10n.logout,
          style: const TextStyle(
            color: AppColors.landingInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.logoutConfirmMessage,
          style: const TextStyle(color: AppColors.mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancelAction,
              style: const TextStyle(color: AppColors.landingForest),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.logout,
              style: const TextStyle(
                color: Color(0xFFC2343A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = context.watch<LanguageBloc>().state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          l10n.myProfile,
          style: const TextStyle(
            color: AppColors.landingInk,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.landingForest),
            )
          : RefreshIndicator(
              color: AppColors.landingForest,
              onRefresh: _loadUserProfile,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isGuest)
                      _buildGuestCard(l10n)
                    else
                      _buildProfileCard(l10n),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickTile(
                            icon: Icons.favorite_border_rounded,
                            label: l10n.favourites,
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickTile(
                            icon: Icons.download_outlined,
                            label: l10n.downloads,
                            enabled: !_isGuest,
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                    if (!_isGuest) ...[
                      const SizedBox(height: 14),
                      _buildSubscriptionBanner(l10n),
                    ],
                    const SizedBox(height: 22),
                    _buildSection(
                      title: l10n.preferences,
                      items: [
                        _MenuItem(
                          icon: Icons.language_outlined,
                          title: l10n.language,
                          trailingText: _languageNames[languageCode],
                          onTap: () => _push(const LanguageSettingsPage()),
                        ),
                        _MenuItem(
                          icon: Icons.location_on_outlined,
                          title: l10n.location,
                          onTap: () => _push(const LocationPage()),
                        ),
                        _MenuItem(
                          icon: Icons.emergency_outlined,
                          title: l10n.emergency,
                          onTap: () => _push(const EmergencyPage()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildSection(
                      title: l10n.support,
                      items: [
                        _MenuItem(
                          icon: Icons.help_outline_rounded,
                          title: l10n.helpFaq,
                          onTap: () => _push(const FaqPage()),
                        ),
                        _MenuItem(
                          icon: Icons.info_outline_rounded,
                          title: l10n.aboutTerms,
                          onTap: () => _push(const AboutPage()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildSection(
                      title: l10n.appData,
                      items: [
                        _MenuItem(
                          icon: Icons.cleaning_services_outlined,
                          title: l10n.clearCache,
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: Icons.history_rounded,
                          title: l10n.clearHistory,
                          onTap: () {},
                        ),
                      ],
                    ),
                    if (!_isGuest) ...[
                      const SizedBox(height: 24),
                      _buildLogoutButton(l10n),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProfileCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(radius: 26),
      child: Row(
        children: [
          _buildAvatar(_avatarUrl),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.landingInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.mistChip,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        _role == 'admin' ? l10n.roleAdmin : l10n.roleTraveler,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.landingForest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _openEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: Text(
                    l10n.editProfile,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.landingForest,
                    side: const BorderSide(color: AppColors.landingForest, width: 1.5),
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(radius: 26),
      child: Column(
        children: [
          Row(
            children: [
              _buildAvatar(null),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.guestName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.landingInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.guestProfileDesc,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.landingInk,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    l10n.signIn,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.landingForest,
                    side: const BorderSide(color: AppColors.landingForest, width: 1.5),
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    l10n.signUp,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    final hasAvatar = url != null && url.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.landingForest, width: 3),
      ),
      child: CircleAvatar(
        radius: 38,
        backgroundColor: AppColors.mistChip,
        backgroundImage: hasAvatar ? NetworkImage(url) : null,
        child: hasAvatar
            ? null
            : const Icon(Icons.person, size: 38, color: Color(0xFF8FA394)),
      ),
    );
  }

  Widget _buildQuickTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: DecoratedBox(
        decoration: _cardDecoration(radius: 22),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _iconBox(icon),
                  const SizedBox(height: 20),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.landingInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubscriptionBanner(AppLocalizations l10n) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.landingForest, AppColors.landingMoss],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x4D1E3A2E), blurRadius: 28, offset: Offset(0, 12)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.landingInk.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.landingInk,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.subscription,
                        style: const TextStyle(
                          color: AppColors.landingInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.manageSubscription,
                        style: const TextStyle(color: AppColors.lightSage, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.landingInk),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
        ),
        Container(
          decoration: _cardDecoration(radius: 22),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                ListTile(
                  minTileHeight: 56,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  leading: Icon(items[i].icon, color: AppColors.landingForest),
                  title: Text(
                    items[i].title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.landingInk,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (items[i].trailingText != null)
                        Text(
                          items[i].trailingText!,
                          style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                        ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A978E)),
                    ],
                  ),
                  onTap: items[i].onTap,
                ),
                if (i != items.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 18,
                    endIndent: 18,
                    color: Color(0xFFE3E9E1),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _confirmLogout,
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(
          l10n.logout,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFC2343A),
          side: const BorderSide(color: Color(0xFFE5484D), width: 1.5),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.mistChip,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppColors.landingForest, size: 22),
    );
  }

  BoxDecoration _cardDecoration({required double radius}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(color: Color(0x140F1F17), blurRadius: 24, offset: Offset(0, 8)),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  final String? trailingText;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });
}