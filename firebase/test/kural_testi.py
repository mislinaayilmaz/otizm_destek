"""Firestore kurallarının güvenlik testi: kim neyi okuyup yazabilir?

Gerçek projeye bağlanmaz; yalnızca bu bilgisayarda çalışan sahte veritabanına
(emülatör) istek atar. Çalıştırma (Java gerekir):

    firebase emulators:exec --only firestore --project demo-kurallar \
        "python3 firebase/test/kural_testi.py"
"""

import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

PROJE = os.environ.get("GCLOUD_PROJECT", "demo-kurallar")
SUNUCU = os.environ.get("FIRESTORE_EMULATOR_HOST", "127.0.0.1:8787")
KOK = f"projects/{PROJE}/databases/(default)/documents"
ADRES = f"http://{SUNUCU}/v1/{KOK}"
assert PROJE.startswith("demo-"), "Yalnızca sahte projede çalıştırın."


def b64(d):
    return base64.urlsafe_b64encode(json.dumps(d).encode()).rstrip(b"=").decode()


def oturum(uid, anonim=False):
    n = int(time.time())
    return ".".join([
        b64({"alg": "none", "typ": "JWT"}),
        b64({
            "iss": f"https://securetoken.google.com/{PROJE}", "aud": PROJE,
            "sub": uid, "user_id": uid, "iat": n, "exp": n + 3600, "auth_time": n,
            "firebase": {"sign_in_provider": "anonymous" if anonim else "password",
                         "identities": {}},
        }), ""])


class Zaman(str):
    """ISO biçiminde zaman damgası."""


def deger(v):
    if v is None: return {"nullValue": None}
    if isinstance(v, bool): return {"booleanValue": v}
    if isinstance(v, int): return {"integerValue": str(v)}
    if isinstance(v, float): return {"doubleValue": v}
    if isinstance(v, bytes): return {"bytesValue": base64.b64encode(v).decode()}
    if isinstance(v, Zaman): return {"timestampValue": str(v)}
    if isinstance(v, str): return {"stringValue": v}
    if isinstance(v, list): return {"arrayValue": {"values": [deger(x) for x in v]}}
    return {"mapValue": {"fields": {k: deger(x) for k, x in v.items()}}}


def istek(yontem, adres, kim, govde=None):
    r = urllib.request.Request(adres, method=yontem, headers={
        "Content-Type": "application/json", "Authorization": "Bearer " + kim},
        data=None if govde is None else json.dumps(govde).encode())
    try:
        with urllib.request.urlopen(r, timeout=20) as y:
            return y.status, y.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def yaz(kim, *islemler):
    """Tek seferde bir veya daha çok yazma (uygulamadaki `batch` gibi).

    İşlem: (yol, veri) bütün belge · (yol, veri, [alanlar]) yalnızca o alanlar ·
    veri `None` ise silme. `SUNUCU_ZAMANI` alanı sunucuda doldurulur.
    """
    ws = []
    for yol, veri, *alanlar in islemler:
        ad = f"{KOK}/{yol}"
        if veri is None:
            ws.append({"delete": ad})
            continue
        w = {"update": {"name": ad, "fields": {
            k: deger(v) for k, v in veri.items() if v is not SUNUCU_ZAMANI}}}
        zaman = [k for k, v in veri.items() if v is SUNUCU_ZAMANI]
        if zaman:
            w["updateTransforms"] = [
                {"fieldPath": k, "setToServerValue": "REQUEST_TIME"} for k in zaman]
        if alanlar:
            w["updateMask"] = {"fieldPaths": alanlar[0]}
        ws.append(w)
    return istek("POST", ADRES + ":commit", kim, {"writes": ws})


def oku(kim, yol):
    return istek("GET", f"{ADRES}/{yol}", kim)


SUNUCU_ZAMANI = object()
YONETICI = "owner"
anne, yabanci = oturum("anne"), oturum("yabanci")
cihaz, eski, saldirgan = (oturum(u, True) for u in ("cihaz", "eski", "saldirgan"))
bekleyen = oturum("bekleyen", True)


def once(dakika):
    return Zaman(time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() - 60 * dakika)))


AYAR = {"soundEnabled": True}
COCUK = {"parentIds": ["anne"], "name": "Ornek", "age": 7, "avatar": "🦊",
         "interests": ["tren"], "helpPhone": None, "settings": AYAR}
DURUM = {"currentActivity": "games", "lastSeenAt": 1, "latitude": 41.0, "longitude": 29.0,
         "locationAccuracyM": 10.0, "locationUpdatedAt": 1, "locationPermission": "whenInUse",
         "locationPrecise": True, "sharedPhone": False, "stars": 3}
CAGRI = {"status": "active", "createdAt": 1, "updatedAt": 1, "latitude": None, "longitude": None}
SES = {"from": "child", "audio": b"x", "durationMs": 900, "createdAt": 1, "heard": False}
ADIM = {"title": "Uyan", "emoji": "🌞", "order": 0, "timeLabel": None, "done": False}
OTURUM = {"childId": "c1", "activity": "games", "startedAt": 1, "endedAt": 2, "correct": 1, "wrong": 0}


def hazirla():
    """Her çalıştırmada aynı sahte veri (yönetici yetkisiyle)."""
    istek("DELETE", f"http://{SUNUCU}/emulator/v1/{KOK}", YONETICI)
    d, _ = yaz(YONETICI,
        ("children/c1", {**COCUK, "pairingCode": "111111", "eskiAlan": 1}),
        ("pairingCodes/111111", {"childId": "c1", "parentId": "anne"}),  # eski, süresiz kod
        ("pairingCodes/222222", {"childId": "c1", "parentId": "anne", "createdAt": once(1)}),
        ("pairingCodes/333333", {"childId": "c1", "parentId": "anne", "createdAt": once(11)}),
        ("pairingCodes/444444", {"childId": "c1", "parentId": "anne", "createdAt": once(1), "usedBy": "bekleyen"}),
        ("children/c1/devices/cihaz", {"code": "999999", "pairedAt": 1, "approved": True, "check": "47"}),
        ("children/c1/devices/eski", {"code": "111111", "pairedAt": 1}),  # onay adımından önce bağlanmış
        ("children/c1/devices/bekleyen", {"code": "444444", "pairedAt": 1, "approved": False, "check": "12"}),
        ("children/c1/live/status", {**DURUM, "eskiAlan": 1}),
        ("children/c1/schedule/s1", ADIM),
        ("children/c1/alerts/a1", CAGRI),
        ("children/c1/alerts/a2", CAGRI),
        ("children/c1/walkie/w1", SES),
        ("children/c1/walkieLive/channel", {"parentHereAt": 1, "childHereAt": 1}),
        ("parents/anne", {"name": "Anne", "email": "a@ornek.test", "phone": None, "eskiAlan": 1}))
    assert d == 200, d


sonuclar = []


def dene(ad, izinli, sonuc):
    kod = sonuc[0]
    izin = kod == 200
    tamam = izin == izinli and (izin or kod in (403, 404))
    sonuclar.append(tamam)
    print(("GEÇTİ " if tamam else "KALDI ") + ad + ("" if tamam else f"  → {kod} {sonuc[1][:160]}"))


IZIN, RET = True, False


def istek_yap(kim, uid, kod, cocuk="c1", **ek):
    """Çocuk telefonunun eşleşme isteği: kod "kullanıldı" olur, telefon onay bekler."""
    return yaz(kim,
        (f"pairingCodes/{kod}", {"usedBy": uid}, ["usedBy"]),
        (f"children/{cocuk}/devices/{uid}",
         {"code": kod, "pairedAt": 1, "approved": False, "check": "47", **ek}))


hazirla()
print("— Yabancılar")
dene("yabancı hesap çocuğu okuyamaz", RET, oku(yabanci, "children/c1"))
dene("yabancı hesap konumu okuyamaz", RET, oku(yabanci, "children/c1/live/status"))
dene("yabancı hesap bütün çocukları listeleyemez", RET, oku(yabanci, "children"))
dene("yabancı hesap ebeveyn profilini okuyamaz", RET, oku(yabanci, "parents/anne"))
dene("yabancı kendini ebeveyn listesine ekleyemez", RET,
     yaz(yabanci, ("children/c1", {"parentIds": ["anne", "yabanci"]}, ["parentIds"])))
dene("kodlar listelenemez", RET, oku(saldirgan, "pairingCodes"))

print("— Çocuk oluşturma")
dene("ebeveyn kendi adına çocuk ekler", IZIN, yaz(anne, ("children/c2", COCUK)))
dene("başkasının hesabına çocuk eklenemez", RET,
     yaz(yabanci, ("children/c3", {**COCUK, "parentIds": ["yabanci", "anne"]})))
dene("anonim oturum ebeveyn olamaz", RET,
     yaz(saldirgan, ("children/c4", {**COCUK, "parentIds": ["saldirgan"]})))
dene("1400 karakterlik ad yazılamaz", RET, yaz(anne, ("children/c5", {**COCUK, "name": "a" * 1400})))
dene("tanınmayan alan yazılamaz", RET, yaz(anne, ("children/c6", {**COCUK, "fazla": 1})))
dene("ebeveyn ayarları değiştirir", IZIN,
     yaz(anne, ("children/c1", {"settings": {"soundEnabled": False}}, ["settings"])))
dene("ebeveyn yardım numarasını yazar", IZIN,
     yaz(anne, ("children/c1", {"helpPhone": "+905550000000"}, ["helpPhone"])))

print("— Eşleştirme kodu")
yeni_kod = {"childId": "c1", "parentId": "anne", "createdAt": SUNUCU_ZAMANI}
dene("ebeveyn kod oluşturur", IZIN, yaz(anne, ("pairingCodes/555555", yeni_kod)))
dene("yabancı bu çocuğa kod oluşturamaz", RET,
     yaz(yabanci, ("pairingCodes/555556", {**yeni_kod, "parentId": "yabanci"})))
dene("ileri tarihli (süresi uzatılmış) kod oluşturulamaz", RET,
     yaz(anne, ("pairingCodes/555557", {**yeni_kod, "createdAt": Zaman("2099-01-01T00:00:00Z")})))
dene("geçerli kod okunur", IZIN, oku(saldirgan, "pairingCodes/222222"))
dene("süresi dolan kod okunamaz", RET, oku(saldirgan, "pairingCodes/333333"))
dene("eski süresiz kod okunamaz", RET, oku(saldirgan, "pairingCodes/111111"))
dene("süresi dolan kodla istek yapılamaz", RET, istek_yap(saldirgan, "saldirgan", "333333"))
dene("eski süresiz kodla istek yapılamaz", RET, istek_yap(saldirgan, "saldirgan", "111111"))
dene("kullanılmış kodla istek yapılamaz", RET, istek_yap(saldirgan, "saldirgan", "444444"))
dene("olmayan kodla istek yapılamaz", RET, istek_yap(saldirgan, "saldirgan", "000000"))
dene("telefon kendini onaylı kaydedemez", RET, istek_yap(saldirgan, "saldirgan", "222222", approved=True))
dene("kodu kullanıldı yapmadan istek yapılamaz", RET, yaz(saldirgan, (
    "children/c1/devices/saldirgan", {"code": "222222", "pairedAt": 1, "approved": False, "check": "47"})))
dene("geçerli kodla istek yapılır", IZIN, istek_yap(saldirgan, "saldirgan", "222222"))
dene("telefon kendi isteğinin durumunu okur", IZIN, oku(saldirgan, "children/c1/devices/saldirgan"))

print("— Onay bekleyen telefon hiçbir şey göremez")
dene("çocuğu okuyamaz", RET, oku(bekleyen, "children/c1"))
dene("konumu okuyamaz", RET, oku(bekleyen, "children/c1/live/status"))
dene("yardım çağrısı oluşturamaz", RET, yaz(bekleyen, ("children/c1/alerts/x", CAGRI)))
dene("kendini onaylayamaz", RET,
     yaz(bekleyen, ("children/c1/devices/bekleyen", {"approved": True}, ["approved"])))
dene("ebeveyn onaylar", IZIN,
     yaz(anne, ("children/c1/devices/bekleyen", {"approved": True}, ["approved"]), ("pairingCodes/444444", None)))
dene("onaydan sonra çocuğu okur", IZIN, oku(bekleyen, "children/c1"))
dene("ebeveyn telefonu kaldırır", IZIN, yaz(anne, ("children/c1/devices/bekleyen", None)))
dene("kaldırılan telefon artık okuyamaz", RET, oku(bekleyen, "children/c1"))

print("— Çocuğun telefonu")
dene("onay adımından önce bağlanan telefon çalışır", IZIN, oku(eski, "children/c1"))
dene("kendi çocuğunu okur", IZIN, oku(cihaz, "children/c1"))
dene("kısıtlamaları değiştiremez", RET, yaz(cihaz, ("children/c1", {"settings": {}}, ["settings"])))
dene("ebeveyn listesine kendini ekleyemez", RET,
     yaz(cihaz, ("children/c1", {"parentIds": ["anne", "cihaz"]}, ["parentIds"])))
dene("başka telefonu kaldıramaz", RET, yaz(cihaz, ("children/c1/devices/eski", None)))
dene("durumunu yazar", IZIN, yaz(cihaz, ("children/c1/live/status", {
    "latitude": 41.1, "longitude": 29.1, "locationAccuracyM": None, "lastSeenAt": 2},
    ["latitude", "longitude", "locationAccuracyM", "lastSeenAt"])))
dene("bir yıldız ekler", IZIN, yaz(cihaz, ("children/c1/live/status", {"stars": 4}, ["stars"])))
dene("999999 yıldız yazamaz", RET, yaz(cihaz, ("children/c1/live/status", {"stars": 999999}, ["stars"])))
dene("konuma yazı yazamaz", RET, yaz(cihaz, ("children/c1/live/status", {"latitude": "bozuk"}, ["latitude"])))
dene("tanınmayan durum alanı yazamaz", RET, yaz(cihaz, ("children/c1/live/status", {"fazla": "x"}, ["fazla"])))
dene("program adımını bitti yapar", IZIN, yaz(cihaz, ("children/c1/schedule/s1", {"done": True}, ["done"])))
dene("program adımının adını değiştiremez", RET, yaz(cihaz, ("children/c1/schedule/s1", {"title": "x"}, ["title"])))
dene("oturum kaydı ekler", IZIN, yaz(cihaz, ("children/c1/sessions/o1", OTURUM)))
dene("bozuk oturum kaydı ekleyemez", RET, yaz(cihaz, ("children/c1/sessions/o2", {**OTURUM, "startedAt": "dün"})))
dene("oyun ayrıntılı oturum kaydı ekler", IZIN, yaz(cihaz, ("children/c1/sessions/o3", {
    **OTURUM, "item": "colors", "tries": 2, "completed": 1,
    "mistakes": [{"question": "Mor olanı bul", "picked": "Mavi", "expected": "Mor"}]})))
dene("31 yanlışlı oturum kaydı ekleyemez", RET, yaz(cihaz, ("children/c1/sessions/o4", {
    **OTURUM, "mistakes": [{"question": "x"}] * 31})))
CIKTI = {"kind": "left", "at": 1, "placeId": "ev", "placeName": "Ev"}
dene("evden çıkışı yazar", IZIN,
     yaz(cihaz, ("children/c1/live/status", {"placeEvents": [CIKTI] * 20}, ["placeEvents"])))
dene("21 olay yazamaz", RET,
     yaz(cihaz, ("children/c1/live/status", {"placeEvents": [CIKTI] * 21}, ["placeEvents"])))
dene("olaylar yerine yazı yazamaz", RET,
     yaz(cihaz, ("children/c1/live/status", {"placeEvents": "x"}, ["placeEvents"])))
EV = {"id": "ev", "name": "Ev", "latitude": 41.0, "longitude": 29.0, "radiusM": 150, "lockOutside": True}
dene("kayıtlı yerleri değiştiremez", RET, yaz(cihaz, ("children/c1", {"places": []}, ["places"])))
dene("ebeveyn yer kaydeder", IZIN, yaz(anne, ("children/c1", {"places": [EV]}, ["places"])))
dene("ebeveyn 11 yer kaydedemez", RET, yaz(anne, ("children/c1", {"places": [EV] * 11}, ["places"])))
dene("yabancı kayıtlı yerleri göremez", RET, oku(yabanci, "children/c1"))
dene("duygu kaydı ekler", IZIN, yaz(cihaz, ("children/c1/emotions/e1", {"childId": "c1", "emotion": "sad", "at": 1})))
dene("500 KB'lık duygu kaydı ekleyemez", RET, yaz(cihaz, ("children/c1/emotions/e2", {"rastgele": "x" * 500000})))

print("— Yardım çağrısı")
dene("çocuk çağrı oluşturur", IZIN, yaz(cihaz, ("children/c1/alerts/a3", CAGRI)))
dene("çocuk konumlu çağrı oluşturur", IZIN, yaz(cihaz, ("children/c1/alerts/a4", {**CAGRI, "latitude": 41.0, "longitude": 29.0})))
dene("çocuk çağrıyı kendisi \"görüldü\" yapamaz", RET,
     yaz(cihaz, ("children/c1/alerts/a1", {"status": "acknowledged", "updatedAt": 2}, ["status", "updatedAt"])))
dene("çocuk çağrıyı iptal eder", IZIN,
     yaz(cihaz, ("children/c1/alerts/a2", {"status": "cancelled", "updatedAt": 2}, ["status", "updatedAt"])))
dene("ebeveyn \"görüldü\" yapar", IZIN,
     yaz(anne, ("children/c1/alerts/a1", {"status": "acknowledged", "updatedAt": 2}, ["status", "updatedAt"])))
dene("ebeveyn çağrıyı kapatır", IZIN,
     yaz(anne, ("children/c1/alerts/a1", {"status": "cancelled", "updatedAt": 3}, ["status", "updatedAt"])))

print("— Telsiz")
dene("çocuk kendi adına ses gönderir", IZIN, yaz(cihaz, ("children/c1/walkie/w2", SES)))
dene("çocuk ebeveyn adına ses gönderemez", RET, yaz(cihaz, ("children/c1/walkie/w3", {**SES, "from": "parent"})))
dene("ebeveyn ses gönderir", IZIN, yaz(anne, ("children/c1/walkie/w4", {**SES, "from": "parent"})))
dene("çocuk telsize geldiğini yazar", IZIN, yaz(cihaz, ("children/c1/walkieLive/channel",
     {"childHereAt": 5, "childReady": "h1"}, ["childHereAt", "childReady"])))
dene("çocuk teklifi yanıtlar", IZIN, yaz(cihaz, ("children/c1/walkieLive/channel",
     {"answer": {"for": "t1", "sdp": "x", "type": "answer"}}, ["answer"])))
dene("çocuk \"ailen telsizde\" yazamaz", RET,
     yaz(cihaz, ("children/c1/walkieLive/channel", {"parentHereAt": 5}, ["parentHereAt"])))
dene("ebeveyn bağlantı teklif eder", IZIN, yaz(anne, ("children/c1/walkieLive/channel",
     {"parentHereAt": 5, "offer": {"id": "t1", "for": "h1", "sdp": "x", "type": "offer"}, "answer": None},
     ["parentHereAt", "offer", "answer"])))
aday = {"offerId": "t1", "candidate": "x", "sdpMid": "0", "sdpMLineIndex": 0}
dene("çocuk ağ adayını yazar", IZIN, yaz(cihaz, ("children/c1/walkieLive/channel/childCandidates/k1", aday)))
dene("çocuk ebeveynin adayını yazamaz", RET, yaz(cihaz, ("children/c1/walkieLive/channel/parentCandidates/k1", aday)))
dene("ebeveyn eski adayları siler", IZIN, yaz(anne, ("children/c1/walkieLive/channel/childCandidates/k1", None)))

print("— Ebeveyn hesabı")
dene("ebeveyn kendi profilini yazar", IZIN, yaz(anne, ("parents/anne", {"name": "Anne Yeni"}, ["name"])))
dene("anonim oturum profil oluşturamaz", RET, yaz(saldirgan, ("parents/saldirgan", {"name": "x"})))
dene("500 KB'lık profil yazılamaz", RET, yaz(anne, ("parents/anne", {"name": "x" * 500000}, ["name"])))

print(f"\n{sum(sonuclar)}/{len(sonuclar)} geçti")
sys.exit(0 if all(sonuclar) else 1)
