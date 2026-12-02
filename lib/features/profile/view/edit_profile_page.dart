import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/photo_picker.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../create_listing/view/photo_sheet.dart';
import '../viewmodel/profile_view_models.dart';
import 'profile_widgets.dart';

/// 5.02 · Profili düzenle
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _department = TextEditingController();
  final _bio = TextEditingController();
  final Set<String> _points = {};
  String? _photo;
  bool _ready = false;
  bool _saving = false;
  bool _nameError = false;

  @override
  void dispose() {
    _name.dispose();
    _department.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _prefill(ProfileDetails d) {
    if (_ready) return;
    _ready = true;
    _name.text = d.displayName;
    _department.text = d.department;
    _bio.text = d.bio;
    _points.addAll(d.deliveryPoints);
    _photo = d.photoPath;
  }

  /// "Fotoğrafı değiştir": kamera ya da galeri (Kişi 3'ün 3.04 sayfası).
  Future<void> _pickPhoto() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final source = await showPhotoSheet(context);
    if (source == null) return;
    try {
      final path = await PhotoPicker.current.pick(source);
      if (path != null && mounted) setState(() => _photo = path);
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.photoFailed)));
    }
  }

  Future<void> _save(ProfileViewModel vm) async {
    final current = vm.details;
    if (current == null) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    await vm.save(
      current.copyWith(
        displayName: name,
        department: _department.text.trim(),
        bio: _bio.text.trim(),
        deliveryPoints: [
          for (final p in vm.pointOptions)
            if (_points.contains(p)) p,
        ],
        photoPath: _photo,
      ),
    );
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.profileSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<ProfileViewModel>();
    final user = context.watch<AuthViewModel>().user;
    final details = vm.details;
    if (details != null) _prefill(details);

    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(
            title: l.profileEditTitle,
            leading: TopBarLeading.close,
            actions: [
              TextButton(
                key: const Key('profile-save'),
                onPressed: details == null || _saving ? null : () => _save(vm),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSizes.tapTarget,
                    AppSizes.tapTarget,
                  ),
                  foregroundColor: c.onAppBar,
                ),
                child: Text(
                  l.save,
                  style: AppTypography.buttonSmall.copyWith(
                    color: c.onAppBar,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          Expanded(
            child: details == null
                ? const ProfileLoading()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.sm,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    children: [
                      Center(
                        child: PhotoImage(
                          key: const Key('edit-photo'),
                          path: _photo,
                          width: ProfileSizes.avatarEdit,
                          height: ProfileSizes.avatarEdit,
                          radius: BorderRadius.circular(
                            ProfileSizes.avatarEdit / 2,
                          ),
                          fallback: PeerAvatar(
                            name: _name.text.isEmpty
                                ? (user?.displayName ?? '')
                                : _name.text,
                            size: ProfileSizes.avatarEdit,
                          ),
                        ),
                      ),
                      Center(
                        child: TextButton.icon(
                          key: const Key('edit-change-photo'),
                          onPressed: _pickPhoto,
                          style: TextButton.styleFrom(
                            foregroundColor: c.accent,
                            minimumSize: const Size(
                              AppSizes.tapTarget,
                              AppSizes.tapTarget,
                            ),
                          ),
                          icon: Icon(
                            LucideIcons.camera,
                            size: AppSizes.iconRow,
                            color: c.accent,
                          ),
                          label: Text(
                            l.profileChangePhoto,
                            style: AppTypography.label.copyWith(
                              color: c.accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        fieldKey: const Key('edit-name'),
                        label: l.nameLabel,
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        errorText: _nameError ? l.profileNameRequired : null,
                        onChanged: (_) => setState(() => _nameError = false),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        fieldKey: const Key('edit-department'),
                        label: l.profileDepartment,
                        controller: _department,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        fieldKey: const Key('edit-bio'),
                        label: l.profileBio,
                        controller: _bio,
                        minLines: 2,
                        maxLines: 4,
                        maxLength: ProfileSizes.bioMax,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l.profileBioCount(
                          _bio.text.length,
                          ProfileSizes.bioMax,
                        ),
                        style: AppTypography.caption.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: l.emailLabel,
                        initialValue: user?.email ?? '',
                        enabled: false,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l.profileDeliveryPoints,
                        style: AppTypography.label.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          for (final p in vm.pointOptions)
                            ProfileFilterChip(
                              label: p,
                              selected: _points.contains(p),
                              onTap: () => setState(
                                () => _points.contains(p)
                                    ? _points.remove(p)
                                    : _points.add(p),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
