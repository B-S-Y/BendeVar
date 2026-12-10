import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/labels.dart';
import '../../../core/utils/share.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../messages/viewmodel/messages_view_models.dart';
import '../viewmodel/home_view_model.dart';

/// İhtiyaca "Bende Var", ilana "Ödünç iste" / "Satın al": sahibiyle sohbet
/// başlatır (ilk mesaj karşılık balonu olarak gider) ve sohbeti açar.
Future<void> respondToListing(BuildContext context, Listing item) async {
  if (item.isSold) return;
  final l = AppLocalizations.of(context);
  final me = context.read<AuthViewModel>().user;
  final messenger = ScaffoldMessenger.of(context);
  if (me != null &&
      isOwnListing(item, userId: me.id, shortName: me.shortName)) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.ownListingNote)));
    return;
  }
  final first = item.kind == ListingKind.ihtiyac
      ? l.chatOpenHaveIt(item.title)
      : (item.mode == ListingMode.lend
            ? l.chatOpenBorrow(item.title)
            : l.chatOpenBuy(item.title));
  final id = await context.read<MessagesViewModel>().startChat(item, first);
  if (!context.mounted) return;
  context.push('/chat/$id');
}

/// Detaydaki paylaş düğmesi: Android paylaşım penceresi; olmazsa metni
/// panoya kopyalar ve bildirir.
Future<void> shareListing(BuildContext context, Listing item) async {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final messenger = ScaffoldMessenger.of(context);
  final text = l.shareListingText(item.title, Labels.meta(l, item, locale));
  final shared = await ShareService.shareText(text, title: l.share);
  if (!shared) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.shareCopied)));
  }
}
