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
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../profile/viewmodel/profile_view_models.dart';
import '../viewmodel/messages_view_models.dart';

/// 4.03–4.05 · Sohbet (karşılık kartı, kabul/ret, anlaşma özeti, ⋮ menüsü)
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _text = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(ChatViewModel vm) async {
    final ok = await vm.send(_text.text);
    if (!ok) return;
    _text.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<ChatViewModel>();
    final chat = vm.chat;
    if (chat == null) {
      return Scaffold(appBar: AppBar(title: Text(l.messagesTitle)));
    }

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
                AppSizes.avatar +
                AppSpacing.md,
            child: Row(
              children: [
                AppIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: l.back,
                  onPressed: () => context.pop(),
                ),
                AppAvatar(
                  initials: chat.peerInitials,
                  tone: chat.peerTone,
                  size: AppSizes.avatar - AppSpacing.md,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    chat.peerName,
                    style: AppTypography.title2.copyWith(color: c.textPrimary),
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.ellipsisVertical,
                  tooltip: l.more,
                  onPressed: () => _openChatMenu(context, vm, chat),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.cardBorder),
          Container(
            color: c.card,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: InkWell(
              key: const Key('chat-listing'),
              borderRadius: AppRadius.buttonR,
              // İlana/ihtiyaca git; ilansız (doğrudan) sohbette dokunulmaz.
              onTap: chat.listingId.isEmpty
                  ? null
                  : () => context.push('/listing/${chat.listingId}'),
              child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: c.disabledBg,
                borderRadius: AppRadius.buttonR,
              ),
              child: Row(
                children: [
                  Container(
                    width: AppSizes.avatar - AppSpacing.sm,
                    height: AppSizes.avatar - AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: c.card.withValues(alpha: 0.6),
                      borderRadius: AppRadius.buttonSmallR,
                    ),
                    child: Icon(
                      LucideIcons.archive,
                      size: AppSizes.iconRow,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  ListingKindBadge(kind: chat.listingKind),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      chat.listingTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title2.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                for (final (i, m) in chat.messages.indexed) ...[
                  // Gün değişince ayraç: "Bugün", "Dün", "Cuma", "10 Ara".
                  if (i == 0 ||
                      !Formatters.sameDay(
                        chat.messages[i - 1].sentAt,
                        m.sentAt,
                      ))
                    _DayDivider(date: m.sentAt),
                  _Bubble(
                    chat: chat,
                    message: m,
                    onAccept: () => vm.respond(m, accept: true),
                    onReject: () => vm.respond(m, accept: false),
                  ),
                ],
                if (chat.agreement != null)
                  _AgreementCard(
                    agreement: chat.agreement!,
                    chatId: chat.id,
                    dealId: chat.dealId,
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.card,
              border: Border(top: BorderSide(color: c.cardBorder)),
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('message-field'),
                    controller: _text,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(vm),
                    style: AppTypography.body.copyWith(color: c.textPrimary),
                    decoration: InputDecoration(
                      hintText: l.messageHint,
                      hintStyle: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                      filled: true,
                      fillColor: c.card,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md + AppSpacing.xs,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.fullR,
                        borderSide: BorderSide(color: c.fieldBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullR,
                        borderSide: BorderSide(color: c.fieldBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullR,
                        borderSide: BorderSide(
                          color: c.accent,
                          width: AppSizes.focusRing,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filled(
                  key: const Key('send-button'),
                  tooltip: l.send,
                  onPressed: () => _send(vm),
                  style: IconButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    fixedSize: const Size(
                      AppSizes.tapTarget + AppSpacing.sm,
                      AppSizes.tapTarget + AppSpacing.sm,
                    ),
                  ),
                  icon: const Icon(LucideIcons.send, size: AppSizes.iconAppBar),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.chat,
    required this.message,
    required this.onAccept,
    required this.onReject,
  });
  final Chat chat;
  final Message message;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final mine = message.fromMe;
    final isResponse = message.kind == MessageKind.response;

    final Widget content;
    if (isResponse) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.archive,
                size: AppSizes.iconRow,
                color: c.accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                chat.listingKind == ListingKind.ilan
                    ? l.bubbleNeedIt
                    : l.bubbleHaveIt,
                style: AppTypography.label.copyWith(color: c.accent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message.text,
            style: AppTypography.body.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (message.accepted)
            StatusPill(
              label: l.accepted,
              fg: c.successFg,
              bg: c.successBg,
              icon: LucideIcons.circleCheck,
            )
          else if (message.rejected)
            StatusPill(
              label: l.rejected,
              fg: c.errorFg,
              bg: c.errorBg,
              icon: LucideIcons.ban,
            )
          else
            StatusPill(
              label: l.pending,
              fg: c.warningFg,
              bg: c.warningBg,
              icon: LucideIcons.clock,
            ),
          // Karşı taraftan gelen, bekleyen karşılık: ilan/ihtiyaç sahibi yanıtlar.
          if (!mine && message.isPending) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    key: Key('accept-${message.id}'),
                    label: l.acceptAction,
                    small: true,
                    onPressed: onAccept,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SecondaryButton(
                    key: Key('reject-${message.id}'),
                    label: l.rejectAction,
                    small: true,
                    onPressed: onReject,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    } else {
      content = Text(
        message.text,
        style: AppTypography.body.copyWith(
          color: mine ? c.onPrimary : c.textPrimary,
        ),
      );
    }

    final decoration = isResponse
        ? BoxDecoration(
            color: c.card,
            borderRadius: AppRadius.cardLargeR,
            border: Border.all(
              color: mine ? c.primary : c.divider,
              width: AppSizes.borderStrong,
            ),
          )
        : BoxDecoration(
            color: mine ? c.primary : c.card,
            borderRadius: AppRadius.cardLargeR,
            border: mine ? null : Border.all(color: c.cardBorder),
          );

    final locale = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: decoration,
              child: content,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Mesaj saati (14:20).
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              Formatters.time(message.sentAt, locale),
              style: AppTypography.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sohbette gün ayracı (ortada küçük etiket).
class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: c.disabledBg,
            borderRadius: AppRadius.fullR,
          ),
          child: Text(
            Formatters.dayLabel(l, date, DateTime.now(), locale),
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// "Anlaşma özeti" kartı: teslim yeri, süre, ücret.
class _AgreementCard extends StatelessWidget {
  const _AgreementCard({
    required this.agreement,
    required this.chatId,
    this.dealId = '',
  });
  final Agreement agreement;
  final String chatId;

  /// Ödünç işlemi (Kişi 5); sohbette yazılıysa doğrudan açılır.
  final String dealId;

  /// "Anlaşma detayı": bu sohbetin ödünç işlemini (5.10–5.13) açar. Sohbette
  /// [dealId] yoksa işlemler arasında aranır; bulunamazsa Ödünçlerim'e gider.
  Future<void> _openDeal(BuildContext context) async {
    if (dealId.isNotEmpty) {
      context.push('/deals/$dealId');
      return;
    }
    final router = GoRouter.of(context);
    final id = await context.read<ProfileViewModel>().dealIdForChat(chatId);
    router.push(id == null ? '/loans' : '/deals/$id');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    Widget row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.iconAppBar, color: c.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: l.agreementSummary,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: AppRadius.cardLargeR,
          border: Border.all(color: c.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(LucideIcons.mapPin, agreement.place),
            row(
              LucideIcons.calendar,
              '${Formatters.dayMonth(agreement.from, locale)} – ${Formatters.dayMonth(agreement.to, locale)}',
            ),
            row(
              LucideIcons.banknote,
              agreement.price == null
                  ? l.priceFree
                  : Formatters.money(agreement.price!, locale),
            ),
            const SizedBox(height: AppSpacing.xs),
            SecondaryButton(
              key: const Key('agreement-detail'),
              label: l.agreementDetail,
              small: true,
              onPressed: () => _openDeal(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ⋮ menüsü: Bildir · Engelle · Sohbeti sil

enum _MenuChoice { report, block, delete }

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> _openChatMenu(
  BuildContext context,
  ChatViewModel vm,
  Chat chat,
) async {
  final choice = await showModalBottomSheet<_MenuChoice>(
    context: context,
    useRootNavigator: true,
    builder: (_) => const _ChatMenuSheet(),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _MenuChoice.report:
      await _report(context, vm);
    case _MenuChoice.block:
      await _block(context, vm, chat);
    case _MenuChoice.delete:
      await _delete(context, vm);
  }
}

Future<void> _report(BuildContext context, ChatViewModel vm) async {
  final l = AppLocalizations.of(context);
  final reason = await showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _ReportSheet(),
  );
  if (reason == null || !context.mounted) return;
  await vm.report(reason);
  if (!context.mounted) return;
  _snack(context, l.reportSentSnack);
}

Future<void> _block(BuildContext context, ChatViewModel vm, Chat chat) async {
  final l = AppLocalizations.of(context);
  final ok = await showConfirmSheet(
    context,
    title: l.blockTitle(chat.peerName),
    messages: [l.blockBody],
    cancelLabel: l.cancel,
    confirmLabel: l.menuBlock,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  context.pop();
  await vm.block();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l.blockedSnack)));
}

Future<void> _delete(BuildContext context, ChatViewModel vm) async {
  final l = AppLocalizations.of(context);
  final ok = await showConfirmSheet(
    context,
    title: l.deleteChatTitle,
    messages: [l.deleteChatBody],
    cancelLabel: l.cancel,
    confirmLabel: l.deleteAction,
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  context.pop();
  await vm.delete();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l.chatDeletedSnack)));
}

class _ChatMenuSheet extends StatelessWidget {
  const _ChatMenuSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Text(
              l.chatMenuTitle,
              style: AppTypography.title2.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MenuRow(
              icon: LucideIcons.flag,
              label: l.menuReport,
              color: c.textPrimary,
              onTap: () => Navigator.pop(context, _MenuChoice.report),
            ),
            _MenuRow(
              icon: LucideIcons.ban,
              label: l.menuBlock,
              color: c.errorFg,
              onTap: () => Navigator.pop(context, _MenuChoice.block),
            ),
            _MenuRow(
              icon: LucideIcons.trash2,
              label: l.menuDeleteChat,
              color: c.errorFg,
              onTap: () => Navigator.pop(context, _MenuChoice.delete),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.buttonSmallR,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.divider)),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, size: AppSizes.iconAppBar, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Neden bildiriyorsun?" alt sayfası. Seçilen nedenin sırasını döndürür.
class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final reasons = [
      l.reportReasonItem,
      l.reportReasonScam,
      l.reportReasonOffensive,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Text(
              l.chatReportTitle,
              style: AppTypography.title2.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < reasons.length; i++)
              Semantics(
                selected: _selected == i,
                button: true,
                child: InkWell(
                  onTap: () => setState(() => _selected = i),
                  borderRadius: AppRadius.buttonSmallR,
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.tapTarget,
                    ),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.divider)),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selected == i
                              ? LucideIcons.circleDot
                              : LucideIcons.circle,
                          size: AppSizes.iconAppBar,
                          color: _selected == i ? c.primary : c.silver,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            reasons[i],
                            style: AppTypography.body.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              key: const Key('report-send'),
              label: l.send,
              onPressed: _selected == null
                  ? null
                  : () => Navigator.pop(context, _selected),
            ),
          ],
        ),
      ),
    );
  }
}
