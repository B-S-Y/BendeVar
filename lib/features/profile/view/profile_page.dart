import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/profile_view_models.dart';

/// 5.01 · Profilim
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final auth = context.watch<AuthViewModel>();
    final vm = context.watch<ProfileViewModel>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    // Başka kullanıcı girdiyse önceki kullanıcının verisi sıfırlanır.
    vm.bindUser(user);
    final details = vm.details;
    final name = details?.displayName ?? user.displayName;
    final department = details?.department ?? user.department;
    final bio = details?.bio ?? user.bio;
    final stats = vm.stats;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          decoration: BoxDecoration(
            color: c.appBar,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppRadius.sheet),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            MediaQuery.paddingOf(context).top + AppSpacing.sm,
            AppSpacing.screen,
            AppSpacing.screen,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.profileTitle,
                      style: AppTypography.title1.copyWith(color: c.onAppBar),
                    ),
                  ),
                  AppIconButton(
                    icon: LucideIcons.settings,
                    tooltip: l.settings,
                    color: c.onAppBar,
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  PhotoImage(
                    path: details?.photoPath,
                    width: AppSizes.avatarLg,
                    height: AppSizes.avatarLg,
                    radius: BorderRadius.circular(AppSizes.avatarLg / 2),
                    fallback: Container(
                      width: AppSizes.avatarLg,
                      height: AppSizes.avatarLg,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.disabledBg,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        user.initials,
                        style: AppTypography.brand.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: AppTypography.title1.copyWith(
                                  color: c.onAppBar,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Tooltip(
                              message: l.profileVerified,
                              child: Icon(
                                LucideIcons.badgeCheck,
                                size: AppSizes.iconAppBar + 2,
                                color: c.accent,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          [
                            if (department.isNotEmpty) department,
                            user.community.shortName,
                          ].join(' · '),
                          style: AppTypography.bodySmall.copyWith(
                            color: c.onHeroMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bio.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  bio,
                  style: AppTypography.bodySmall.copyWith(
                    color: c.onHeroMuted,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Material(
                color: c.disabledBg,
                shape: const StadiumBorder(),
                child: InkWell(
                  key: const Key('profile-edit'),
                  customBorder: const StadiumBorder(),
                  onTap: () => context.push('/profile/edit'),
                  child: SizedBox(
                    height: AppSizes.buttonHeight - AppSpacing.sm,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.pencil,
                          size: AppSizes.iconRow,
                          color: c.textPrimary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          l.edit,
                          style: AppTypography.button.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Stat(
                    key: const Key('profile-stat-rating'),
                    value: Formatters.decimal(
                      stats?.rating ?? user.rating,
                      locale,
                    ),
                    label: l.statRating,
                    star: true,
                    onTap: () => context.push('/profile/reviews'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _Stat(
                    value: '${stats?.transactions ?? user.transactions}',
                    label: l.statTransactions,
                    onTap: () => context.push('/profile/history'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _Stat(
                    value: Formatters.percent(
                      stats?.onTimeRate ?? user.onTimeRate,
                      locale,
                    ),
                    label: l.statOnTime,
                    onTap: () => context.push('/profile/reviews'),
                  ),
                ],
              ),
              if (vm.pending.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l.sectionPending,
                  style: AppTypography.title2.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final p in vm.pending)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _PendingCard(item: p),
                  ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.loansTitle,
                      style: AppTypography.title2.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  AppIconButton(
                    icon: LucideIcons.arrowRight,
                    tooltip: l.profileSeeAll,
                    onPressed: () => context.push('/loans'),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _LoanTile(
                      key: const Key('profile-borrowed'),
                      icon: LucideIcons.arrowDownLeft,
                      label: l.borrowed,
                      count: vm.borrowedCount,
                      onTap: () => context.push('/loans'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _LoanTile(
                      key: const Key('profile-lent'),
                      icon: LucideIcons.arrowUpRight,
                      label: l.lent,
                      count: vm.lentCount,
                      onTap: () => context.push('/loans?dir=lent'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _MenuGroup(
                rows: [
                  _MenuRow(
                    key: const Key('profile-menu-needs'),
                    icon: LucideIcons.listChecks,
                    label: l.profileMenuNeeds,
                    onTap: () => context.push('/profile/needs'),
                  ),
                  _MenuRow(
                    key: const Key('profile-menu-published'),
                    icon: LucideIcons.package,
                    label: l.myPublished,
                    onTap: () => context.push('/my-listings'),
                  ),
                  _MenuRow(
                    key: const Key('profile-menu-history'),
                    icon: LucideIcons.history,
                    label: l.profileMenuHistory,
                    onTap: () => context.push('/profile/history'),
                  ),
                  _MenuRow(
                    key: const Key('profile-menu-favorites'),
                    icon: LucideIcons.heart,
                    label: l.favoritesTitle,
                    onTap: () => context.push('/favorites'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.value,
    required this.label,
    required this.onTap,
    this.star = false,
  });
  final String value;
  final String label;
  final bool star;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardLargeR,
          side: BorderSide(color: c.cardBorder),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardLargeR,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      value,
                      style: AppTypography.title1.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    if (star) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        LucideIcons.star,
                        size: AppSizes.iconRow,
                        color: c.warningFg,
                      ),
                    ],
                  ],
                ),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.item});
  final ProfilePending item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final (fg, bg, icon, title, sub) = switch (item.kind) {
      PendingProfileKind.newResponses => (
        c.infoFg,
        c.infoBg,
        LucideIcons.inbox,
        l.pendingNewResponses(item.count),
        item.itemTitle,
      ),
      PendingProfileKind.overdue => (
        c.errorFg,
        c.errorBg,
        LucideIcons.calendarX,
        l.daysLate(item.daysLate),
        item.itemTitle,
      ),
      PendingProfileKind.handover => (
        c.warningFg,
        c.warningBg,
        LucideIcons.qrCode,
        l.pendingHandover,
        item.when == null
            ? item.itemTitle
            : '${item.itemTitle} · '
                  '${Formatters.weekdayLong(item.when!, locale)}',
      ),
    };
    final target = item.targetId;
    return Material(
      color: bg,
      borderRadius: AppRadius.cardLargeR,
      child: InkWell(
        borderRadius: AppRadius.cardLargeR,
        onTap: () => target == null
            ? context.push('/profile/needs')
            : context.push('/deals/$target'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(icon, size: AppSizes.iconAppBar + 2, color: fg),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyStrong.copyWith(color: fg),
                    ),
                    Text(
                      sub,
                      style: AppTypography.bodySmall.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: AppSizes.iconAppBar,
                color: fg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoanTile extends StatelessWidget {
  const _LoanTile({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardLargeR,
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardLargeR,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppSizes.avatar - AppSpacing.sm,
                height: AppSizes.avatar - AppSpacing.sm,
                decoration: BoxDecoration(
                  color: c.disabledBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppSizes.iconAppBar,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                label,
                style: AppTypography.title2.copyWith(color: c.textPrimary),
              ),
              Text(
                '$count',
                style: AppTypography.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tek kart içinde ayraçlı menü (5.01 alt kısım).
class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardLargeR,
        side: BorderSide(color: c.cardBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.cardBorder),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconAppBar, color: c.textPrimary),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyStrong.copyWith(color: c.textPrimary),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: AppSizes.iconAppBar,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
