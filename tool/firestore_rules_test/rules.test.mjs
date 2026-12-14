import { initializeTestEnvironment, assertSucceeds as ok, assertFails as no } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, updateDoc, deleteDoc, collection, query, where, getDocs, orderBy, writeBatch, increment, arrayUnion, arrayRemove, serverTimestamp, runTransaction, deleteField, documentId } from 'firebase/firestore';
import fs from 'fs';
const env = await initializeTestEnvironment({ projectId: 'demo-bv', firestore: { rules: fs.readFileSync('../../firestore.rules','utf8'), host:'127.0.0.1', port:8080 } });
const A = env.authenticatedContext('a').firestore(), B = env.authenticatedContext('b').firestore(), U = env.unauthenticatedContext().firestore();
let n=0, f=0; const t = async (name, p) => { n++; try { await p; } catch(e){ f++; console.log('FAIL', name, e.message.split('\n')[0]); } };
// kayıt + okul topluluğu (transaction)
const join = (db, uid) => runTransaction(db, async tx => {
  const c = doc(db,'communities/yildiz'), m = doc(db,`communities/yildiz/members/${uid}`);
  const cs = await tx.get(c); const ms = await tx.get(m);
  if (!cs.exists()) { tx.set(c,{name:'YTÜ',isSchool:true,schoolId:'yildiz',memberCount:1,visibility:'schoolOnly'}); tx.set(m,{role:'member',joinedAt:serverTimestamp()}); }
  else if (!ms.exists()) { tx.update(c,{memberCount:increment(1)}); tx.set(m,{role:'member',joinedAt:serverTimestamp()}); }
  tx.set(doc(db,`users/${uid}`),{communityIds:arrayUnion('yildiz')},{merge:true});
});
await t('a profil', ok(setDoc(doc(A,'users/a'),{displayName:'Mert Yılmaz',shortName:'Mert Y.',schoolId:'yildiz',communityIds:arrayUnion('yildiz')},{merge:true})));
await t('b profil', ok(setDoc(doc(B,'users/b'),{displayName:'Elif Y',shortName:'Elif Y.',schoolId:'yildiz'},{merge:true})));
await t('a başkasının profili yazamaz', no(setDoc(doc(A,'users/b'),{x:1},{merge:true})));
await t('a join', ok(join(A,'a'))); await t('b join', ok(join(B,'b')));
await t('anon okuyamaz', no(getDoc(doc(U,'users/a'))));
await t('b a profili okur', ok(getDoc(doc(B,'users/a'))));
await t('communities whereIn', ok(getDocs(query(collection(A,'communities'), where(documentId(),'in',['yildiz'])))));
await t('search', ok(getDocs(query(collection(A,'communities'), where('visibility','==','open')))));
// kulüp
const bt = writeBatch(A); const cref = doc(A,'communities/kulup');
bt.set(cref,{name:'Kamp',isSchool:false,founderUid:'a',memberCount:1,visibility:'secret',inviteCode:'X1'});
bt.set(doc(A,'communities/kulup/members/a'),{role:'founder'}); bt.set(doc(A,'users/a'),{communityIds:arrayUnion('kulup')},{merge:true});
await t('kulüp kur', ok(bt.commit()));
await t('b kurucu olamaz', no(setDoc(doc(B,'communities/kulup/members/b'),{role:'founder'})));
await t('kod ile ara', ok(getDocs(query(collection(B,'communities'), where('inviteCode','==','X1')))));
const bj = writeBatch(B); bj.set(doc(B,'communities/kulup/members/b'),{role:'member'}); bj.set(doc(B,'users/b'),{communityIds:arrayUnion('kulup')},{merge:true}); bj.update(doc(B,'communities/kulup'),{memberCount:increment(1)});
await t('b katıl', ok(bj.commit()));
await t('b ayar değiştiremez', no(updateDoc(doc(B,'communities/kulup'),{visibility:'open'})));
await t('a görünürlük', ok(updateDoc(doc(A,'communities/kulup'),{visibility:'open',inviteCode:deleteField(),schoolId:deleteField()})));
await t('b okulu silemez', no(deleteDoc(doc(B,'communities/yildiz'))));
await t('a okul ayarı yapamaz', no(updateDoc(doc(A,'communities/yildiz'),{name:'x'})));
await t('settings', ok(setDoc(doc(A,'users/a/private/settings'),{x:1},{merge:true})));
await t('b a settings okuyamaz', no(getDoc(doc(B,'users/a/private/settings'))));
// ilan
const L = {title:'Casio fx-991EX',ownerId:'a',ownerName:'Mert Y.',communityIds:['yildiz','kulup'],status:'active',favoriteCount:0,postedAt:serverTimestamp()};
await t('ilan ekle', ok(setDoc(doc(A,'listings/l1'),L)));
await t('b a adına ilan açamaz', no(setDoc(doc(B,'listings/l2'),L)));
await t('sorgu', ok(getDocs(query(collection(B,'listings'), where('communityIds','array-contains-any',['yildiz'])))));
await t('a güncelle', ok(updateDoc(doc(A,'listings/l1'),{title:'Casio',ownerId:'a',communityIds:['yildiz']})));
await t('unpublish', ok(updateDoc(doc(A,'listings/l1'),{status:'unpublished'})));
await updateDoc(doc(A,'listings/l1'),{status:'active'});
await t('b başlık değiştiremez', no(updateDoc(doc(B,'listings/l1'),{title:'x'})));
const fv = writeBatch(B); fv.set(doc(B,'users/b/favorites/l1'),{addedAt:serverTimestamp()}); fv.update(doc(B,'listings/l1'),{favoriteCount:increment(1)});
await t('favori', ok(fv.commit()));
const fv2 = writeBatch(B); fv2.delete(doc(B,'users/b/favorites/l1')); fv2.update(doc(B,'listings/l1'),{favoriteCount:increment(-1)});
await t('favori geri', ok(fv2.commit()));
await t('b +5 yapamaz', no(updateDoc(doc(B,'listings/l1'),{favoriteCount:increment(5)})));
await t('fav başkası okuyamaz', no(getDocs(collection(A,'users/b/favorites'))));
// sohbet
const cid = 'l1_a_b'; const sc = writeBatch(B);
sc.set(doc(B,`chats/${cid}`),{members:['a','b'],names:{a:'Mert Y.',b:'Elif Y.'},listingId:'l1',unread:{a:1,b:0},hiddenFor:[]});
sc.set(doc(B,`chats/${cid}/messages/m1`),{senderId:'b',text:'Bende var',kind:'response',status:'pending',sentAt:serverTimestamp()});
sc.set(doc(B,'listings/l1/responses/b'),{responderId:'b',responderName:'Elif Y.',text:'x',chatId:cid,createdAt:serverTimestamp()});
await t('olmayan sohbet sor', ok(getDoc(doc(B,`chats/${cid}`))));
await t('sohbet aç', ok(sc.commit()));
await t('a sohbetleri', ok(getDocs(query(collection(A,'chats'), where('members','array-contains','a')))));
await t('a mesajlar', ok(getDocs(query(collection(A,`chats/${cid}/messages`), orderBy('sentAt')))));
const C = env.authenticatedContext('c').firestore();
await t('c sohbeti okuyamaz', no(getDoc(doc(C,`chats/${cid}`))));
await t('c mesajları okuyamaz', no(getDocs(collection(C,`chats/${cid}/messages`))));
await t('c mesaj yazamaz', no(setDoc(doc(C,`chats/${cid}/messages/x`),{senderId:'c',text:'x'})));
await t('sahip yanıtları okur', ok(getDocs(collection(A,'listings/l1/responses'))));
await t('c yanıtları okuyamaz', no(getDocs(collection(C,'listings/l1/responses'))));
const sm = writeBatch(A); sm.set(doc(A,`chats/${cid}/messages/m2`),{senderId:'a',text:'ok',kind:'text',sentAt:serverTimestamp()}); sm.update(doc(A,`chats/${cid}`),{lastText:'ok',lastSenderId:'a','unread.b':increment(1),hiddenFor:[]});
await t('mesaj gönder', ok(sm.commit()));
await t('kabul', ok(updateDoc(doc(A,`chats/${cid}/messages/m1`),{status:'accepted'})));
await t('okundu', ok(updateDoc(doc(A,`chats/${cid}`),{'unread.a':0})));
await t('gizle', ok(updateDoc(doc(A,`chats/${cid}`),{hiddenFor:arrayUnion('a')})));
await t('engelle', ok(setDoc(doc(A,'users/a/blocked/b'),{name:'Elif Y.',blockedAt:serverTimestamp()})));
await t('engellenenler', ok(getDocs(collection(A,'users/a/blocked'))));
// bildirim
const N = {type:'message',fromUid:'a',fromName:'Mert Y.',isRead:false,createdAt:serverTimestamp()};
await t('bildirim yaz', ok(setDoc(doc(A,`users/b/notifications/msg_${cid}`),N)));
await t('bildirim yenile', ok(setDoc(doc(A,`users/b/notifications/msg_${cid}`),{...N,messageText:'2'})));
await t('sahte gönderen', no(setDoc(doc(C,'users/b/notifications/z'),{...N})));
await t('b bildirimler', ok(getDocs(query(collection(B,'users/b/notifications'), orderBy('createdAt','desc')))));
await t('a b bildirimlerini okuyamaz', no(getDocs(collection(A,'users/b/notifications'))));
await t('okundu işaretle', ok(updateDoc(doc(B,`users/b/notifications/msg_${cid}`),{isRead:true})));
await t('bildirim sil', ok(deleteDoc(doc(B,`users/b/notifications/msg_${cid}`))));
// ödünç işlemi (Kişi 5): b "Bende var"/"Ödünç iste" dedi, ilan sahibi a kabul eder (DealWriter batch'i)
const dref = doc(A,'deals/d1');
const D = {listingId:'l1',chatId:cid,title:'Casio',ownerId:'a',borrowerId:'b',members:['a','b'],names:{a:'Mert Y.',b:'Elif Y.'},status:'awaitingHandover',reviewedBy:[],createdAt:serverTimestamp()};
await setDoc(doc(B,`chats/${cid}/messages/m3`),{senderId:'b',text:'Ödünç alabilir miyim?',kind:'response',status:'pending',sentAt:serverTimestamp()});
const ac = writeBatch(A);
ac.set(dref,D);
ac.update(doc(A,`chats/${cid}`),{agreement:{place:'Kütüphane önü'},dealId:'d1'});
ac.update(doc(A,`chats/${cid}/messages/m3`),{status:'accepted'});
ac.update(doc(A,'listings/l1/responses/b'),{status:'accepted'});
await t('kabul batch (işlem + anlaşma + mesaj + karşılık)', ok(ac.commit()));
await t('c işlemi okuyamaz', no(getDoc(doc(C,'deals/d1'))));
await t('b işlemi okur', ok(getDoc(doc(B,'deals/d1'))));
await t('b işlemlerim sorgusu', ok(getDocs(query(collection(B,'deals'), where('members','array-contains','b')))));
await t('c başkaları adına işlem açamaz', no(setDoc(doc(C,'deals/d2'),D)));
await t('tek kişilik işlem olmaz', no(setDoc(doc(A,'deals/d3'),{...D,members:['a','a'],borrowerId:'a'})));
await t('b karşılık durumunu kendi değiştirebilir', ok(updateDoc(doc(B,'listings/l1/responses/b'),{status:'accepted',responderId:'b'})));
await t('c karşılık durumunu değiştiremez', no(updateDoc(doc(C,'listings/l1/responses/b'),{status:'rejected'})));
await t('a karşılık metnini değiştiremez', no(updateDoc(doc(A,'listings/l1/responses/b'),{text:'x'})));
await t('a kod üretir', ok(updateDoc(doc(A,'deals/d1'),{code:{value:'123456',step:'handover',by:'a'}})));
await t('b teslimi onaylar', ok(updateDoc(doc(B,'deals/d1'),{status:'onLoan',code:deleteField()})));
await t('c durumu değiştiremez', no(updateDoc(doc(C,'deals/d1'),{status:'completed'})));
await t('b rolleri değiştiremez', no(updateDoc(doc(B,'deals/d1'),{ownerId:'b',borrowerId:'a'})));
await t('a iade (tamamlandı)', ok(updateDoc(doc(A,'deals/d1'),{status:'completed'})));
// değerlendirme
const R = {dealId:'d1',authorUid:'b',authorName:'Elif Y.',targetUid:'a',stars:5,tags:['onTime'],text:'Teşekkürler',role:'borrowed',createdAt:serverTimestamp()};
const rv = writeBatch(B); rv.set(doc(B,'reviews/d1_b'),R); rv.update(doc(B,'deals/d1'),{reviewedBy:arrayUnion('b'),'givenReviews.b':{stars:5}});
await t('b değerlendirir', ok(rv.commit()));
await t('a yorumları okur', ok(getDocs(query(collection(A,'reviews'), where('targetUid','==','a')))));
await t('c işlem dışında değerlendiremez', no(setDoc(doc(C,'reviews/d1_c'),{...R,authorUid:'c'})));
await t('kendini değerlendiremez', no(setDoc(doc(A,'reviews/d1_a'),{...R,authorUid:'a',targetUid:'a'})));
await t('başkası adına yorum olmaz', no(setDoc(doc(A,'reviews/d1_b'),R)));
await t('yıldız 1–5', no(setDoc(doc(A,'reviews/d1_a'),{...R,authorUid:'a',targetUid:'b',stars:9})));
await t('a kendi puanını yazar', ok(setDoc(doc(A,'users/a'),{ratingAvg:5,ratingCount:1,transactions:1,onTimeRate:0},{merge:true})));
await t('b a puanını yazamaz', no(setDoc(doc(B,'users/a'),{ratingAvg:1},{merge:true})));
// şikâyet
await t('şikâyet yaz', ok(setDoc(doc(B,'reports/r1'),{kind:'user',reporterUid:'b',targetUid:'a',reason:'fake',createdAt:serverTimestamp()})));
await t('sahte şikâyetçi', no(setDoc(doc(B,'reports/r2'),{kind:'user',reporterUid:'a',targetUid:'b'})));
await t('şikâyet okunmaz', no(getDoc(doc(B,'reports/r1'))));
// iade hatırlatması (ödünç veren a, b'ye)
await t('iade bildirimi', ok(setDoc(doc(A,'users/b/notifications/due_d1'),{type:'dueSoon',fromUid:'a',fromName:'Mert Y.',isRead:false,createdAt:serverTimestamp()})));
// ayrıl / sil
const lv = writeBatch(B); lv.delete(doc(B,'communities/kulup/members/b')); lv.set(doc(B,'users/b'),{communityIds:arrayRemove('kulup')},{merge:true}); lv.update(doc(B,'communities/kulup'),{memberCount:increment(-1)});
await t('ayrıl', ok(lv.commit()));
await t('b kulübü silemez', no(deleteDoc(doc(B,'communities/kulup'))));
await t('a üyeleri sil', ok(deleteDoc(doc(A,'communities/kulup/members/a'))));
await t('a kulübü sil', ok(deleteDoc(doc(A,'communities/kulup'))));
console.log(`${n-f}/${n} geçti`); await env.cleanup(); process.exit(f?1:0);
