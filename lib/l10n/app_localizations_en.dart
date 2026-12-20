// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brandName => 'Bende Var';

  @override
  String get slogan => 'Your need, in your community.';

  @override
  String get welcomeTitle => 'Those who have, share.\nThose in need, find.';

  @override
  String get login => 'Sign in';

  @override
  String get signup => 'Sign up';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get emailLabel => 'Institutional email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot my password';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get more => 'More';

  @override
  String get errorEmailEmpty => 'Enter your email address.';

  @override
  String get errorEmailNotEdu => 'Use your school email (edu.tr).';

  @override
  String get errorPasswordEmpty => 'Enter your password.';

  @override
  String get emailHintShort => 'name.surname@school';

  @override
  String get errorAccountNotFound => 'No account with this email.';

  @override
  String get errorPasswordWrong => 'Wrong password.';

  @override
  String get errorTooManyAttempts => 'Too many attempts; try again shortly.';

  @override
  String get errorNotVerified =>
      'Your account isn\'t verified. Tap the link in your email.';

  @override
  String get resendVerification => 'Resend the link';

  @override
  String get verificationSent => 'Verification link sent.';

  @override
  String get navHome => 'Home';

  @override
  String get navMessages => 'Messages';

  @override
  String get navCreate => 'Create a listing or need';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get communityLabel => 'Community';

  @override
  String get searchHint => 'What are you looking for? Item or product...';

  @override
  String get voiceSearch => 'Voice search';

  @override
  String get filters => 'Filters';

  @override
  String get searchAction => 'Search';

  @override
  String get searchClear => 'Clear search';

  @override
  String get backToTop => 'Back to top';

  @override
  String tabListings(int n) {
    return 'Listings · $n';
  }

  @override
  String tabNeeds(int n) {
    return 'Needs · $n';
  }

  @override
  String countListings(int n) {
    return '$n listings';
  }

  @override
  String countNeeds(int n) {
    return '$n needs';
  }

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get emptyResults => 'No results found.';

  @override
  String get emptyFavorites => 'You have no favorites yet.';

  @override
  String get showFavorites => 'Show favorites';

  @override
  String get showAll => 'Show all';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get favoritesEmptyTitleNeeds => 'No favourite needs yet';

  @override
  String get favoritesEmptyBodyNeeds =>
      'Save needs you can help with and find them here later.';

  @override
  String get favoritesExploreNeeds => 'Explore needs';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceHint => 'Say the name of the item you\'re looking for.';

  @override
  String get voiceNotHeard => 'I didn\'t catch that, try again.';

  @override
  String get voiceRetry => 'Try again';

  @override
  String get voiceUnavailable =>
      'Voice search isn\'t available. Check the microphone permission.';

  @override
  String chatOpenHaveIt(String title) {
    return 'I have “$title”, I can give it to you.';
  }

  @override
  String chatOpenBorrow(String title) {
    return 'I’d like to borrow “$title”.';
  }

  @override
  String chatOpenBuy(String title) {
    return 'I’d like to buy “$title”.';
  }

  @override
  String get ownListingNote => 'This is your own post.';

  @override
  String shareListingText(String title, String meta) {
    return '“$title” · $meta · on Bende Var';
  }

  @override
  String get shareCopied => 'Share text copied.';

  @override
  String get filterCategoryLabel => 'CATEGORY';

  @override
  String get filterConditionLabel => 'CONDITION';

  @override
  String get categoryOther => 'Other';

  @override
  String favoriteSaved(String when) {
    return 'Saved $when';
  }

  @override
  String get savedToday => 'today';

  @override
  String get savedYesterday => 'yesterday';

  @override
  String savedWeeksAgo(int n) {
    return '$n wk';
  }

  @override
  String get listingSoldBadge => 'SOLD';

  @override
  String listingSoldMeta(String date) {
    return 'Sold · $date · no longer available';
  }

  @override
  String communityActiveListings(int n) {
    return '$n active listings';
  }

  @override
  String get favoritesTitle => 'My favorites';

  @override
  String get favoritesBack => 'Back to home';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyBody =>
      'Save listings you like and find them here later.';

  @override
  String get favoritesExplore => 'Explore listings';

  @override
  String favoriteRemovedSnack(String title) {
    return '“$title” removed from favorites';
  }

  @override
  String get undo => 'Undo';

  @override
  String get sortTitle => 'Sort';

  @override
  String get sortFreeFirst => 'Free first';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterClear => 'Clear';

  @override
  String filterShowResults(int n) {
    return 'Show results ($n)';
  }

  @override
  String get communitySelectTitle => 'Choose community';

  @override
  String get communitySelectBody =>
      'Home shows listings only from the community you choose.';

  @override
  String get respondHaveIt => 'I have it';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody => 'This feature isn\'t ready yet.';

  @override
  String get comingSoonSnack => 'This feature is coming soon.';

  @override
  String get categoryBook => 'Textbook';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryDorm => 'Dorm items';

  @override
  String get categorySports => 'Sports';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionLightlyUsed => 'Lightly used';

  @override
  String get conditionUsed => 'Used';

  @override
  String get modeLend => 'Loan';

  @override
  String get modeSell => 'For sale';

  @override
  String get priceFree => 'Free';

  @override
  String get pricePaid => 'Paid';

  @override
  String get priceDaily => 'Daily';

  @override
  String get priceTotal => 'Total';

  @override
  String get priceHint => 'Amount (₺)';

  @override
  String get urgencyUrgent => 'Urgent';

  @override
  String get urgencyThisWeek => 'This week';

  @override
  String get urgencyFlexible => 'Flexible';

  @override
  String get detailTitleListing => 'Listing details';

  @override
  String get detailTitleNeed => 'Need details';

  @override
  String get badgeIlan => 'LISTING';

  @override
  String get badgeNeed => 'NEED';

  @override
  String get badgeIlanLarge => 'LISTING · I HAVE IT';

  @override
  String get badgeNeedLarge => 'NEED · I NEED IT';

  @override
  String get statusPublished => 'LIVE';

  @override
  String get statusPublishedShort => 'Live';

  @override
  String get rowCategory => 'Category';

  @override
  String get rowCondition => 'Condition';

  @override
  String get rowMode => 'Type';

  @override
  String get rowPrice => 'Price';

  @override
  String get rowAvailable => 'Available';

  @override
  String get rowNeededWhen => 'Needed';

  @override
  String get rowUrgency => 'Urgency';

  @override
  String get rowCommunity => 'Community';

  @override
  String get favorite => 'Favorite';

  @override
  String get favorited => 'In favorites';

  @override
  String get actionBorrow => 'Request loan';

  @override
  String get actionBuy => 'Buy';

  @override
  String get share => 'Share';

  @override
  String get createIlanTitle => 'I have it';

  @override
  String get createIlanSubtitle => 'Lend an item you have';

  @override
  String get createNeedTitle => 'I need it';

  @override
  String get createNeedSubtitle => 'Borrow an item you\'re looking for';

  @override
  String get newListingTitle => 'New listing';

  @override
  String get newNeedTitle => 'New need';

  @override
  String get sectionItem => 'Item details';

  @override
  String get sectionTerms => 'Loan terms';

  @override
  String get fieldPhotos => 'Photos *';

  @override
  String get photoAdd => 'Add';

  @override
  String get fieldTitle => 'Item name *';

  @override
  String get fieldCategory => 'Category *';

  @override
  String get fieldCondition => 'Condition *';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldAvailability => 'Availability dates *';

  @override
  String get fieldNeededWhen => 'When do you need it? *';

  @override
  String get fieldMode => 'Type';

  @override
  String get fieldUrgency => 'Urgency *';

  @override
  String get fieldPrice => 'Price *';

  @override
  String get datePick => 'Pick a date';

  @override
  String get errorRequired => 'This field can\'t be empty.';

  @override
  String get errorChoose => 'Choose an option.';

  @override
  String get errorDates =>
      'Pick a start and an end date; the end can\'t be before the start.';

  @override
  String get errorPrice => 'Enter a valid amount.';

  @override
  String get publish => 'Publish';

  @override
  String get publishedTitleListing => 'Your listing is live';

  @override
  String get publishedBodyListing =>
      'Your listing appears in the Listings tab of the selected communities. You\'ll get a notification when someone says \"I need it\".';

  @override
  String get publishedTitleNeed => 'Your need is live';

  @override
  String get publishedBodyNeed =>
      'Your need appears in the Needs tab of the selected communities. You\'ll get a notification when someone says \"I have it\".';

  @override
  String get view => 'View';

  @override
  String get backToHome => 'Back to home';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get filterAll => 'All';

  @override
  String get filterUnread => 'Unread';

  @override
  String get filterActive => 'Active';

  @override
  String get filterPast => 'Past';

  @override
  String get emptyMessages => 'You have no messages yet.';

  @override
  String get respondedNeedIt => 'said “I need it”';

  @override
  String get respondedHaveIt => 'said “I have it”';

  @override
  String get bubbleNeedIt => 'I need it';

  @override
  String get bubbleHaveIt => 'I have it';

  @override
  String get accepted => 'Accepted';

  @override
  String get agreementSummary => 'Agreement summary';

  @override
  String get agreementDetail => 'Agreement details';

  @override
  String get messageHint => 'Write a message';

  @override
  String get send => 'Send';

  @override
  String get sendMessage => 'Send message';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get sectionUpcomingReturns => 'Upcoming returns';

  @override
  String get sectionToday => 'Today';

  @override
  String get sectionThisWeek => 'This week';

  @override
  String daysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String notifOverdueBody(String name) {
    return 'You were supposed to return it to $name.';
  }

  @override
  String notifDueSoonBody(String name) {
    return '$name will return it to you.';
  }

  @override
  String get actionReturned => 'I returned it';

  @override
  String get actionMessage => 'Send a message';

  @override
  String notifResponseRest(String item) {
    return 'said “I need it” on your listing “$item”';
  }

  @override
  String notifMessageRest(String text) {
    return 'sent a message: “$text”';
  }

  @override
  String notifAcceptedRest(String item) {
    return 'accepted your need for “$item”';
  }

  @override
  String get emptyNotifications => 'You have no new notifications.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get edit => 'Edit';

  @override
  String get statRating => 'Rating';

  @override
  String get statTransactions => 'Deals';

  @override
  String get statOnTime => 'On time';

  @override
  String get sectionPending => 'Pending';

  @override
  String pendingNewResponses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new responses',
      one: '1 new response',
    );
    return '$_temp0';
  }

  @override
  String get pendingHandover => 'Pick up';

  @override
  String get loansTitle => 'My loans';

  @override
  String get borrowed => 'Borrowed';

  @override
  String get lent => 'Lent';

  @override
  String get themeAndLanguage => 'Theme and language';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutTitle => 'Sign out?';

  @override
  String get logoutLine1 => 'You will be signed out of your account.';

  @override
  String get statusOnLoan => 'On loan';

  @override
  String get statusAwaiting => 'Awaiting handover';

  @override
  String get statusReturned => 'Returned';

  @override
  String get actionReturn => 'Return';

  @override
  String get actionEarlyReturn => 'Return early';

  @override
  String get actionScanQr => 'Scan QR';

  @override
  String get actionShowQr => 'Show QR';

  @override
  String get qrScan => 'Scan QR code';

  @override
  String get sheetTitle => 'Appearance and language';

  @override
  String get themeHeading => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageHeading => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageTr => 'Türkçe';

  @override
  String get languageEn => 'English';

  @override
  String get timeNow => 'Just now';

  @override
  String timeMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String timeDaysAgo(int n) {
    return '$n days ago';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String get signupTitle => 'Start with your school email';

  @override
  String get signupExit => 'Leave sign-up';

  @override
  String get stepAccount => 'Account';

  @override
  String get stepVerify => 'Verification';

  @override
  String get stepName => 'Your name';

  @override
  String get signupJoinCommunity => 'You\'ll join your school community';

  @override
  String get signupNewCommunity => 'Your community opens with this sign-up';

  @override
  String get signupPasswordHint => 'Create a password';

  @override
  String get signupPasswordRule =>
      'At least 8 characters, a letter and a digit.';

  @override
  String get errorPasswordWeak =>
      'At least 8 characters, a letter and a digit.';

  @override
  String get errorTermsRequired => 'Accept the terms.';

  @override
  String get errorEmailInUse => 'This email is already registered.';

  @override
  String get termsLead => 'I accept the ';

  @override
  String get termsLink => 'Terms';

  @override
  String get termsMid => ' and ';

  @override
  String get privacyLink => 'Privacy';

  @override
  String get termsTail => '.';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get sentTitle => 'We sent the link';

  @override
  String get sentInstruction => 'Tap the link, then come back here.';

  @override
  String get sentWaiting => 'Waiting for verification';

  @override
  String get openMailApp => 'Open mail app';

  @override
  String get clickedLink => 'I tapped the link';

  @override
  String resendIn(String time) {
    return 'Resend ($time)';
  }

  @override
  String get resendLink => 'Resend';

  @override
  String get fixEmail => 'Fix the email';

  @override
  String get notVerifiedYet => 'Your email isn\'t verified yet.';

  @override
  String get linkResent => 'Link sent again.';

  @override
  String get nameTitle => 'What\'s your name?';

  @override
  String get nameSubtitle => 'Others will see you by this name.';

  @override
  String get nameLabel => 'Full name';

  @override
  String get nameHint => 'Enter your first and last name';

  @override
  String get errorNameEmpty => 'Enter your name.';

  @override
  String get finish => 'Finish';

  @override
  String get expiredTitle => 'The link has expired';

  @override
  String get sendNewLink => 'Send a new link';

  @override
  String get legalTermsTitle => 'Terms of Use';

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalTermsBody =>
      'Bende Var is a community app where people in the same school or dorm meet each other\'s needs by lending and borrowing.\n\n1. Account\nYou sign up with your institutional email and join your school\'s community. You are responsible for your account\'s security.\n\n2. Listings and needs\nListings are for lending your items, needs are for looking for an item. The information you share must be accurate.\n\n3. Borrowing and lending\nThe parties agree on the handover place, duration and conditions by messaging. No payments are taken in the app. The borrower is responsible for returning the item on time and in the condition received.\n\n4. Conduct\nYou treat other users with respect. You may not share illegal, dangerous or other people\'s items.\n\n5. Closing accounts\nAccounts that violate these terms may be closed.\n\nThis text is a placeholder and not the final legal text.';

  @override
  String get legalPrivacyBody =>
      'This policy explains what information Bende Var uses and why.\n\n1. Information we collect\nYour institutional email address, your name, the listings and needs you share, your messages and ratings.\n\n2. How we use it\nTo match you with your school\'s community, run borrowing and lending, send return reminders and improve the app.\n\n3. Sharing\nYour name and listings are visible only to users in your community. We don\'t sell your information to third parties.\n\n4. Retention and deletion\nYour personal information is deleted when you close your account.\n\n5. Your rights\nYou can ask to access, correct or delete your information.\n\nThis text is a placeholder and not the final legal text.';

  @override
  String get forgotTitle => 'Forgot your password?';

  @override
  String get forgotSubtitle => 'Enter your email and we\'ll send you a link.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get resetSentInstruction => 'Tap the link, then come back here.';

  @override
  String get resetSentInstructionFirebase =>
      'Tap the link, set your new password there, then sign in.';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get noMailApp => 'No mail app found.';

  @override
  String get resetExpired => 'The link expired, request a new one.';

  @override
  String get newPasswordTitle => 'Set a new password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordHint => 'Enter your new password';

  @override
  String get confirmPasswordLabel => 'Repeat the new password';

  @override
  String get confirmPasswordHint => 'Type your password again';

  @override
  String get errorPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get savePassword => 'Save password';

  @override
  String get passwordUpdated => 'Your password is updated.';

  @override
  String get myCommunities => 'My communities';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get privacySupport => 'Privacy and support';

  @override
  String get notifMessages => 'New messages';

  @override
  String get notifMessagesDesc => 'When you get a message';

  @override
  String get notifResponses => 'New responses';

  @override
  String get notifResponsesDesc => 'When someone says “I have it” on your need';

  @override
  String get notifReminders => 'Return reminder';

  @override
  String get notifRemindersDesc =>
      'When the return day of an item you borrowed or lent is near';

  @override
  String get notifRemindWhen => 'When should we remind you?';

  @override
  String get notifRemindTwoDays => '2 days before the return day';

  @override
  String get notifRemindDayBefore => '1 day before and on the return day';

  @override
  String get notifRemindDayOf => 'Only on the return day';

  @override
  String get blockedAccounts => 'Blocked';

  @override
  String get helpSupport => 'Help and support';

  @override
  String get blockedEmpty => 'You haven\'t blocked anyone.';

  @override
  String get unblock => 'Unblock';

  @override
  String get unblockTitle => 'Do you want to unblock?';

  @override
  String unblockLine1(String name) {
    return '$name can message you again.';
  }

  @override
  String get unblockLine2 => 'You\'ll see their listings and needs again.';

  @override
  String get unblocked => 'Unblocked.';

  @override
  String get communitiesSearchHint => 'Search communities';

  @override
  String get communitiesMine => 'My communities';

  @override
  String get communitiesResults => 'Search results';

  @override
  String get communitiesNoResults => 'No community matches this search.';

  @override
  String communityMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get communityFounderBadge => 'Founder';

  @override
  String get communityNewBadge => 'New';

  @override
  String get communityJoin => 'Join';

  @override
  String get communityMember => 'Member';

  @override
  String get communityJoined => 'You joined the community.';

  @override
  String get communityLeave => 'Leave';

  @override
  String get joinWithCode => 'Join with invite code';

  @override
  String get createCommunity => 'Create community';

  @override
  String get inviteCodeTitle => 'Join with invite code';

  @override
  String get inviteCodeHint => 'Invite code';

  @override
  String get inviteCodeInvalid =>
      'This code isn\'t valid. Check it and try again.';

  @override
  String get inviteCodeAlready => 'You\'re already a member of this community.';

  @override
  String get inviteCodeSuccessTitle => 'You joined the community';

  @override
  String inviteCodeSuccessBody(String name) {
    return 'You joined $name.';
  }

  @override
  String get done => 'Done';

  @override
  String get createCommunityTitle => 'Create community';

  @override
  String get communityNameLabel => 'Community name';

  @override
  String get communityNameHint => 'E.g. Camping Club';

  @override
  String get communityNameError =>
      'The community name must be at least 3 characters.';

  @override
  String get communityNameAvailable => 'This name is available.';

  @override
  String get communityNameTaken => 'This name is already in use.';

  @override
  String get communityCreateSubmit => 'Create';

  @override
  String get communityVisibilityLabel => 'Who can see it?';

  @override
  String get visibilityOpen => 'Open';

  @override
  String get visibilityOpenDesc => 'Anyone can find it by name and join.';

  @override
  String get visibilitySchool => 'School only';

  @override
  String get visibilitySchoolDesc =>
      'Only people at your school can find it by name and join.';

  @override
  String get visibilitySecret => 'Secret';

  @override
  String get visibilitySecretDesc =>
      'Doesn\'t show up in search. Join with an invite code only.';

  @override
  String get visibilityOpenHint => 'Open: anyone can find it by name and join.';

  @override
  String get visibilitySchoolHint =>
      'School only: only people at your school can find it by name and join.';

  @override
  String get visibilitySecretHint =>
      'Secret: doesn\'t show up in search, join with an invite code only.';

  @override
  String get communityCreated => 'Community created.';

  @override
  String get founderActionsTitle => 'Founder actions';

  @override
  String get inviteCodeCopied => 'Invite code copied.';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get inviteCodeAfterSave => 'The invite code is created when you save.';

  @override
  String get inviteCopyAction => 'Copy';

  @override
  String get inviteShareAction => 'Share';

  @override
  String get inviteShareCopied => 'Invite text copied.';

  @override
  String inviteShareText(String name, String code) {
    return 'Join “$name”! In the Bende Var app, open “Join with invite code” and enter $code.';
  }

  @override
  String get deleteCommunity => 'Delete community';

  @override
  String get deleteCommunityTitle => 'Do you want to delete the community?';

  @override
  String deleteCommunityLine1(String name) {
    return '$name and its memberships will be deleted permanently.';
  }

  @override
  String get deleteCommunityLine2 => 'This can\'t be undone.';

  @override
  String get communityDeleted => 'Community deleted.';

  @override
  String get leaveCommunityTitle => 'Do you want to leave the community?';

  @override
  String leaveCommunityLine1(String name) {
    return 'If you leave $name, you won\'t see your listings and needs there.';
  }

  @override
  String get leaveCommunityLine2 => 'You can join again later.';

  @override
  String get communityLeft => 'You left the community.';

  @override
  String get emailAsciiHint => 'We fixed Turkish characters and capitals.';

  @override
  String doneTitle(String name) {
    return 'Welcome, $name!';
  }

  @override
  String doneSubtitle(String community) {
    return 'You joined the $community community.';
  }

  @override
  String get doneSlogan => 'Share what you have, find what you need.';

  @override
  String get doneStart => 'Get started';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get loadFailed =>
      'Couldn\'t load. Check your connection and try again.';

  @override
  String get actionFailed => 'That didn\'t work.';

  @override
  String get retry => 'Try again';

  @override
  String stepSemantics(String label, int step, int total) {
    return '$label (step $step of $total)';
  }

  @override
  String get inviteContinue => 'Continue';

  @override
  String get helpIntro =>
      'Stuck on something? Have a look at the common questions.';

  @override
  String get helpQ1 => 'How do I join a community?';

  @override
  String get helpA1 =>
      'You join your school community automatically with your institutional email. Search for others in My communities, or join with a 6-digit invite code.';

  @override
  String get helpQ2 => 'What does Remember me do?';

  @override
  String get helpA2 =>
      'When on, you\'ll skip signing in after closing and reopening the app. Signing out forgets you.';

  @override
  String get helpQ3 => 'I forgot my password. What now?';

  @override
  String get helpA3 =>
      'Tap \"Forgot password\" on the sign-in screen and we\'ll email you a reset link.';

  @override
  String get helpContact => 'Still stuck? Write to us:';

  @override
  String get helpContactEmail => 'support@bendevar.app';

  @override
  String get profileVerified => 'Institution email verified';

  @override
  String get profileSeeAll => 'See all';

  @override
  String get profileMenuNeeds => 'My needs and responses';

  @override
  String get profileMenuHistory => 'Transaction history';

  @override
  String get profileMessage => 'Message';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileDepartment => 'Department';

  @override
  String get profileBio => 'Short bio';

  @override
  String profileBioCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get profileDeliveryPoints => 'Meeting points';

  @override
  String get profileNameRequired => 'Enter your name.';

  @override
  String get profileSaved => 'Your profile was updated.';

  @override
  String get reviewsTitle => 'My reviews';

  @override
  String reviewCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String reviewLent(String item) {
    return 'lent: $item';
  }

  @override
  String reviewBorrowed(String item) {
    return 'borrowed: $item';
  }

  @override
  String get tagOnTime => 'Returned on time';

  @override
  String get tagCareful => 'Careful';

  @override
  String get tagGoodCommunication => 'Good communication';

  @override
  String get tagClean => 'Item was clean';

  @override
  String profileTransactions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get publicTabItems => 'Listings';

  @override
  String get publicTabNeeds => 'Needs';

  @override
  String get publicTabReviews => 'Reviews';

  @override
  String publicDailyPrice(String price) {
    return '$price a day';
  }

  @override
  String get publicHaveIt => 'I have it';

  @override
  String get publicNoItems => 'No listings yet.';

  @override
  String get publicNoNeeds => 'No open needs.';

  @override
  String get profileReportUser => 'Report';

  @override
  String get profileBlockUser => 'Block';

  @override
  String get loansEmpty => 'No loans to show here.';

  @override
  String get loansNothingToScan => 'Nothing is waiting for pickup.';

  @override
  String get dealHandover => 'Hand over';

  @override
  String get dealTakeBack => 'Take back';

  @override
  String get dealDueToday => 'Due today';

  @override
  String get dealCompleted => 'Completed';

  @override
  String get dealCancelled => 'Cancelled';

  @override
  String get dealCancelledBefore => 'Before handover';

  @override
  String get earlyReturnWhen => 'When?';

  @override
  String get earlyReturnWhere => 'Where?';

  @override
  String get earlyReturnOther => 'Another time';

  @override
  String get earlyReturnSentSnack => 'Early return request sent.';

  @override
  String get earlyReturnRequest => 'Early return request';

  @override
  String get earlyReturnSent => 'Your early return request was sent';

  @override
  String get earlyReturnAccept => 'Accept early return';

  @override
  String get earlyReturnReject => 'Decline early return';

  @override
  String get earlyReturnAccepted => 'Early return accepted.';

  @override
  String get earlyReturnRejected => 'Early return declined.';

  @override
  String get dealDetailTitle => 'Transaction details';

  @override
  String get dealDetailShort => 'Details';

  @override
  String get dealNotFound => 'This transaction was not found.';

  @override
  String dealRoleBorrowed(String name) {
    return 'You borrowed · $name';
  }

  @override
  String dealRoleBorrowing(String name) {
    return 'You are borrowing · $name';
  }

  @override
  String dealRoleLent(String name) {
    return 'You lent · $name';
  }

  @override
  String dealRoleLending(String name) {
    return 'You are lending · $name';
  }

  @override
  String dealLateDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Late · $n days',
      one: 'Late · 1 day',
    );
    return '$_temp0';
  }

  @override
  String dealOnLoanDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'On loan · $n days left',
      one: 'On loan · 1 day left',
    );
    return '$_temp0';
  }

  @override
  String get dealOverdueBanner => 'The return date has passed';

  @override
  String dealDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String dealPriceDaily(String price) {
    return '$price a day';
  }

  @override
  String get dealPaymentCash => 'in person';

  @override
  String get dealPaymentIban => 'IBAN';

  @override
  String get dealStepAgreed => 'Agreed';

  @override
  String get dealStepHandover => 'Handover';

  @override
  String get dealStepReceived => 'Received';

  @override
  String get dealStepGiven => 'Handed over';

  @override
  String get dealStepReturn => 'Return';

  @override
  String dealReturnedLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get dealReminderOn => 'Reminder on';

  @override
  String get dealReminderOff => 'Reminder off';

  @override
  String get dealRemind => 'Remind';

  @override
  String get dealReminderSent => 'Reminder sent.';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get reportTitle => 'Report a problem';

  @override
  String get issueDamaged => 'Damaged / missing parts';

  @override
  String get issueLate => 'Late';

  @override
  String get issueNoShow => 'Did not show up';

  @override
  String get issueOther => 'Other';

  @override
  String get reportDescriptionHint => 'Description (optional)';

  @override
  String get reportAddPhoto => 'Add photo';

  @override
  String get reportSent => 'Your report was received.';

  @override
  String get needsTitle => 'My needs';

  @override
  String get needsOpen => 'Open';

  @override
  String get needsClosed => 'Closed';

  @override
  String get needsEmpty => 'No needs to show here.';

  @override
  String needsResponseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n responses',
      one: '1 response',
    );
    return '$_temp0';
  }

  @override
  String get needsNoResponses => 'No responses yet';

  @override
  String get needsNew => 'New';

  @override
  String get needsNegotiating => 'Negotiating';

  @override
  String get needsReject => 'Decline';

  @override
  String get needsNegotiate => 'Negotiate in chat';

  @override
  String get needsAccept => 'Accept';

  @override
  String get needsRejected => 'Response declined.';

  @override
  String get needsInChat => 'Continuing in chat';

  @override
  String get needsOpenChat => 'Open';

  @override
  String get agreedTitle => 'It’s a deal!';

  @override
  String get agreedGoDetail => 'Go to details';

  @override
  String get historyBorrowed => 'borrowed';

  @override
  String get historyLent => 'lent';

  @override
  String get historyCancelled => 'cancelled';

  @override
  String get historyEmpty => 'No completed transactions yet.';

  @override
  String get scanInstruction => 'Fit the code in the frame';

  @override
  String get scanFlash => 'Flashlight';

  @override
  String get scanSampleHandover => 'Handover (sample)';

  @override
  String get scanSampleReturn => 'Return (sample)';

  @override
  String get codeEnterManually => 'Enter code manually';

  @override
  String get codeConfirm => 'Confirm';

  @override
  String get codeDelete => 'Delete';

  @override
  String get codeInvalid => 'Invalid code. Try again.';

  @override
  String get codeTitle => 'Handover / return code';

  @override
  String get codeExpired => 'Expired';

  @override
  String get codeRefresh => 'Refresh code';

  @override
  String get codeHint => 'Completes when the other person scans it';

  @override
  String get rateAction => 'Rate';

  @override
  String get rateEdit => 'Edit review';

  @override
  String rateStars(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get rateComment => 'Comment';

  @override
  String get rateCommentHint => 'Describe your experience briefly';

  @override
  String get rateSaved => 'Your review was saved.';

  @override
  String formErrorBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fields',
      one: '1 field',
    );
    return 'You need to check $_temp0. Fix the fields marked in red.';
  }

  @override
  String get errorPhotoRequired => 'Add at least 1 photo.';

  @override
  String get errorTitleRequired => 'Enter the item\'s name.';

  @override
  String get errorCategoryRequired => 'Choose a category.';

  @override
  String get errorConditionRequired => 'Choose the item\'s condition.';

  @override
  String get errorDatesRequired => 'Choose a date range.';

  @override
  String get errorDatesOrder => 'The end date must be after the start date.';

  @override
  String get errorPriceRequired => 'Enter the price.';

  @override
  String get errorCommunityRequired => 'Choose at least one community.';

  @override
  String get hintTitleListing => 'e.g. Physics 1 question bank';

  @override
  String get hintTitleNeed => 'e.g. Calculus textbook';

  @override
  String get fieldMaxLoan => 'Longest loan period';

  @override
  String get hintMaxLoan => 'e.g. 7 days';

  @override
  String get priceAmountHint => 'Amount ₺';

  @override
  String get priceWeekly => 'Weekly';

  @override
  String get priceUnitDay => '/day';

  @override
  String get priceUnitWeek => '/week';

  @override
  String get priceUnitTotal => 'total';

  @override
  String get sectionShare => 'Sharing and handover';

  @override
  String get fieldCommunities => 'Communities to share with *';

  @override
  String get fieldPickup => 'Handover place';

  @override
  String get hintPickup => 'e.g. Library entrance';

  @override
  String get preview => 'Preview';

  @override
  String get previewTitle => 'Preview';

  @override
  String get previewHomeLabel => 'How it looks on Home';

  @override
  String get previewDetailLabel => 'How it looks on the detail page';

  @override
  String get publishRetry => 'Try again';

  @override
  String get publishFailed =>
      'Couldn\'t publish. Check your internet connection and try again.';

  @override
  String get exitFormTitle => 'Do you want to leave the form unfinished?';

  @override
  String get exitFormLeave => 'Leave';

  @override
  String get photoSheetTitle => 'Add a photo';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get dateSheetTitle => 'Pick dates';

  @override
  String get dateStart => 'Start';

  @override
  String get dateEnd => 'End';

  @override
  String get dateSave => 'Save dates';

  @override
  String get datePrevMonth => 'Previous month';

  @override
  String get dateNextMonth => 'Next month';

  @override
  String get weekdaysShort => 'Mo,Tu,We,Th,Fr,Sa,Su';

  @override
  String get rowNeeded => 'Needed';

  @override
  String get rowBudget => 'Budget';

  @override
  String budgetUpTo(String price) {
    return 'Up to $price';
  }

  @override
  String cardNeeded(String range) {
    return 'Needed: $range';
  }

  @override
  String cardBudget(String price) {
    return 'Budget: $price';
  }

  @override
  String get ownerTitleListing => 'My listing';

  @override
  String get ownerTitleNeed => 'My need';

  @override
  String respondersListing(int n) {
    return 'People who said \"I need it\" ($n)';
  }

  @override
  String respondersNeed(int n) {
    return 'People who said \"I have it\" ($n)';
  }

  @override
  String get responseStatusPending => 'Pending';

  @override
  String get noResponders => 'No one has responded yet.';

  @override
  String get unpublish => 'Unpublish';

  @override
  String get unpublishTitle => 'Unpublish this?';

  @override
  String get unpublishedSnack => 'Unpublished.';

  @override
  String get editTitle => 'Edit';

  @override
  String get saveChanges => 'Save changes';

  @override
  String editSavedListing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Changes saved. $n people who said \"I need it\" were notified.',
      one: 'Changes saved. 1 person who said \"I need it\" was notified.',
    );
    return '$_temp0';
  }

  @override
  String editSavedNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Changes saved. $n people who said \"I have it\" were notified.',
      one: 'Changes saved. 1 person who said \"I have it\" was notified.',
    );
    return '$_temp0';
  }

  @override
  String get editSavedPlain => 'Changes saved.';

  @override
  String get statusOpen => 'Open';

  @override
  String get photoFailed =>
      'Couldn\'t add the photo. Check the camera or gallery permissions and try again.';

  @override
  String get myListingsTab => 'My listings';

  @override
  String get myNeedsTab => 'My needs';

  @override
  String get emptyMyListings =>
      'You have no listings yet. Tap the logo in the bottom bar and choose \"I have it\" to post one.';

  @override
  String get emptyMyNeeds =>
      'You have no needs yet. Tap the logo in the bottom bar and choose \"I need it\" to post one.';

  @override
  String responseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n responses',
      one: '1 response',
    );
    return '$_temp0';
  }

  @override
  String get myPublished => 'My posts';

  @override
  String get reportRemovePhoto => 'Remove photo';

  @override
  String get reportUserTitle => 'Report user';

  @override
  String get reportUserInappropriate => 'Inappropriate behavior';

  @override
  String get reportUserFake => 'Fake profile';

  @override
  String get reportUserHarassment => 'Harassment';

  @override
  String get reportUserSent => 'Your report was received. We will review it.';

  @override
  String get chatMenuTitle => 'Chat';

  @override
  String get menuReport => 'Report';

  @override
  String get menuBlock => 'Block';

  @override
  String get menuDeleteChat => 'Delete chat';

  @override
  String get chatReportTitle => 'Why are you reporting?';

  @override
  String get reportReasonItem => 'Inappropriate item';

  @override
  String get reportReasonScam => 'Scam';

  @override
  String get reportReasonOffensive => 'Offensive message';

  @override
  String get reportSentSnack => 'Your report was sent.';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody => 'They won’t be able to message you.';

  @override
  String get blockedSnack => 'User blocked';

  @override
  String get deleteChatTitle => 'Delete this chat?';

  @override
  String get deleteChatBody => 'It is only removed from your list.';

  @override
  String get deleteAction => 'Delete';

  @override
  String get chatDeletedSnack => 'Chat deleted';

  @override
  String get acceptAction => 'Accept';

  @override
  String get rejectAction => 'Reject';

  @override
  String get rejected => 'Rejected';

  @override
  String get pending => 'Pending';

  @override
  String returnReportedSnack(String name) {
    return 'Return reported, $name will confirm.';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboarding1Title => 'Your community has it';

  @override
  String get onboarding1Body =>
      'Sign up with your institution email and join your school\'s community automatically.';

  @override
  String get onboarding2Title => 'I have it';

  @override
  String get onboarding2Body =>
      'Post a listing for something you have, then lend it or sell it.';

  @override
  String get onboarding3Title => 'I need it';

  @override
  String get onboarding3Body =>
      'Share what you\'re looking for; whoever has it reaches you with “I have it”.';

  @override
  String get onboarding4Title => 'Agree, hand over, rate';

  @override
  String get onboarding4Body =>
      'Chat to agree, confirm handover and return with a QR code, then rate each other.';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get helpReplayOnboarding => 'Show the intro again';

  @override
  String get chatOpenFailed =>
      'Could not open the chat. Check your connection and try again.';

  @override
  String get profileBlockFailed =>
      'Could not block. Check your connection and try again.';
}
