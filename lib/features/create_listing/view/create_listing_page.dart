import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/utils/photo_picker.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/date_range_sheet.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/create_listing_view_model.dart';
import 'form_widgets.dart';
import 'listing_preview.dart';
import 'photo_sheet.dart';

/// 3.02 · İlan: tek sayfa form, 3.11 · İhtiyaç: tek sayfa form; 3.06 / 3.12
/// önizleme; 3.14a / 3.15a düzenleme (aynı ViewModel, [CreateListingViewModel.editing]).
class CreateListingPage extends StatelessWidget {
  const CreateListingPage({super.key});

  Future<void> _leave(BuildContext context, CreateListingViewModel vm) async {
    final l = AppLocalizations.of(context);
    if (!vm.isDirty) {
      context.pop();
      return;
    }
    final leave = await showConfirmSheet(
      context,
      title: l.exitFormTitle,
      messages: const [],
      cancelLabel: l.cancel,
      confirmLabel: l.exitFormLeave,
    );
    if (leave && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreateListingViewModel>();
    return PopScope(
      canPop: !vm.isDirty && !vm.previewing,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (vm.previewing) {
          vm.backToForm();
        } else {
          _leave(context, vm);
        }
      },
      child: vm.previewing
          ? ListingPreviewPage(onPublished: (l) => _published(context, l))
          : _FormView(onClose: () => _leave(context, vm)),
    );
  }

  void _published(BuildContext context, Listing listing) =>
      context.pushReplacement('/published/${listing.id}');
}

class _FormView extends StatelessWidget {
  const _FormView({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<CreateListingViewModel>();
    final isIlan = vm.isIlan;
    final locale = Localizations.localeOf(context).languageCode;

    Future<void> pickDates() async {
      final r = await showDateRangeSheet(context, start: vm.from, end: vm.to);
      if (r != null) vm.setRange(r.start, r.end);
    }

    Future<void> submit() async {
      if (vm.isEdit) {
        final saved = await vm.saveEdit();
        if (saved != null && context.mounted) {
          // Çıkış onayı bayrağı temizlendikten sonraki karede kapat.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) context.pop(true);
          });
        }
      } else {
        vm.goPreview();
      }
    }

    final title = vm.isEdit
        ? l.editTitle
        : (isIlan ? l.newListingTitle : l.newNeedTitle);
    final datesError = vm.datesMissingError
        ? l.errorDatesRequired
        : (vm.datesOrderError ? l.errorDatesOrder : null);
    final datesLabel = isIlan ? l.fieldAvailability : l.fieldNeededWhen;
    final fromText = vm.from == null
        ? l.datePick
        : Formatters.dayMonth(vm.from!, locale);
    final toText = vm.to == null
        ? l.datePick
        : Formatters.dayMonth(vm.to!, locale);

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: c.card,
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              left: AppSpacing.xs,
            ),
            height:
                MediaQuery.paddingOf(context).top +
                AppSizes.tapTarget +
                AppSpacing.sm,
            child: Row(
              children: [
                AppIconButton(
                  key: const Key('form-close'),
                  icon: LucideIcons.x,
                  tooltip: l.close,
                  onPressed: onClose,
                ),
                Text(
                  title,
                  style: AppTypography.appBar.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                if (vm.errorCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: FormBanner(
                      key: const Key('form-banner'),
                      kind: BannerKind.error,
                      text: l.formErrorBanner(vm.errorCount),
                    ),
                  ),
                FormCard(
                  title: l.sectionItem,
                  children: [
                    if (isIlan) ...[
                      FormLabel(l.fieldPhotos),
                      _Photos(vm: vm),
                      if (vm.photoError) FormError(l.errorPhotoRequired),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    AppTextField(
                      fieldKey: const Key('title-field'),
                      label: l.fieldTitle,
                      hint: isIlan ? l.hintTitleListing : l.hintTitleNeed,
                      initialValue: vm.title,
                      onChanged: vm.setTitle,
                      errorText: vm.titleError ? l.errorTitleRequired : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FormLabel(l.fieldCategory),
                    TwoColumnGrid(
                      children: [
                        for (final cat in ListingCategory.values)
                          if (cat != ListingCategory.other)
                            CategoryChip(
                              label: Labels.category(l, cat),
                              selected: vm.category == cat,
                              expand: true,
                              onTap: () => vm.setCategory(cat),
                            ),
                      ],
                    ),
                    if (vm.categoryError) FormError(l.errorCategoryRequired),
                    if (isIlan) ...[
                      const SizedBox(height: AppSpacing.lg),
                      FormLabel(l.fieldCondition),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final cond in ListingCondition.values)
                            CategoryChip(
                              label: Labels.condition(l, cond),
                              selected: vm.condition == cond,
                              onTap: () => vm.setCondition(cond),
                            ),
                        ],
                      ),
                      if (vm.conditionError)
                        FormError(l.errorConditionRequired),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      fieldKey: const Key('description-field'),
                      label: l.fieldDescription,
                      minLines: 3,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      initialValue: vm.description,
                      onChanged: vm.setDescription,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FormCard(
                  title: l.sectionTerms,
                  children: [
                    FormLabel(datesLabel),
                    Row(
                      children: [
                        Expanded(
                          child: DateField(
                            key: const Key('date-from'),
                            text: fromText,
                            filled: vm.from != null,
                            error: datesError != null,
                            onTap: pickDates,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: DateField(
                            key: const Key('date-to'),
                            text: toText,
                            filled: vm.to != null,
                            error: datesError != null,
                            onTap: pickDates,
                          ),
                        ),
                      ],
                    ),
                    if (datesError != null) FormError(datesError),
                    if (isIlan) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        fieldKey: const Key('max-loan-field'),
                        label: l.fieldMaxLoan,
                        hint: l.hintMaxLoan,
                        initialValue: vm.maxLoanText,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: vm.setMaxLoan,
                      ),
                    ] else ...[
                      const SizedBox(height: AppSpacing.lg),
                      FormLabel(l.fieldUrgency),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final u in Urgency.values)
                            CategoryChip(
                              label: Labels.urgency(l, u),
                              selected: vm.urgency == u,
                              onTap: () => vm.setUrgency(u),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FormLabel(l.fieldPrice),
                    AppSegmentedControl<bool>(
                      value: vm.paid,
                      onChanged: vm.setPaid,
                      segments: [
                        AppSegment(
                          value: false,
                          label: l.priceFree,
                          key: const Key('price-free'),
                        ),
                        AppSegment(
                          value: true,
                          label: l.pricePaid,
                          key: const Key('price-paid'),
                        ),
                      ],
                    ),
                    if (vm.paid) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        fieldKey: const Key('price-field'),
                        hint: l.priceAmountHint,
                        initialValue: vm.priceText,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: vm.setPriceText,
                        errorText: vm.priceError ? l.errorPriceRequired : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          CategoryChip(
                            label: l.priceDaily,
                            selected: vm.priceUnit == PriceUnit.daily,
                            onTap: () => vm.setPriceUnit(PriceUnit.daily),
                          ),
                          if (isIlan)
                            CategoryChip(
                              label: l.priceWeekly,
                              selected: vm.priceUnit == PriceUnit.weekly,
                              onTap: () => vm.setPriceUnit(PriceUnit.weekly),
                            ),
                          CategoryChip(
                            label: l.priceTotal,
                            selected: vm.priceUnit == PriceUnit.total,
                            onTap: () => vm.setPriceUnit(PriceUnit.total),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FormCard(
                  title: l.sectionShare,
                  children: [
                    if (vm.communities.isNotEmpty) ...[
                      FormLabel(l.fieldCommunities),
                      for (final com in vm.communities)
                        AppCheckbox(
                          checkboxKey: Key('community-${com.id}'),
                          value: vm.selectedCommunityIds.contains(com.id),
                          label: com.name,
                          onChanged: (_) => vm.toggleCommunity(com.id),
                        ),
                      if (vm.communityError)
                        FormError(l.errorCommunityRequired),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppTextField(
                      fieldKey: const Key('pickup-field'),
                      label: l.fieldPickup,
                      hint: l.hintPickup,
                      initialValue: vm.pickupPlace,
                      onChanged: vm.setPickup,
                      suffix: Icon(
                        LucideIcons.mapPin,
                        size: AppSizes.iconAppBar,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.md + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              color: c.card,
              border: Border(top: BorderSide(color: c.divider)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (vm.publishFailed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: FormBanner(
                      key: const Key('publish-error'),
                      kind: BannerKind.error,
                      text: l.publishFailed,
                    ),
                  ),
                PrimaryButton(
                  key: const Key('form-submit'),
                  label: vm.isEdit
                      ? l.saveChanges
                      : (vm.publishFailed ? l.publishRetry : l.preview),
                  loading: vm.saving,
                  onPressed: submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3.04 · Kaynağı sorar, fotoğrafı alır ve forma ekler. İzin verilmezse ya da
/// cihaz hata verirse SnackBar gösterir; vazgeçilirse sessizce döner.
Future<void> _addPhoto(BuildContext context, CreateListingViewModel vm) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final source = await showPhotoSheet(context);
  if (source == null) return;
  try {
    final path = await PhotoPicker.current.pick(source);
    if (path != null) vm.addPhoto(path);
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.photoFailed)));
  }
}

/// 3.02 · Fotoğraflar: "Ekle" kutusu ve eklenen fotoğraflar.
class _Photos extends StatelessWidget {
  const _Photos({required this.vm});

  final CreateListingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (vm.photoCount < CreateListingViewModel.maxPhotos)
          InkWell(
            key: const Key('photo-add'),
            borderRadius: AppRadius.thumbR,
            onTap: () => _addPhoto(context, vm),
            child: DashedBox(
              size: AppSizes.photoTile,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.camera,
                    size: AppSizes.iconAppBar + 2,
                    color: c.textPrimary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l.photoAdd,
                    style: AppTypography.label.copyWith(color: c.infoFg),
                  ),
                ],
              ),
            ),
          ),
        for (var i = 0; i < vm.photoCount; i++)
          SizedBox(
            width: AppSizes.photoTile,
            height: AppSizes.photoTile,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PhotoThumb(
                  key: Key('photo-$i'),
                  path: vm.photos[i],
                  size: AppSizes.photoTile,
                ),
                Positioned(
                  top: -AppSpacing.md,
                  right: -AppSpacing.md,
                  child: AppIconButton(
                    key: Key('photo-remove-$i'),
                    icon: LucideIcons.x,
                    tooltip: l.photoRemove,
                    size: AppSizes.iconRow,
                    onPressed: () => vm.removePhotoAt(i),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
