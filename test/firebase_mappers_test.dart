import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/data/firebase/firebase_mappers.dart';
import 'package:bende_var/data/models/community_models.dart';
import 'package:bende_var/data/models/school.dart';
import 'package:bende_var/data/models/settings_models.dart';
import 'package:bende_var/data/repositories/repositories.dart';

void main() {
  group('hata kodları', () {
    test('Firebase kodları uygulama hatalarına çevrilir', () {
      expect(
        authFailureFromCode('user-not-found'),
        AuthFailure.accountNotFound,
      );
      expect(authFailureFromCode('wrong-password'), AuthFailure.wrongPassword);
      expect(
        authFailureFromCode('invalid-credential'),
        AuthFailure.wrongPassword,
      );
      expect(
        authFailureFromCode('too-many-requests'),
        AuthFailure.tooManyAttempts,
      );
      expect(
        authFailureFromCode('email-already-in-use'),
        AuthFailure.emailInUse,
      );
      expect(authFailureFromCode('network-request-failed'), isNull);
    });
  });

  group('kullanıcı', () {
    test('userToMap yalnızca bu modülün alanlarını yazar', () {
      final m = userToMap(
        displayName: 'Eda Hacıoğlu',
        shortName: 'Eda H.',
        email: 'eda@std.yildiz.edu.tr',
        schoolId: 'yildiz',
      );
      expect(m.keys.toSet(), {'displayName', 'shortName', 'email', 'schoolId'});
      expect(
        userToMap(
          displayName: 'a',
          shortName: 'a',
          email: 'a',
          schoolId: 'x',
          createdAt: 1,
        )['createdAt'],
        1,
      );
    });

    test('appUserFromMap eksik profil alanlarına varsayılan verir', () {
      final school = schoolCommunityOf('yildiz');
      final u = appUserFromMap('uid1', {
        'displayName': 'Mert Yılmaz',
        'email': 'm@y.edu.tr',
        'schoolId': 'yildiz',
      }, school);
      expect(u.id, 'uid1');
      expect(u.shortName, 'Mert Y.');
      expect(u.department, '');
      expect(u.rating, 0);
      final full = appUserFromMap('uid2', {
        'displayName': 'Elif Y',
        'shortName': 'Elif Y.',
        'department': 'Bilgisayar',
        'ratingAvg': 4.5,
        'transactions': 7,
      }, school);
      expect(full.department, 'Bilgisayar');
      expect(full.rating, 4.5);
      expect(full.transactions, 7);
      expect(u.transactions, 0);
    });

    test('communityIdsOf', () {
      expect(communityIdsOf(null), isEmpty);
      expect(
        communityIdsOf({
          'communityIds': ['a', 'b'],
        }),
        ['a', 'b'],
      );
    });

    test('shortNameOf ve initialsOf', () {
      expect(shortNameOf('Ada Lovelace'), 'Ada L.');
      expect(shortNameOf('Ada'), 'Ada');
      expect(initialsOf('Mert Y.'), 'MY');
    });
  });

  group('topluluk', () {
    test('okul topluluğu belgesi', () {
      final m = schoolCommunityToMap(
        schoolId: 'yildiz',
        name: 'Yıldız Teknik Üniversitesi',
        createdAt: 'ts',
      );
      expect(m['visibility'], 'schoolOnly');
      expect(m['isSchool'], true);
      expect(m['schoolId'], 'yildiz');
      expect(m['memberCount'], 1);
      expect(m['nameLower'], 'yildiz teknik universitesi');
      expect(m.containsKey('inviteCode'), isFalse);
    });

    test('communityToMap alanları şemadaki gibi', () {
      final m = communityToMap(
        name: 'Açık Hava',
        description: 'd',
        visibility: CommunityVisibility.secret,
        schoolId: null,
        founderUid: 'u1',
        inviteCode: '123456',
        createdAt: 'ts',
      );
      expect(m['visibility'], 'secret');
      expect(m['founderUid'], 'u1');
      expect(m['inviteCode'], '123456');
      expect(m['nameLower'], 'acik hava');
      expect(m['isSchool'], false);
    });

    test('görünürlük adları şemadakiyle aynı', () {
      expect(CommunityVisibility.values.map((v) => v.name), [
        'open',
        'schoolOnly',
        'secret',
      ]);
    });

    test('communityInfoFromMap gidiş-dönüş', () {
      final data = communityToMap(
        name: 'Yoga',
        description: 'x',
        visibility: CommunityVisibility.open,
        schoolId: null,
        founderUid: 'u1',
        inviteCode: null,
        createdAt: null,
      );
      final at = DateTime(2026, 1, 2);
      final c = communityInfoFromMap(
        'c1',
        data,
        joined: true,
        uid: 'u1',
        joinedAt: at,
      );
      expect(c.id, 'c1');
      expect(c.name, 'Yoga');
      expect(c.visibility, CommunityVisibility.open);
      expect(c.isFounder, isTrue);
      expect(c.joined, isTrue);
      expect(c.joinedAt, at);
      expect(c.inviteCode, isNull);
      final other = communityInfoFromMap('c1', data, uid: 'u2');
      expect(other.isFounder, isFalse);
      expect(other.joined, isFalse);
    });

    test('okul topluluğunda joinedAt boş, bilinmeyen görünürlük açık', () {
      final school = communityInfoFromMap(
        'yildiz',
        {'name': 'Y', 'isSchool': true, 'visibility': 'schoolOnly'},
        joined: true,
        joinedAt: DateTime(2026),
      );
      expect(school.joinedAt, isNull);
      expect(school.isSchool, isTrue);
      expect(
        communityInfoFromMap('x', {'visibility': 'zzz'}).visibility,
        CommunityVisibility.open,
      );
    });

    test('Timestamp tarihe çevrilir', () {
      final d = DateTime.utc(2026, 5, 6);
      expect(dateOf(Timestamp.fromDate(d))!.isAtSameMomentAs(d), isTrue);
      expect(dateOf(null), isNull);
    });

    test('schoolCommunityOf rehberdeki okuldan ve belgeden', () {
      const school = School(
        id: 'yildiz',
        nameTr: 'Yıldız Teknik Üniversitesi',
        nameEn: 'Yildiz Technical University',
      );
      final c = schoolCommunityOf('ytu', school: school);
      expect(c.id, 'yildiz');
      expect(c.nameEn, 'Yildiz Technical University');
      final d = schoolCommunityOf('abc', docName: 'Abc Okulu');
      expect(d.name, 'Abc Okulu');
      expect(schoolCommunityOf('abc').name, 'Abc');
    });

    test('memberToMap', () {
      expect(memberToMap(role: MemberRole.founder, joinedAt: 't'), {
        'role': 'founder',
        'joinedAt': 't',
      });
    });
  });

  group('ayarlar', () {
    test('tercihler gidiş-dönüş', () {
      const p = NotificationPrefs(
        messages: false,
        responses: true,
        reminders: true,
        reminderTiming: ReminderTiming.dayOf,
      );
      final m = prefsToMap(p);
      expect(m['reminderTiming'], 'dayOf');
      final back = prefsFromMap(m);
      expect(back.messages, isFalse);
      expect(back.reminderTiming, ReminderTiming.dayOf);
    });

    test('belge yoksa ya da alan eksikse varsayılan', () {
      expect(prefsFromMap(null).messages, isTrue);
      expect(
        prefsFromMap({'reminderTiming': 'bilinmeyen'}).reminderTiming,
        ReminderTiming.dayBeforeAndDay,
      );
    });

    test('engellenen satırı', () {
      final b = blockedFromMap('uid9', {
        'name': 'Mert Y.',
        'communityName': 'Yıldız Teknik Üniversitesi',
      });
      expect(b.id, 'uid9');
      expect(b.initials, 'MY');
      expect(b.communityName, 'Yıldız Teknik Üniversitesi');
    });
  });
}
