import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/data/firebase/firebase_profile_mappers.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/data/models/profile_models.dart';

/// Kişi 5 · Firestore dönüşümleri (docs/FIRESTORE_KISI5.md).
void main() {
  final now = DateTime(2026, 12, 15, 12);
  Timestamp ts(DateTime d) => Timestamp.fromDate(d);

  group('kabul anı: planDeal', () {
    test('ilanda eşyanın sahibi ilanı açan, ödünç alan karşılık veren', () {
      final p = planDeal(
        listing: {
          'kind': 'ilan',
          'title': 'Casio fx-991EX',
          'maxLoanDays': 5,
          'pickupPlace': 'Kütüphane önü',
          'price': 20,
          'priceUnit': 'daily',
        },
        listingOwnerId: 'mert',
        responderId: 'elif',
        now: now,
      );
      expect(p.ownerId, 'mert');
      expect(p.borrowerId, 'elif');
      expect(p.title, 'Casio fx-991EX');
      expect(p.from, now);
      expect(p.to, now.add(const Duration(days: 5)));
      expect(p.place, 'Kütüphane önü');
      expect(p.price, 20);
      expect(p.priceUnit, PriceUnit.daily);
    });

    test('ihtiyaçta tersi: "Bende var" diyen eşyanın sahibi', () {
      final p = planDeal(
        listing: {'kind': 'ihtiyac', 'title': 'Kamp sandalyesi'},
        listingOwnerId: 'sudem',
        responderId: 'deniz',
        now: now,
      );
      expect(p.ownerId, 'deniz');
      expect(p.borrowerId, 'sudem');
      // Süre bilgisi yoksa varsayılan.
      expect(p.to.difference(p.from).inDays, kDefaultLoanDays);
      expect(p.isFree, isTrue);
      expect(p.priceUnit, isNull);
    });

    test('karşılıktaki gün / yer / ücret ilandakinden önce gelir', () {
      final p = planDeal(
        listing: {
          'kind': 'ihtiyac',
          'maxLoanDays': 10,
          'pickupPlace': 'Yemekhane',
          'price': 0,
        },
        listingOwnerId: 'sudem',
        responderId: 'deniz',
        response: {'days': 2, 'place': 'Davutpaşa yurdu', 'price': 15},
        now: now,
      );
      expect(p.to.difference(p.from).inDays, 2);
      expect(p.place, 'Davutpaşa yurdu');
      expect(p.price, 15);
      expect(p.priceUnit, PriceUnit.daily);
    });

    test('ileri tarihte müsait ilan o tarihte başlar; aralıktan süre', () {
      final from = now.add(const Duration(days: 3));
      final p = planDeal(
        listing: {
          'kind': 'ilan',
          'availableFrom': ts(from),
          'availableTo': ts(from.add(const Duration(days: 4))),
        },
        listingOwnerId: 'a',
        responderId: 'b',
        now: now,
      );
      expect(p.from, from);
      expect(p.to, from.add(const Duration(days: 4)));
    });

    test('yeni işlem belgesi ve sohbetin anlaşma alanı', () {
      final p = planDeal(
        listing: {'kind': 'ilan', 'title': 'Yoga matı', 'pickupPlace': 'X'},
        listingOwnerId: 'a',
        responderId: 'b',
        now: now,
      );
      final m = newDealToMap(
        plan: p,
        listingId: 'l1',
        chatId: 'l1_a_b',
        names: {'a': 'Mert Y.', 'b': 'Elif Y.'},
        fullNames: {'a': 'Mert Yılmaz', 'b': 'Elif Yanar'},
      );
      expect(m['members'], ['a', 'b']);
      expect(m['ownerId'], 'a');
      expect(m['borrowerId'], 'b');
      expect(m['status'], DealState.awaitingHandover);
      expect(m['mode'], 'lend');
      final a = agreementToMap(p);
      expect(a['place'], 'X');
      expect(a['price'], isNull);
      expect((a['from']! as Timestamp).toDate(), now);
    });
  });

  group('işlem okuma: dealFromMap', () {
    Map<String, dynamic> doc({String status = DealState.onLoan}) => {
      'title': 'Kamp çadırı',
      'ownerId': 'a',
      'borrowerId': 'b',
      'members': ['a', 'b'],
      'names': {'a': 'Mert Y.', 'b': 'Elif Y.'},
      'fullNames': {'a': 'Mert Yılmaz', 'b': 'Elif Yanar'},
      'status': status,
      'agreedAt': ts(now.subtract(const Duration(days: 4))),
      'handoverAt': ts(now.subtract(const Duration(days: 3))),
      'dueAt': ts(now.add(const Duration(days: 2))),
      'place': 'Kütüphane önü',
      'price': 50,
      'priceUnit': 'daily',
      'payment': 'iban',
      'listingId': 'l1',
      'chatId': 'l1_a_b',
    };

    test('yön ve karşı taraf okuyana göre', () {
      final lender = dealFromMap('d1', doc(), 'a', now: now);
      expect(lender.direction, LoanDirection.lent);
      expect(lender.peerId, 'b');
      expect(lender.peerName, 'Elif Y.');
      expect(lender.peerFullName, 'Elif Yanar');
      final borrower = dealFromMap('d1', doc(), 'b', peerRating: 4.5, now: now);
      expect(borrower.direction, LoanDirection.borrowed);
      expect(borrower.peerName, 'Mert Y.');
      expect(borrower.peerRating, 4.5);
      expect(borrower.payment, PaymentMethod.iban);
      expect(borrower.price, 50);
      expect(borrower.chatId, 'l1_a_b');
      expect(borrower.status, DealStatus.onLoan);
    });

    test('iade anı geçtiyse gecikmiş (saklanmaz, hesaplanır)', () {
      final late = dealFromMap(
        'd1',
        doc(),
        'b',
        now: now.add(const Duration(days: 5)),
      );
      expect(late.status, DealStatus.overdue);
      final done = dealFromMap(
        'd1',
        doc(status: DealState.completed),
        'b',
        now: now.add(const Duration(days: 5)),
      );
      expect(done.status, DealStatus.completed);
    });

    test('erken iade yalnızca bekliyorsa; kendi yorumum', () {
      final d = doc()
        ..['earlyReturn'] = earlyReturnToMap(
          EarlyReturnRequest(at: now, place: 'Yemekhane'),
          'b',
        )
        ..['givenReviews'] = {
          'a': myReviewToMap(
            const MyReview(stars: 4, text: 'İyi', tags: {ReviewTag.clean}),
          ),
        };
      final deal = dealFromMap('d1', d, 'a', now: now);
      expect(deal.earlyReturn?.place, 'Yemekhane');
      expect(deal.myReview?.stars, 4);
      expect(deal.myReview?.tags, {ReviewTag.clean});
      // Karşı tarafın yorumu benim yorumum sayılmaz.
      expect(dealFromMap('d1', d, 'b', now: now).myReview, isNull);
    });
  });

  group('teslim / iade kodu', () {
    Map<String, dynamic> deal({
      String status = DealState.awaitingHandover,
      String by = 'a',
      DateTime? at,
    }) => {
      'members': ['a', 'b'],
      'status': status,
      'handoverAt': ts(now),
      'dueAt': ts(now.add(const Duration(days: 3))),
      'code': codeToMap(
        value: '123456',
        step: codeStepFor(status),
        byUid: by,
        now: at ?? now,
      ),
    };

    test('karşı tarafın geçerli kodu adımı onaylar', () {
      expect(
        checkCode(deal(), code: '123456', myUid: 'b', now: now),
        CodeStep.handover,
      );
      expect(
        checkCode(
          deal(status: DealState.onLoan),
          code: ' 123456 ',
          myUid: 'b',
          now: now,
        ),
        CodeStep.giveBack,
      );
    });

    test('yanlış kod, kendi kodu, süresi dolmuş, işlem dışı kişi reddedilir', () {
      expect(checkCode(deal(), code: '000000', myUid: 'b', now: now), isNull);
      expect(checkCode(deal(), code: '123456', myUid: 'a', now: now), isNull);
      expect(
        checkCode(
          deal(),
          code: '123456',
          myUid: 'b',
          now: now.add(kCodeLifetime + const Duration(seconds: 1)),
        ),
        isNull,
      );
      expect(checkCode(deal(), code: '123456', myUid: 'c', now: now), isNull);
      expect(
        checkCode(
          deal(status: DealState.completed),
          code: '123456',
          myUid: 'b',
          now: now,
        ),
        isNull,
      );
    });

    test('teslimde süre yeniden başlar, iadede işlem kapanır', () {
      final later = now.add(const Duration(days: 1));
      final h = codeStepUpdate(deal(), CodeStep.handover, later);
      expect(h['status'], DealState.onLoan);
      expect(
        (h['dueAt']! as Timestamp).toDate(),
        later.add(const Duration(days: 3)),
      );
      final g = codeStepUpdate(deal(), CodeStep.giveBack, later);
      expect(g['status'], DealState.completed);
      expect((g['returnedAt']! as Timestamp).toDate(), later);
    });
  });

  group('değerlendirme ve sayılar', () {
    test('özet: ortalama, dağılım, etiketler', () {
      final s = summaryOf([
        {
          'stars': 5,
          'tags': ['onTime', 'careful'],
        },
        {
          'stars': 4,
          'tags': ['onTime'],
        },
        {'stars': 0},
      ]);
      expect(s.count, 2);
      expect(s.average, 4.5);
      expect(s.distribution, [1, 1, 0, 0, 0]);
      expect(s.tagCounts[ReviewTag.onTime], 2);
      expect(s.tagCounts[ReviewTag.careful], 1);
    });

    test('yorum belgesi gidip gelir', () {
      final m = reviewToMap(
        dealId: 'd1',
        authorUid: 'b',
        authorName: 'Elif Y.',
        targetUid: 'a',
        role: ReviewerRole.borrowed,
        itemPhrase: 'Kamp çadırı',
        review: const MyReview(
          stars: 5,
          text: 'Teşekkürler',
          tags: {ReviewTag.goodCommunication},
        ),
      );
      expect(reviewDocId('d1', 'b'), 'd1_b');
      expect(m['tags'], ['goodCommunication']);
      final r = reviewFromMap({...m, 'createdAt': ts(now)});
      expect(r.authorName, 'Elif Y.');
      expect(r.stars, 5);
      expect(r.role, ReviewerRole.borrowed);
      expect(r.date, now);
    });

    Deal deal(LoanDirection dir, DealStatus status, {int lateDays = 0}) =>
        Deal(
          id: 'x',
          title: 'x',
          peerName: 'x',
          peerFullName: 'x',
          peerRating: 0,
          direction: dir,
          status: status,
          agreedAt: now,
          handoverAt: now,
          dueAt: now,
          returnedAt: now.add(Duration(days: lateDays)),
          place: '',
        );

    test('işlem: tamamlananlar; zamanında iade: ödünç aldıklarım', () {
      final s = statsOf(
        [
          deal(LoanDirection.borrowed, DealStatus.completed),
          deal(LoanDirection.borrowed, DealStatus.completed, lateDays: 2),
          deal(LoanDirection.lent, DealStatus.completed, lateDays: 5),
          deal(LoanDirection.borrowed, DealStatus.onLoan),
        ],
        summaryOf([
          {'stars': 5},
          {'stars': 4},
          {'stars': 4},
        ]),
      );
      expect(s.transactions, 3);
      expect(s.onTimeRate, 50);
      expect(s.rating, 4.3);
      expect(s.ratingCount, 3);
      expect(statsMatch(statsToMap(s), s), isTrue);
      expect(statsMatch({'ratingAvg': 4.3}, s), isFalse);
    });

    test('hiç işlem yoksa sıfır', () {
      final s = statsOf(const [], summaryOf(const []));
      expect(s.transactions, 0);
      expect(s.onTimeRate, 0);
      expect(s.rating, 0);
    });
  });

  group('profil, ihtiyaçlar, şikâyet', () {
    const user = AppUser(
      id: 'u1',
      displayName: 'Sudem Yıldırım',
      shortName: 'Sudem Y.',
      email: 'sudem@std.yildiz.edu.tr',
      community: Community(id: 'yildiz', name: 'YTÜ', shortName: 'YTÜ'),
      department: '',
      bio: '',
      rating: 0,
      transactions: 0,
      onTimeRate: 0,
    );

    test('profil bilgileri belgeden; boşsa kullanıcıdan', () {
      final d = detailsFromMap({
        'department': 'Matematik Mühendisliği',
        'bio': 'Merhaba',
        'deliveryPoints': ['Kütüphane önü'],
        'photoUrl': 'data:image/jpeg;base64,AAAA',
      }, user);
      expect(d.displayName, 'Sudem Yıldırım');
      expect(d.department, 'Matematik Mühendisliği');
      expect(d.deliveryPoints, ['Kütüphane önü']);
      expect(d.photoPath, startsWith('data:image/jpeg'));
      final m = detailsToMap(d, shortName: 'Sudem Y.');
      expect(m.containsKey('photoUrl'), isFalse);
      expect(m['shortName'], 'Sudem Y.');
    });

    test('karşılık: eksik bilgiler ihtiyaçtan; kabul/ret edilen gizlenir', () {
      final need = {
        'title': 'Kamp sandalyesi',
        'maxLoanDays': 3,
        'pickupPlace': 'Yemekhane',
      };
      expect(needDaysOf(need), 3);
      final r = needResponseFromMap('deniz', {
        'responderName': 'Deniz K.',
        'text': 'Bende var',
        'chatId': 'n1_deniz_sudem',
      }, need);
      expect(r.id, 'deniz');
      expect(r.days, 3);
      expect(r.place, 'Yemekhane');
      expect(r.note, 'Bende var');
      expect(r.status, ResponseStatus.fresh);
      expect(isOpenResponse({'status': AnswerState.accepted}), isFalse);
      expect(isOpenResponse({'status': AnswerState.rejected}), isFalse);
      expect(isOpenResponse({}), isTrue);
    });

    test('şikâyet belgesi', () {
      final m = reportToMap(
        kind: ReportKind.deal,
        reporterUid: 'b',
        targetUid: 'a',
        dealId: 'd1',
        reason: IssueKind.damaged.name,
        description: '  Kırık geldi ',
      );
      expect(m['kind'], 'deal');
      expect(m['description'], 'Kırık geldi');
      expect(m['photos'], isEmpty);
    });

    test('başka profil: puan yorumlardan', () {
      final p = publicProfileFromMap(
        name: 'Mert Y.',
        user: {'displayName': 'Mert Yılmaz', 'transactions': 4},
        reviews: [
          {'stars': 5, 'authorName': 'Elif Y.', 'createdAt': ts(now)},
          {'stars': 3, 'authorName': 'Can D.', 'createdAt': ts(now)},
        ],
        communityShort: 'YTÜ',
      );
      expect(p.fullName, 'Mert Yılmaz');
      expect(p.rating, 4);
      expect(p.transactions, 4);
      expect(p.reviews, hasLength(2));
      expect(p.summary.count, 2);
    });
  });
}
