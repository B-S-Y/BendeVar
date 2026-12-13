# Firestore · Ana Sayfa ve Favoriler (Kişi 2)

Ana Sayfa (2.01), Topluluk seç (2.04), Filtrele/Sırala (2.08/2.12), İlan detayı (2.14) ve Favorilerim (2.19) kendi koleksiyonunu açmaz. Hepsi `ListingRepository` üzerinden çalışır; Firebase'de bu Sena'nın `FirebaseListingRepository`'si (`kUseFirebaseListings`). Bu belge 2.xx'in o şemadan neyi okuduğunu ve gereken kuralları toplar.

## Okunanlar

### `listings/{ilanId}` (yazan: Kişi 3)
| Alan | 2.xx'te nerede |
|---|---|
| kind, title, category, condition, price, priceUnit, description, pickupPlace, availableFrom/To, urgency, photos | kart, detay, Filtrele, arama |
| ownerId | **kendi kaydım mı** (Ana Sayfa'da gizlenir, detay yerine sahibin görünümü, "Bu senin paylaşımın.") |
| ownerName | kart ve detaydaki ad (yalnızca görünüm) |
| communityIds | **Topluluk seç süzgeci** ve "N aktif ilan" sayısı |
| communityShort | birincil topluluk (okulda kısaltma, örn. `YTÜ`) |
| status, soldAt | satılan Ana Sayfa'da yok, Favorilerim'de "SATILDI" |
| createdAt | En yeni sıralaması |

### `users/{uid}/favorites/{ilanId}` (yazan: 2.xx, kod Kişi 3'ün deposunda)
| Alan | Tür | Not |
|---|---|---|
| addedAt | timestamp | sunucu saati; "Geri al"da eski an geri yazılır |

Favoriye ekleme/çıkarma `listings/{ilanId}.favoriteCount`'u aynı batch'te ±1 değiştirir.

## Firebase'e uyarlananlar (dal `emine/firebase-ana-sayfa`)
- Kendi kaydım: kısa ad yerine `ownerId` = Auth uid (`isOwnListing`). Firebase'de iki kişinin kısa adı aynı olabilir ("Mert Y."); eskiden birinin kayıtları öbürünün Ana Sayfa'sından düşüyordu. Kimlik yoksa (eski kayıt) kısa ada bakılır.
- Topluluk seç: kayıt yalnızca birincil topluluğuyla (`communityShort`) değil, paylaşıldığı bütün topluluklarla (`communityIds`) eşleşir (`listingInCommunity`). Okul + kulübe paylaşılan ilan kulüp seçilince de görünür; "aktif ilan" sayısı da buna göre.
- Tanıtım (`onboarding_seen`) cihaza özgü kalır (`shared_preferences`): hesap değil cihaz ilk kez açıldığında gösterilir, Firestore'a yazılmaz.

## Güvenlik kuralı önerisi (ortak `firestore.rules` içine)

```
function signedIn() { return request.auth != null; }

match /listings/{listingId} {
  // Okuma: kaydın topluluklarından birinin üyesi.
  allow read: if signedIn()
    && get(/databases/$(database)/documents/users/$(request.auth.uid))
         .data.communityIds.hasAny(resource.data.communityIds);
  // Sahibin yazmaları Kişi 3'ün kuralında. Başkası yalnızca favori sayacını
  // ±1 değiştirebilir (favori batch'i).
  allow update: if signedIn()
    && request.auth.uid != resource.data.ownerId
    && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['favoriteCount'])
    && request.resource.data.favoriteCount - resource.data.favoriteCount in [-1, 1];
}

match /users/{uid}/favorites/{listingId} {
  allow read, write: if signedIn() && request.auth.uid == uid;
}
```

## Dizin
Gerekmez: favoriler tek koleksiyon okunur, sıralama istemcide (`addedAt`).
