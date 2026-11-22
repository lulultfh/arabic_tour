import 'package:arabic_tour/bloc/emergency/emergency_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/emergency.dart';
import 'package:arabic_tour/data/repositories/emergency.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/emergency/emergency_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    } else if (state is EmergencyError) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  }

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

  Future<void> _confirmDelete(
    EmergencyContactModel c,
    AppLocalizations l10n,
  ) async {
    final contactTitle = _contactName(c, l10n.localeName);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          l10n.deleteContactTitle,
          style: const TextStyle(
            color: AppColors.landingInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.confirmDeleteContactContent(contactTitle, c.phone),
          style: const TextStyle(color: AppColors.mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancelAction,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.deleteAction,
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    context.read<EmergencyBloc>().add(DeleteEmergencyContactRequested(c.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = l10n.localeName;
    final visible = _visible;

    return BlocConsumer<EmergencyBloc, EmergencyState>(
      listener: _onBlocState,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: AppBar(
            backgroundColor: AppColors.pageBackground,
            foregroundColor: AppColors.landingInk,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              l10n.emergency,
              style: const TextStyle(
                color: AppColors.landingInk,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          floatingActionButton: _isAdmin
              ? FloatingActionButton(
                  backgroundColor: AppColors.landingForest,
                  foregroundColor: AppColors.white,
                  tooltip: l10n.addContactTooltip,
                  onPressed: () => _openForm(null),
                  child: const Icon(Icons.add),
                )
              : null,
          body: _loading && _contacts.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.landingForest,
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.landingForest,
                  backgroundColor: AppColors.white,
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
                              child: Column(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: AppColors.mistChip,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.phone_in_talk_outlined,
                                      color: AppColors.landingForest,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state is EmergencyError
                                        ? state.message
                                        : l10n.noEmergencyContacts,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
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
                                onDelete: () => _confirmDelete(c, l10n),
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
    final l10n = AppLocalizations.of(context)!;
    final c = contact;
    final name = _contactName(c, languageCode);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.is_active
              ? AppColors.softBorder
              : AppColors.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.is_active
                  ? AppColors.darkRed.withValues(alpha: 0.08)
                  : AppColors.mistChip,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.phone_in_talk_outlined,
              color: c.is_active ? AppColors.darkRed : AppColors.mutedText,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.landingInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.phone,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedText,
                  ),
                ),
                if (!c.is_active)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        l10n.inactiveStatus,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isAdmin) ...[
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(
                Icons.edit_outlined,
                color: AppColors.landingForest,
              ),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}