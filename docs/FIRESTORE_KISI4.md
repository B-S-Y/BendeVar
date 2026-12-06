# Firestore · Mesajlar ve bildirimler (Kişi 4)

Kod: `lib/data/firebase/firebase_chat_mappers.dart` (alan adları burada tek yerde).

## Koleksiyonlar

### `chats/{ilanId}_{uidA}_{uidB}`
uid'ler alfabetik sıralı; ilan yoksa `direct_{uidA}_{uidB}`.

| Alan | Tür | Not |
|---|---|---|
| members | array<string> | iki uid |
| names | map uid → string | kısa ad ("Mert Y.") |
| listingId, listingTitle | string | |
| listingKind | string | `ilan` / `ihtiyac` |
| lastText, lastSenderId | string | |
| lastAt, createdAt | timestamp | sunucu saati |
| unread | map uid → int | |
| hiddenFor | array<string> | sohbeti silenler |
| agreement | map | place, from, to (timestamp), price (null = ücretsiz); isteğe bağlı |

### `chats/{id}/messages/{mesajId}`
| Alan | Tür | Not |
|---|---|---|
| senderId | string | |
| text | string | |
| kind | string | `text` / `response` |
| status | string | yalnızca `response`: `pending` / `accepted` / `rejected` |
| sentAt | timestamp | sunucu saati |

### `users/{uid}/notifications/{id}`
Yazan: `NotificationWriter` (her modül bunu kullanır).

| Alan | Tür | Not |
|---|---|---|
| type | string | `message`, `response`, `accepted`, `dueSoon`, `overdue` |
| fromUid, fromName | string | |
| itemTitle, messageText | string | |
| daysLate | int | yalnızca `overdue` |
| chatId | string | varsa dokununca sohbet açılır |
| isRead | bool | |
| createdAt | timestamp | sunucu saati |

Sabit kimlikler: `msg_{sohbetId}` (sohbet başına tek yeni mesaj bildirimi), `resp_{sohbetId}`.

### Başka modüllere yazılanlar
- `users/{uid}/blocked/{peerUid}`: name, communityName, blockedAt (Kişi 1 okur).
- `listings/{ilanId}/responses/{uid}`: responderId, responderName, text, chatId, createdAt (Kişi 3 okur).

## Güvenlik kuralı önerisi (ortak `firestore.rules` içine)

```
function signedIn() { return request.auth != null; }

match /chats/{chatId} {
  // Olmayan belgeyi sormak serbest (sohbet var mı kontrolü).
  allow read: if signedIn()
    && (resource == null || request.auth.uid in resource.data.members);
  allow create: if signedIn()
    && request.auth.uid in request.resource.data.members
    && request.resource.data.members.size() == 2;
  allow update: if signedIn()
    && request.auth.uid in resource.data.members
    && request.resource.data.members == resource.data.members;

  match /messages/{messageId} {
    function members() {
      return getAfter(/databases/$(database)/documents/chats/$(chatId)).data.members;
    }
    allow read: if signedIn() && request.auth.uid in members();
    allow create: if signedIn() && request.auth.uid in members()
      && request.resource.data.senderId == request.auth.uid;
    // Karşılığı kabul/ret: yalnızca durum değişir.
    allow update: if signedIn() && request.auth.uid in members()
      && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status']);
  }
}

match /users/{uid}/notifications/{id} {
  allow read, delete: if signedIn() && request.auth.uid == uid;
  allow create: if signedIn() && request.resource.data.fromUid == request.auth.uid;
  // Sahibi okundu işaretler; gönderen kendi bildirimini günceller (msg_…).
  allow update: if signedIn()
    && (request.auth.uid == uid || request.resource.data.fromUid == request.auth.uid);
}

match /listings/{listingId}/responses/{responderId} {
  allow create, update: if signedIn() && request.auth.uid == responderId;
  // Okuma: ilan sahibi ve yanıt veren (Kişi 3 ile birlikte yazılmalı).
}
```

Ayrıca gerekli: `users/{uid}` belgesinin (ad, schoolId) ve `communities/{id}.name`'in giriş yapmış kullanıcılarca okunabilmesi (Engelle, kişinin okul topluluğunu yazar); `users/{uid}/blocked` yalnızca sahibi.

## Dizin
Gerekmez: sohbetler tek alanlı `arrayContains`, mesajlar ve bildirimler tek alanlı `orderBy` ile sorgulanır.
