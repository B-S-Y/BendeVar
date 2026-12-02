import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/di.dart';
import '../../data/models/models.dart';
import '../../data/models/profile_models.dart';
import '../../data/repositories/repositories.dart';
import 'view/code_pages.dart';
import 'view/deal_pages.dart';
import 'view/edit_profile_page.dart';
import 'view/loans_page.dart';
import 'view/needs_pages.dart';
import 'view/reviews_pages.dart';
import 'viewmodel/profile_view_models.dart';

/// Profil modülünün (Kişi 5 · 5.02–5.23) rotaları. `/profile` (5.01) alt
/// menü sekmesi olarak router.dart'ta kalır. Hepsi kök navigator'da açılır.
List<RouteBase> profileRoutes(
  AppDependencies deps,
  GlobalKey<NavigatorState> rootKey,
) {
  /// Sayfanın ViewModel'ini kurar; "Mesaj" düğmeleri için sohbetleri sağlar.
  Widget page<T extends ChangeNotifier>(T Function() create, Widget child) =>
      Provider<ChatRepository>.value(
        value: deps.chats,
        child: ChangeNotifierProvider<T>(
          create: (_) => create(),
          child: child,
        ),
      );

  GoRoute route(String path, Widget Function(GoRouterState) build) => GoRoute(
    path: path,
    parentNavigatorKey: rootKey,
    builder: (_, state) => build(state),
  );

  Widget deal(GoRouterState s, Widget child) => page(
    () => DealViewModel(deps.profile, s.pathParameters['id']!),
    child,
  );

  return [
    route(
      '/loans',
      (s) => page(
        () => LoansViewModel(
          deps.profile,
          initial: s.uri.queryParameters['dir'] == 'lent'
              ? LoanDirection.lent
              : LoanDirection.borrowed,
        ),
        const LoansPage(),
      ),
    ),
    route('/profile/edit', (_) => const EditProfilePage()),
    route(
      '/profile/reviews',
      (_) => page(() => ReviewsViewModel(deps.profile), const ReviewsPage()),
    ),
    route(
      '/profile/needs',
      (_) => page(() => NeedsViewModel(deps.profile), const NeedsPage()),
    ),
    route(
      '/profile/history',
      (_) => page(() => HistoryViewModel(deps.profile), const HistoryPage()),
    ),
    route(
      '/profile/agreed/:id',
      (s) => deal(s, const AgreementDonePage()),
    ),
    route(
      '/people/:name',
      (s) => page(
        () => PublicProfileViewModel(
          deps.profile,
          s.pathParameters['name']!,
          listings: deps.listings,
        ),
        const PublicProfilePage(),
      ),
    ),
    route(
      '/people/:name/report',
      (s) => page(
        () => PublicProfileViewModel(deps.profile, s.pathParameters['name']!),
        const ReportUserPage(),
      ),
    ),
    route('/deals/:id', (s) => deal(s, const DealPage())),
    route('/deals/:id/report', (s) => deal(s, const ReportIssuePage())),
    route('/deals/:id/scan', (s) => deal(s, const ScanCodePage())),
    route('/deals/:id/code-entry', (s) => deal(s, const CodeEntryPage())),
    route('/deals/:id/code', (s) => deal(s, const ShowCodePage())),
    route(
      '/deals/:id/done',
      (s) => deal(
        s,
        CodeDonePage(
          step: s.uri.queryParameters['step'] == CodeStep.handover.name
              ? CodeStep.handover
              : CodeStep.giveBack,
        ),
      ),
    ),
    route('/deals/:id/rate', (s) => deal(s, const RatePage())),
  ];
}
