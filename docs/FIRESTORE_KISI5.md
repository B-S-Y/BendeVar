# Firestore · Profil ve işlem yönetimi (Kişi 5)

Kod: `lib/data/firebase/firebase_profile_repository.dart`, kabul anı `lib/data/firebase/deal_writer.dart`, alan adları ve dönüşümler `lib/data/firebase/firebase_profile_mappers.dart` (tek yerde). Aç/kapa: `lib/app/di.dart` → `kUseFirebaseProfile`.

Kaynak: "Bende Var – Firestore Veri Şeması Taslağı" (6 Ara 2026). Taslaktan ayrılınan yerler `docs/DEVIATIONS.md` → "Sudem · Profil Firebase'e geçişi".

## Koleksiyonlar

### `deals/{otomatik id}`
Bir karşılık kabul edilince açılır (`DealWriter`). Ödünçlerim (5.07/5.08), işlem detayı, Bekleyenler (5.01), Geçmiş (5.17) ve iade hatırlatmaları buradan okunur.

| Alan | Tür | Not |
|---|---|---|
| listingId, chatId, title | string | |
| ownerId | string | eşyanın sahibi (ödünç veren) |
| borrowerId | string | ödünç alan |
| members | array<string> | `[ownerId, borrowerId]`, sorgu ve kural için |
| names | map uid → string | kısa ad ("Mert Y.") |
| fullNames | map uid → string | ad soyad |
| mode | string | hep `lend` (satış kaldırıldı) |
| status | string | `awaitingHandover` / `onLoan` / `completed` / `cancelled`. `overdue` saklanmaz: `onLoan` ve `dueAt` geçmişse uygulama gecikmiş sayar |
| agreedAt, createdAt | timestamp | sunucu saati |
| handoverAt, dueAt, returnedAt | timestamp | teslimde süre teslim anından yeniden başlar |
| place | string | teslim / iade yeri |
| price, priceUnit | number?, string? | boşsa ücretsiz |
| payment | string | `cash` / `iban` |
| reminderOn | bool | iade hatırlatması (5.12) |
| remindersSent | map | `dueSoon: true`, `overdue: <gün>`; hatırlatma iki kez gitmesin |
| earlyReturn | map? | `at`, `place`, `status` (`pending`), `by`; cevaplanınca silinir |
| code | map? | `value` (6 hane), `step` (`handover` / `giveBack`), `by` (üreten uid), `expiresAt` (5 dk); onaylanınca silinir |
| reviewedBy | array<string> | değerlendiren uid'ler |
| givenReviews | map uid → {stars, text, tags} | 5.13'te "senin yorumun" |

Sorgu: `where('members', arrayContains: uid).limit(200)`; sıralama uygulamada (dizin gerekmez).

### `reviews/{dealId}_{authorUid}`
| Alan | Tür | Not |
|---|---|---|
| dealId, authorUid, authorName, targetUid | string | |
| stars | int | 1–5 |
| tags | array<string> | `onTime`, `careful`, `goodCommunication`, `clean` |
| text | string | |
| role | string | yazanın rolü: `lent` (ödünç verdi) / `borrowed` (ödünç aldı) |
| itemPhrase | string | eşyanın adı |
| createdAt | timestamp | |

Sorgu: `where('targetUid', isEqualTo: uid)`. Kimlik sabit olduğu için bir kişi bir işlemi bir kez değerlendirir.

### `reports/{otomatik id}`
| Alan | Tür | Not |
|---|---|---|
| kind | string | `user` (5.04 ⋯) / `deal` (5.14) |
| reporterUid, targetUid, dealId | string | |
| reason | string | `UserReportReason` ya da `IssueKind` adı |
| description | string | |
| photos | array<string> | en çok 3, `data:image/jpeg;base64,...` |
| createdAt | timestamp | |

Yalnızca yazılır; okuma Firebase konsolundan.

### `users/{uid}` (Kişi 5'in yazdığı alanlar)
`displayName`, `shortName` (ad değişince), `department`, `bio`, `deliveryPoints`, `photoUrl` (veri dizisi, en çok 400.000 karakter), `ratingAvg`, `ratingCount`, `transactions`, `onTimeRate`.

Puan alanlarını **kişinin kendi uygulaması** yorumlarından ve işlemlerinden hesaplayıp yazar (`statsOf`); kurallar başkasının `users` belgesine yazmaya izin vermez.

## Başka modüllere yazılanlar (kabul anı, tek WriteBatch)
| Yol | Alan | Okuyan |
|---|---|---|
| `chats/{id}` | `agreement {place, from, to, price}`, `dealId` | Kişi 4 · Anlaşma özeti kartı |
| `chats/{id}/messages/{karşılık}` | `status = accepted` | Kişi 4 · karşılık kartı |
| `listings/{id}` | ihtiyaçsa `status = closed` | Kişi 2/3 · Ana Sayfa'da görünmez |
| `listings/{id}/responses/{uid}` | `status = accepted` / `rejected` | Kişi 5 · İhtiyaçlarım |
| `users/{uid}/notifications/{id}` | `dueSoon`, `overdue` (`due_{dealId}`, `overdue_{dealId}`), `accepted` | Kişi 4 · Bildirimler |

## Kurallar
`firestore.rules` → "Ödünç işlemleri", "Değerlendirmeler", "Şikâyetler" ve `responses` içindeki sahip istisnası. Emülatör denemesi `tool/firestore_rules_test/rules.test.mjs` ("ödünç işlemi" bölümü).

## Dizin
Gerekmez: `deals` tek `arrayContains`, `reviews` tek eşitlik, ihtiyaçlar iki eşitlik süzgeciyle (`ownerId`, `kind`) sorgulanır; sıralamalar uygulamada.
