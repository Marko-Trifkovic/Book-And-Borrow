# Book & Borrow: plan izrade frontenda

Izvori: prijava (tačke 4–6), skice u `docs/mockups`, upute za izradu 2026. Cilj je kod koji se na odbrani lako objasni, pa se bira jednostavnije rješenje gdje god ispunjava uslov.

## Preduslovi (1 i 2 riješeni)

### 1. Ime foldera

Folder se mora preimenovati iz `Book&Borrow` u `BookBorrow`. Provjereno na praznom projektu: sa `&` u putanji ne prolaze ni `flutter build windows` ni `flutter build apk`. Razmak u `Master Folder` ne smeta Windows buildu.

Docker baza ostaje ista, jer compose u oba slučaja koristi ime `bookborrow`.

### 2. Android NDK

Na računaru nedostaje NDK `28.2.13676358`, a Gradle ga nije uspio sam instalirati, pa `flutter build apk` pada. Instalira se kroz Android SDK Manager (kartica SDK Tools, „NDK (Side by side)“). Nakon toga treba ponoviti probni APK build, jer Android build sa razmakom u putanji još nije potvrđen. Urađeno: NDK je instaliran, a probni release APK prolazi i u putanji sa razmakom.

### 3. Windows Developer Mode

Desktop aplikacija koristi plugin `file_picker`, a Flutter za pluginove na Windowsu pravi simboličke linkove. Zato Developer Mode mora biti uključen (`start ms-settings:developers`), inače `flutter run` i `flutter build windows` padaju.

## Struktura

```
frontend/
├── bookborrow_shared/     zajednički Dart paket: modeli, provideri, HTTP klijent, tema, validatori
├── bookborrow_desktop/    Windows, samo Admin
└── bookborrow_mobile/     Android, samo Member
```

Zajednički paket postoji jer upute traže da se iste klase ne drže na dva mjesta. Promjena modela radi se jednom i vrijedi za obje aplikacije.

U svakoj aplikaciji: `lib/main.dart`, `lib/layouts/master_screen.dart`, `lib/screens/`, `lib/widgets/`.

| Tema | Odluka |
|---|---|
| Stanje | `provider` (`ChangeNotifier`), kao na vježbama |
| API | `BaseProvider<T>` sa `get`, `getById`, `insert`, `update`, `delete`; ostali provideri ga nasljeđuju |
| Modeli | `json_serializable` |
| Adresa API-ja | `String.fromEnvironment('API_BASE_URL')`; zadano `http://localhost:5280` (desktop) i `http://10.0.2.2:5280` (mobilna) |
| Token | u memoriji `AuthProvider`-a; nakon gašenja aplikacije ponovo se prijavljuje |
| HTTP 401 | jedno mjesto u `ApiClient` (koriste ga svi provideri): briše token i vraća na login |
| Greške | poruka sa servera prikazuje se korisniku: validacija ispod polja, poslovno pravilo u snackbaru |
| Slike | `Image.network` sa tokenom u zaglavlju; bez slike se prikazuje prvo slovo naslova |
| Material | paket `material_ui`, jer je `package:flutter/material.dart` u ovoj verziji Fluttera zastario |
| Navigacija | obični `Navigator.push`, bez dodatnog routera |
| Jezik | bosanski, kao i poruke sa servera |

Paketi: `provider`, `http`, `json_annotation`, `intl`, `file_picker` (desktop), `image_picker` (mobilna), `fl_chart` (desktop izvještaji). Pravila stila iz backenda vrijede i ovdje: konkretni tipovi umjesto `var`, bez komentara, prazan red prije `return`.

Izgled prati skice: tamnoplava, zlatna i krem, Playfair Display za naslove. Fontovi se pakuju u aplikaciju.

## Pravila za svaki ekran (iz uputa)

- Lista ima pretragu ili filter i paginaciju; najnoviji zapis je na vrhu i osvježava se sama nakon snimanja.
- Greška stoji ispod polja i kaže koji je format ispravan. Server ima istu ili strožiju provjeru.
- Dropdown se puni iz baze, datum se bira pickerom, true/false preklopnikom.
- Brisanje, odbijanje, otkazivanje i slanje zahtjeva traže potvrdu.
- Nedostupna akcija je onemogućena i piše zašto.
- Forma ima „X“, ekran ima „Nazad“, ID iz baze se nigdje ne prikazuje.
- Dugmad za posudbu prate `allowedActions` sa servera, aplikacija ne računa sama šta je dozvoljeno.

## Faza F0: dopune backenda (urađeno)

Poređenje skica i prijave sa trenutnim API-jem pokazalo je šta nedostaje:

1. **Odabir primjerka (prijava 5.3).** Član bira primjerak, a sada ga dodjeljuje server pri odobrenju. `LoanInsertRequest` dobija `BookCopyId` (neobavezan). Pri odobrenju server uzima taj primjerak ako je slobodan, inače prvi slobodan. Rezervacija i dalje ima svoj primjerak.
2. **Redoslijed lista.** Najnoviji zapis prvi (jedna linija u `BaseService`).
3. **Istorija posudbi (4.4).** Filter za sve zatvorene statuse odjednom: `GET api/loans?IsClosed=true`.
4. **Podaci za tabele.** E-mail člana u `LoanResponse`; ocjena i broj slobodnih primjeraka u `WishlistItemResponse`.
5. **Slika člana.** `GET api/users/{id}/image` za admina, jer upute traže sliku uz naziv.
6. **Broj primjeraka pri dodavanju knjige (4.1).** Polje `copyCount` (0–100), samo pri unosu; server sam pravi inventarne brojeve.
7. **Brojke za ekran izvještaja.** `GET api/reports/summary` za četiri kartice i dva grafikona sa skice. Sve brojke se odnose na knjige preuzete u periodu; kasni posudba koja nije vraćena u roku.
8. **Sitnice iz uputa.** Nazivi rola u statičkoj klasi `Roles`; Worker ponavlja neuspjelo slanje (1, 2, 4, 8 s); države više nisu javne. Gradovi ostaju javni, jer registracija mora imati dropdown gradova.
9. **`allowedActions` po ulozi.** Član dobija samo `Cancel`, i to dok je zahtjev na čekanju; admin dobija sve dozvoljene akcije.

Gotovo kad: API test prođe za svaku stavku i stari tok posudbe i dalje radi.

## Faza F1: osnova i prijava (urađeno)

- Tri projekta, tema, `BaseProvider`, `AuthProvider`, modeli.
- Zajednički dijelovi: dijalog potvrde, prikaz greške, oznaka statusa, paginacija, slika sa zamjenom.
- Login u obje aplikacije. Desktop odbija člana, mobilna odbija admina, sa jasnom porukom.
- Desktop meni sa strane, mobilna donja navigacija, logout koji poziva server.
- Android: dozvola za internet i HTTP bez SSL-a i u release buildu.

Gotovo kad: `desktop`/`test` i `mobile`/`test` ulaze, a istekao token vraća na login.

## Faza F2: desktop, knjige i šifarnici (urađeno)

- Knjige: tabela sa slikom, pretraga, filter kategorije i dostupnosti; dodavanje i izmjena sa slikom.
- Primjerci knjige: lista, dodavanje, oznaka „izgubljen“.
- Države, gradovi, kategorije, autori, izdavači: jedan zajednički izgled ekrana. Autor, izdavač i kategorija mogu se dodati i iz forme knjige.

Izmjena knjige prvo učitava detalje (`GET {id}`), jer snimanje bez slike briše postojeću.

## Faza F3: desktop, posudbe (urađeno)

- Zahtjevi: filter po članu, datumu i statusu (na čekanju, odobreni); odobri, odbij uz razlog, označi preuzimanje, otkaži.
- Aktivne posudbe: pretraga i rok, zakašnjele istaknute, označi povrat.
- Istorija: član, knjiga, ishod i raspon datuma; detalji sa tokom statusa (ko, kada, razlog).

## Faza F4: desktop, izvještaji, članovi, vijesti (urađeno)

- Izvještaji: period, četiri kartice, dva grafikona, snimanje oba PDF-a na disk.
- Članovi: pretraga, detalji, aktivacija i deaktivacija.
- Vijesti: lista, dodavanje i izmjena sa slikom, brisanje.

Gotovo kad: svih pet tačaka iz prijave (4.1–4.5) radi od početka do kraja u desktop aplikaciji.

## Faza F5: mobilna, nalog i katalog (urađeno)

- Registracija, zaboravljena lozinka (kod iz maila), profil sa slikom, promjena lozinke.
- Katalog: mreža knjiga, pretraga dok se kuca (sa kratkom pauzom), filter kategorije, autora i dostupnosti.
- Detalji knjige: podaci, primjerci, recenzije (master-details forma).
- Vijesti na početnom ekranu.

## Faza F6: mobilna, posudbe i ostalo (urađeno)

- Zahtjev za posudbu: odabir primjerka, pa ekran za potvrdu.
- Moje posudbe: aktivne, na čekanju, istorija i kartica za rezervacije; otkazivanje zahtjeva i rezervacije.
- Rezervacija kad nema slobodnih primjeraka.
- Recenzije: samo uz završenu posudbu, inače onemogućeno uz objašnjenje.
- Lista želja.
- Notifikacije: brojač, označi pročitano, automatsko osvježavanje svakih 30 sekundi (polling).

Dopune backenda: `GET api/loans?Statuses=Approved&Statuses=Borrowed` za karticu „Aktivne“ i `GET api/wishlist?BookId=` za srce na detaljima knjige.

## Faza F7: mobilna, chatbot (urađeno)

- Lista razgovora sa brojačem `x/5` i `x/20`, novi razgovor, brisanje.
- Ekran razgovora sa brzim prijedlozima „Preporuči knjigu“ i „Provjeri dostupnost“.
- Dugme za slanje je isključeno dok se čeka odgovor.

Ulaz je ikona „Asistent“ u gornjoj traci mobilne aplikacije. Limite (5 razgovora, 20 poruka, 500 znakova) provjerava i server.

## Dodatne funkcionalnosti

Tok knjige kroz biblioteku: ulazak u katalog, preuzimanje na pultu, kazna za kašnjenje. Rade se ovim redom, jer svaka sljedeća koristi prethodnu.

### Faza D1: uvoz knjige po ISBN-u (urađeno)

- Knjiga dobija neobavezan ISBN (10 ili 13 cifara, jedinstven). Pretraga knjiga radi i po ISBN-u.
- `GET api/books/isbn/{isbn}` (samo Admin): server pita Open Library i vraća naslov, autora, izdavača, godinu i korice. Autora i izdavača spaja sa postojećim zapisima po imenu; ako ih nema, vraća samo ime.
- Desktop, forma nove knjige: polje ISBN i dugme „Preuzmi podatke“ popunjavaju formu. Za autora ili izdavača kojeg nema u bazi piše da ga treba dodati dugmetom „+“.
- Greške: ISBN koji već postoji u biblioteci, ISBN koji Open Library ne poznaje, Open Library nedostupan.

### Faza D2: kazne za kašnjenje (urađeno)

- Povrat nakon roka pravi kaznu po danu kašnjenja (`Fines__DailyAmount` u `.env`). Dani se broje po kalendaru: povrat isti dan kad ističe rok nije kašnjenje. Iznos se upisuje u kaznu, pa promjena postavke ne mijenja stare kazne.
- Član sa neplaćenom kaznom ne može poslati novi zahtjev za posudbu; server to provjerava.
- Desktop: lista kazni sa filterom i oznakom „plaćeno“ (plaćanje na pultu, bez online plaćanja), kartica naplaćenih kazni u izvještaju.
- Mobilna: kazne na profilu, a dugme za posudbu je onemogućeno uz objašnjenje.

### Faza D3: preuzimanje QR kodom (urađeno)

- Odobrena posudba dobija kratak kod za preuzimanje; mobilna ga prikazuje kao QR i kao tekst.
- Desktop: polje za kod (ručno ili čitačem barkoda), koje označava preuzimanje. Neplaćena kazna odbija preuzimanje.

## Faza F8: predaja

- Cijeli tok kroz obje aplikacije na čistoj bazi, zatim `flutter build windows --release` i `flutter build apk --release`, APK probati u emulatoru.
- `README.md`, `recommender-dokumentacija.md` (opis chatbota), `.env-tajne.zip`.
- Novi repozitorij i jedan push.

## Odstupanja od skica

| Skica | Plan | Razlog |
|---|---|---|
| Rok posudbe 30 dana i produženje | 14 dana, bez produženja | tako radi server, a prijava ne spominje ni jedno |
| Brzi prijedlog „Library hours“ | izostavljen | sistem nema podatak o radnom vremenu |
| Slika do 5 MB | do 2 MB | ograničenje na serveru |
| Tekst na engleskom | bosanski | poruke sa servera su na bosanskom |
| Nema ekrana za članove, vijesti i šifarnike | dodani | uvod prijave i upute ih traže |
