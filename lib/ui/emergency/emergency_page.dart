import 'package:arabic_tour/bloc/emergency/emergency_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/emergency.dart';
import 'package:arabic_tour/data/repositories/emergency.dart';
import 'package:arabic_tour/ui/emergency/emergency_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Daftar kontak darurat.
/// - User: hanya melihat daftar nomor (kontak nonaktif disembunyikan).
/// - Admin: sama, ditambah FAB "+" untuk tambah, serta ikon edit & hapus per kartu.
class EmergencyPage extends StatelessWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmergencyBloc(repository: EmergencyRepository()),
      child: const _EmergencyView(),
    );
  }
}

class _EmergencyView extends StatefulWidget {
  const _EmergencyView();

  @override
  State<_EmergencyView> createState() => _EmergencyViewState();
}

class _EmergencyViewState extends State<_EmergencyView> {
  final EmergencyRepository _repository = EmergencyRepository();

  bool _isAdmin = false;
  bool _loading = true;
  // Daftar terakhir yang berhasil dimuat, supaya list tidak kosong saat aksi tulis.
  List<EmergencyContactModel> _contacts = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final admin = await _repository.isCurrentUserAdmin();
    if (!mounted) return;
    setState(() => _isAdmin = admin);
    context.read<EmergencyBloc>().add(const LoadAdminEmergencyContacts());
  }

  void _onBlocState(BuildContext context, EmergencyState state) {
    if (state is EmergencyLoaded) {
      setState(() {
        _contacts = state.contacts;
        _loading = false;
      });
    } else if (state is EmergencyActionSuccess) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    } else if (state is EmergencyError) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  /// Untuk user, kontak nonaktif tidak ditampilkan.
  List<EmergencyContactModel> get _visible =>
      _isAdmin ? _contacts : _contacts.where((c) => c.is_active).toList();

  Future<void> _openForm(EmergencyContactModel? existing) async {
    final bloc = context.read<EmergencyBloc>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: EmergencyFormPage(existingContact: existing),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(EmergencyContactModel c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kontak?'),
        content: Text('${c.name_id ?? c.name_ar} (${c.phone}) akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    context.read<EmergencyBloc>().add(DeleteEmergencyContactRequested(c.id));
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final visible = _visible;

    return BlocConsumer<EmergencyBloc, EmergencyState>(
      listener: _onBlocState,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.lightSage,
          appBar: AppBar(
            backgroundColor: AppColors.darkRed,
            foregroundColor: AppColors.white,
            title: const Text('Emergency'),
          ),
          floatingActionButton: _isAdmin
              ? FloatingActionButton(
                  backgroundColor: AppColors.darkRed,
                  foregroundColor: AppColors.white,
                  tooltip: 'Tambah kontak',
                  onPressed: () => _openForm(null),
                  child: const Icon(Icons.add),
                )
              : null,
          body: _loading && _contacts.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.darkRed),
                )
              : RefreshIndicator(
                  color: AppColors.darkRed,
                  onRefresh: () async {
                    context
                        .read<EmergencyBloc>()
                        .add(const RefreshEmergencyContacts());
                  },
                  child: visible.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(40),
                              child: Text(
                                state is EmergencyError
                                    ? state.message
                                    : 'Belum ada kontak darurat.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final c = visible[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ContactCard(
                                contact: c,
                                languageCode: languageCode,
                                isAdmin: _isAdmin,
                                onEdit: () => _openForm(c),
                                onDelete: () => _confirmDelete(c),
                              ),
                            );
                          },
                        ),
                ),
        );
      },
    );
  }
}

/// Nama kontak sesuai bahasa aplikasi, fallback ke name_ar (wajib terisi).
String _contactName(EmergencyContactModel c, String languageCode) {
  final localized = switch (languageCode) {
    'en' => c.name_en,
    'id' => c.name_id,
    _ => c.name_ar,
  };
  if (localized != null && localized.trim().isNotEmpty) return localized;
  return c.name_ar;
}

class _ContactCard extends StatelessWidget {
  final EmergencyContactModel contact;
  final String languageCode;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.contact,
    required this.languageCode,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = contact;
    final name = _contactName(c, languageCode);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.darkRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.phone_in_talk_outlined,
              color: AppColors.darkRed,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.phone,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
                if (!c.is_active)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Nonaktif',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isAdmin) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined, color: AppColors.darkOlive),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}
