import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/ui/profile/edit_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool _isLoading = true;
  String _name = 'Loading...';
  String _email = 'loading@email.com';
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // Fungsi untuk mengambil data profil user dari Supabase
  Future<void> _loadUserProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        setState(() {
          _name = response['full_name'] ?? user.email?.split('@')[0] ?? 'User';
          _email = user.email ?? '';
          _avatarUrl = response['avatar_url']; 
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkRed),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                            ? NetworkImage(_avatarUrl!) as ImageProvider
                            : null,
                        child: (_avatarUrl == null || _avatarUrl!.isEmpty)
                            ? const Icon(Icons.person, size: 40, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _email,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const EditProfilePage(),
                                  ),
                                );
                                
                                if (result == true) {
                                  _loadUserProfile(); 
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.darkRed,
                                side: const BorderSide(color: AppColors.darkRed),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                              ),
                              child: const Text(
                                'Edit Profile', 
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildProfileMenuItem(
                          icon: Icons.favorite_border,
                          title: 'Favourites',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.download_outlined,
                          title: 'Downloads',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.language_outlined,
                          title: 'Language',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.location_on_outlined,
                          title: 'Location',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.card_membership_outlined,
                          title: 'Subscription',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.help_outline_rounded,
                          title: 'Pusat Bantuan & FAQ',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.info_outline_rounded,
                          title: 'Tentang Kami & Syarat Ketentuan',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.cleaning_services_outlined,
                          title: 'Clear Cache',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.history_rounded,
                          title: 'Clear History',
                          onTap: () {},
                        ),
                        _buildProfileMenuItem(
                          icon: Icons.logout_rounded,
                          title: 'Log out',
                          textColor: AppColors.error,
                          iconColor: AppColors.error,
                          showDivider: false,
                          onTap: () async {
                            await supabase.auth.signOut();
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/login',
                                (route) => false,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color textColor = Colors.black87,
    Color iconColor = Colors.black54,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: iconColor),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.grey,
          ),
          onTap: onTap,
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 0.5, indent: 56, endIndent: 20),
      ],
    );
  }
}