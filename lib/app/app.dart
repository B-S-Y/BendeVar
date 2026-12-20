import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/local_notifier.dart';
import '../features/auth/viewmodel/auth_view_model.dart';
import '../features/auth/viewmodel/community_view_model.dart';
import '../features/auth/viewmodel/settings_view_model.dart';
import '../features/home/viewmodel/home_view_model.dart';
import '../features/messages/viewmodel/message_alerts.dart';
import '../features/messages/viewmodel/messages_view_models.dart';
import '../features/onboarding/viewmodel/onboarding_view_model.dart';
import '../features/profile/viewmodel/profile_view_models.dart';
import '../l10n/app_localizations.dart';
import 'di.dart';
import 'locale_controller.dart';
import 'router.dart';
import 'theme_controller.dart';

class BendeVarApp extends StatefulWidget {
  const BendeVarApp({
    super.key,
    required this.deps,
    required this.themeController,
    required this.localeController,
    this.onboarding,
    this.notifier,
  });

  final AppDependencies deps;
  final ThemeController themeController;
  final LocaleController localeController;

  /// İlk açılış tanıtımı. Verilmezse görülmüş sayılır (testler).
  final OnboardingViewModel? onboarding;

  /// Telefona yeni mesaj bildirimi. Verilmezse bildirim yok (testler).
  final LocalNotifier? notifier;

  @override
  State<BendeVarApp> createState() => _BendeVarAppState();
}

class _BendeVarAppState extends State<BendeVarApp> {
  late final AuthViewModel _auth = AuthViewModel(
    widget.deps.auth,
    communities: widget.deps.communities,
  );
  late final HomeViewModel _home = HomeViewModel(widget.deps.listings);
  late final MessagesViewModel _messages = MessagesViewModel(widget.deps.chats);
  late final NotificationsViewModel _notifications = NotificationsViewModel(
    widget.deps.notifications,
    widget.deps.chats,
  );
  late final ProfileViewModel _profile = ProfileViewModel(widget.deps.profile);
  late final SettingsViewModel _settings = SettingsViewModel(
    widget.deps.settings,
  );
  late final CommunityViewModel _communities = CommunityViewModel(
    widget.deps.communities,
  );
  late final OnboardingViewModel _onboarding =
      widget.onboarding ?? OnboardingViewModel.seen();
  late final GoRouter _router = buildRouter(widget.deps, _auth);

  @override
  void initState() {
    super.initState();
    // Oturum kontrolü açılış kapısında (SplashPage) beklenir.
    _auth.restore();
    _lastUserId = _auth.user?.id;
    _settings.setUser(_lastUserId);
    _home.setCurrentUser(_auth.user?.shortName, id: _auth.user?.id);
    _auth.addListener(_onAuthChanged);
    _startAlerts();
  }

  MessageAlerts? _alerts;

  /// Yeni mesajda telefon bildirimi; bildirime dokununca sohbet açılır.
  Future<void> _startAlerts() async {
    final notifier = widget.notifier;
    if (notifier == null) return;
    await notifier.init(onTap: (chatId) => _router.push('/chat/$chatId'));
    _alerts = MessageAlerts(
      widget.deps.chats,
      enabled: _messagesAllowed,
      show: (chat, message) => notifier.showMessage(
        id: MessageAlerts.idFor(chat.id),
        title: chat.peerName,
        body: message.text,
        payload: chat.id,
        channelName: _l10n().navMessages,
      ),
    )..start();
    await notifier.requestPermission();
  }

  /// Uygulamanın seçili dili (bildirim kanalı adı için); BuildContext yok.
  AppLocalizations _l10n() {
    final l =
        widget.localeController.locale ??
        WidgetsBinding.instance.platformDispatcher.locale;
    return lookupAppLocalizations(
      l.languageCode == 'en' ? const Locale('en') : const Locale('tr'),
    );
  }

  /// Ayarlar → Bildirimler → Mesajlar kapalıysa telefon bildirimi çıkmaz.
  Future<bool> _messagesAllowed() async {
    final id = _auth.user?.id;
    if (id == null) return false;
    try {
      return (await widget.deps.settings.notificationPrefs(id)).messages;
    } catch (_) {
      return true;
    }
  }

  String? _lastUserId;

  /// Çıkış yapınca ya da başka kullanıcı girince kullanıcıya ait ekran verisi
  /// sıfırlanır (ayarlar, topluluklar); ekranlar açılınca yeniden yükler.
  void _onAuthChanged() {
    final id = _auth.user?.id;
    if (id == _lastUserId) return;
    _lastUserId = id;
    _home.setCurrentUser(_auth.user?.shortName, id: _auth.user?.id);
    _settings.setUser(id);
    _communities.reset();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _alerts?.dispose();
    _router.dispose();
    _auth.dispose();
    _home.dispose();
    _messages.dispose();
    _notifications.dispose();
    _profile.dispose();
    _settings.dispose();
    _communities.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.themeController),
        ChangeNotifierProvider.value(value: widget.localeController),
        ChangeNotifierProvider.value(value: _onboarding),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _home),
        ChangeNotifierProvider.value(value: _messages),
        ChangeNotifierProvider.value(value: _notifications),
        ChangeNotifierProvider.value(value: _profile),
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider.value(value: _communities),
      ],
      child: Consumer2<ThemeController, LocaleController>(
        builder: (context, theme, locale, _) => MaterialApp.router(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).brandName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          locale: locale.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          // Varsayılan Türkçe; cihaz dili İngilizceyse İngilizce.
          localeResolutionCallback: (device, supported) =>
              device?.languageCode == 'en'
              ? const Locale('en')
              : const Locale('tr'),
          routerConfig: _router,
        ),
      ),
    );
  }
}
