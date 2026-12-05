# Specifikacija: Sustav za izdavanje i prodaju ulaznica

## Opis

Decentralizirani sustav za izdavanje, prodaju i preprodaju ulaznica za događaje. Sustav uključuje zajednički ERC-20 token Eventora (EVT) i NFT člansku iskaznicu koja omogućuje pristup predprodaji za pripadajući događaj ili sezonu. Cijena preprodaje ograničena je na najviše 20 % iznad izvorne cijene ulaznice.

## Korisnici i uloge

- **Vlasnik ugovora** — upravlja popisom administratora. Vlasništvo se može držati na multisig novčaniku.
- **Administrator** — upravlja pravilima prodaje i popisom ovlaštenih organizatora. Nema ovlasti upravljati tuđim ulaznicama ni sredstvima.
- **Organizator** — organizator događaja koji je ovlašten u sustavu; izdaje članske iskaznice.
- **Kupac** — kupuje ulaznice u redovnoj prodaji; ograničen je na najviše pet ulaznica za jedan događaj.
- **Član / fan s iskaznicom** — nositelj aktivne članske iskaznice koji može sudjelovati u pripadajućoj predprodaji.
- **Preprodavatelj** — trenutačni vlasnik ulaznice koji je može preprodati najviše jednom i unutar zadanog cjenovnog ograničenja.

Jedna adresa može sudjelovati u više uloga. Identitet kupca za ograničenje od pet ulaznica treba razriješiti prema otvorenom pitanju.

## Odluke o tokenu

| Odluka | Specifikacija |
|---|---|
| Naziv, oznaka, decimale | Eventora (EVT), 18 decimala |
| Početno izdavanje | Ugovor pri pokretanju izda 1.000.000 EVT. Nakon pokretanja izdavanje više nije moguće. |
| Ukupna količina | Najviše 1.000.000 EVT; naknadno povećanje nije dopušteno. |
| Prenosivost | Tokeni se ne mogu prenositi između članova; zabranjeni su `transfer` i `transferFrom`. |
| Spaljivanje | Nositelj može dobrovoljno spaliti vlastite tokene. Administrator ne može spaliti tuđe tokene bez odobrenja nositelja. |
| Administratori | Vlasnik ugovora dodaje i uklanja administratore. Administrator ne može ukloniti vlasnika. |
| Gubitak ključa | Korisnički tokeni se u pravilu ne vraćaju. Ugovor može nastaviti raditi ako se izgubi ključ vlasnika, ali upravljačke funkcije mogu postati nedostupne; vlasništvo se zato može držati na multisig novčaniku. |

Adresa na koju se dodjeljuje početna količina nije određena.

## Odluke o modulu

### Članska iskaznica NFT

- Organizator izdaje iskaznicu za određenu sezonu ili događaj.
- Jedna adresa može imati najviše jednu aktivnu iskaznicu za istu sezonu ili događaj.
- Iskaznica vrijedi samo za pripadajuću predprodaju, nije prenosiva i može se opozvati ako je izdana greškom ili je zlouporabljena.
- Metapodaci sadrže naziv projekta, događaj, vrstu iskaznice i razdoblje valjanosti.
- Metapodaci ne smiju sadržavati osobne podatke.

### Prodaja i preprodaja ulaznica

- Predprodaja je dostupna samo nositeljima aktivne članske iskaznice za odgovarajući događaj.
- Redovna prodaja dostupna je ostalim kupcima.
- Kupac može kupiti najviše pet ulaznica za jedan događaj kroz predprodaju i redovnu prodaju.
- Ulaznica se može preprodati samo jednom.
- Najviša cijena preprodaje je 120 % izvorne cijene ulaznice.
- Administrator postavlja pravilo ograničenja cijene preprodaje i upravlja popisom ovlaštenih organizatora.

## Funkcije

Poruke grešaka u ovoj specifikaciji su točni tekstovi zahtijevani za odbijene radnje; pišu se bez dijakritičkih znakova. Ulazi i pojedinosti koji još nisu dogovoreni navedeni su u odjeljku **Otvorena pitanja**.

### Početno izdavanje EVT-a

- **Tko:** ugovor pri pokretanju, u sklopu procesa pod kontrolom administratora.
- **Ulazi:** unaprijed određena količina od 1.000.000 EVT; adresa primatelja nije određena.
- **Što radi:** izdaje početnu količinu jednom i uspostavlja granicu ukupne količine.
- **Kada pada:** nije definirana naknadna funkcija izdavanja; adresa primatelja i pravila njezine provjere otvoreno su pitanje.

### Upravljanje administratorima

- **Tko:** vlasnik ugovora.
- **Ulazi:** adresa administratora za dodavanje ili uklanjanje.
- **Što radi:** dodaje ili uklanja administratorske ovlasti; ne može ukloniti vlasnika.
- **Kada pada:** pozivatelj nije vlasnik (`Caller is not the owner`) ili se pokušava ukloniti vlasnik (`Owner cannot be removed`).

### Upravljanje pravilima i organizatorima

- **Tko:** administrator.
- **Ulazi:** pravilo maksimalne cijene preprodaje i adresa organizatora za ovlašćivanje ili uklanjanje ovlaštenja.
- **Što radi:** postavlja pravilo cijene preprodaje i upravlja popisom organizatora ovlaštenih u sustavu.
- **Kada pada:** pozivatelj nije administrator (`Caller is not an administrator`).

### Izdavanje članske iskaznice

- **Tko:** ovlašteni organizator.
- **Ulazi:** adresa nositelja, identifikator događaja ili sezone, naziv projekta, događaj, vrsta iskaznice i razdoblje valjanosti.
- **Što radi:** izdaje neprenosivu iskaznicu koja omogućuje pristup predprodaji za pripadajući događaj ili sezonu.
- **Kada pada:** organizator nije ovlašten (`Organizer not authorized`) ili adresa već ima aktivnu iskaznicu za tu sezonu ili događaj (`Active membership already exists`).

### Opoziv članske iskaznice

- **Tko:** nije određeno.
- **Ulazi:** identifikator iskaznice ili kombinacija adrese i događaja/sezone.
- **Što radi:** opoziva iskaznicu izdanu greškom ili zlouporabljenu.
- **Kada pada:** ovlaštena uloga za opoziv i poruka za slučaj nepostojeće ili već opozvane iskaznice nisu određene.

### Prijenos članske iskaznice

- **Tko:** nijedan korisnik.
- **Ulazi:** identifikator iskaznice i odredišna adresa.
- **Što radi:** prijenos nije dopušten.
- **Kada pada:** svaki pokušaj prijenosa vraća `Membership not transferable`.

### Kupnja ulaznice u predprodaji

- **Tko:** kupac s aktivnom iskaznicom za odgovarajući događaj.
- **Ulazi:** identifikator događaja i broj ulaznica; ostali ulazi ovise o načinu plaćanja i modelu ulaznice.
- **Što radi:** prodaje ulaznice u predprodaji samo nositelju odgovarajuće aktivne iskaznice te primjenjuje ograničenje od najviše pet ulaznica po kupcu za događaj.
- **Kada pada:** kupac nema odgovarajuću aktivnu iskaznicu (`Membership required for presale`) ili bi premašio ograničenje (`Ticket limit exceeded`).

### Kupnja ulaznice u redovnoj prodaji

- **Tko:** kupac.
- **Ulazi:** identifikator događaja i broj ulaznica; ostali ulazi ovise o načinu plaćanja i modelu ulaznice.
- **Što radi:** prodaje ulaznice u redovnoj prodaji i primjenjuje ograničenje od najviše pet ulaznica po kupcu za događaj, zajedno s kupnjama u predprodaji.
- **Kada pada:** kupac bi premašio ograničenje (`Ticket limit exceeded`).

### Preprodaja ulaznice

- **Tko:** trenutačni vlasnik ulaznice.
- **Ulazi:** identifikator ulaznice i cijena preprodaje.
- **Što radi:** dopušta jednu preprodaju ulaznice po cijeni koja nije veća od 120 % njezine izvorne cijene.
- **Kada pada:** pozivatelj nije vlasnik (`Only ticket owner can resell`), ulaznica je već preprodana (`Ticket can only be resold once`) ili je cijena viša od dopuštene (`Resale price exceeds limit`).

### Prijenos ili spaljivanje EVT-a

- **Tko:** prijenos nije dopušten; vlastite tokene može spaliti njihov nositelj.
- **Ulazi:** za prijenos odredišna adresa i iznos; za spaljivanje iznos.
- **Što radi:** odbija `transfer` i `transferFrom`; spaljivanjem se smanjuje stanje nositelja i ukupna količina.
- **Kada pada:** svaki pokušaj prijenosa vraća `Token not transferable`; spaljivanje iznad vlastitog stanja vraća `Insufficient token balance`.

## Matrica ovlasti

| Radnja | Vlasnik ugovora | Administrator | Ovlašteni organizator | Kupac / nositelj |
|---|---:|---:|---:|---:|
| Dodati ili ukloniti administratora | Da | Ne | Ne | Ne |
| Ukloniti vlasnika | Ne | Ne | Ne | Ne |
| Postaviti pravilo cijene preprodaje | Nije određeno | Da | Ne | Ne |
| Ovlastiti ili ukloniti organizatora | Nije određeno | Da | Ne | Ne |
| Izdati člansku iskaznicu | Ne | Ne | Da | Ne |
| Opozvati člansku iskaznicu | Nije određeno | Nije određeno | Nije određeno | Ne |
| Kupiti u predprodaji | Ne | Ne | Ne | Da, uz odgovarajuću aktivnu iskaznicu |
| Kupiti u redovnoj prodaji | Ne | Ne | Ne | Da |
| Preprodati ulaznicu | Ne | Ne | Ne | Da, samo vlasnik i samo jednom |
| Spaliti vlastiti EVT | Ne | Ne | Ne | Da, ako je nositelj |
| Prenijeti EVT drugoj adresi | Ne | Ne | Ne | Ne |
| Upravljati tuđim ulaznicama ili sredstvima | Ne | Ne | Ne | Ne |

## Model podataka na lancu

Podaci potrebni za provedbu navedenih pravila:

- ERC-20 naziv, oznaka, decimale, stanje adresa i ukupna količina.
- Vlasnik ugovora i administratorske ovlasti.
- Popis ovlaštenih organizatora i pravilo maksimalne cijene preprodaje.
- Za člansku iskaznicu: adresa nositelja, identifikator sezone/događaja, vrsta iskaznice, razdoblje valjanosti i stanje (aktivna/opozvana).
- Za ulaznicu: događaj, izvorna cijena, trenutačni vlasnik i je li već preprodana.
- Evidencija kupljenog broja ulaznica po kupcu i događaju radi ograničenja od pet ulaznica kroz predprodaju i redovnu prodaju.

Točan format identifikatora, cijena, plaćanja i ulaznice nije određen.

## Što se NE sprema na blockchain

- Osobni podaci ne uključuju se u metapodatke članske iskaznice.
- Nisu određene druge kategorije podataka koje se pohranjuju izvan lanca.

## Kriteriji prihvaćanja

### K1 — Početna količina i ograničenje izdavanja
- **Zadano:** ugovor se pokreće.
- **Kada:** početno izdavanje završi.
- **Tada:** ukupno se izda točno 1.000.000 EVT uz 18 decimala, a naknadno izdavanje nije moguće.

### K2 — Neprenosivost EVT-a
- **Zadano:** adresa posjeduje EVT.
- **Kada:** pozove `transfer` ili se njezini tokeni pokušaju prenijeti putem `transferFrom`.
- **Tada:** transakcija se odbija s točnom porukom `Token not transferable`.

### K3 — Spaljivanje vlastitih EVT-a
- **Zadano:** nositelj ima dovoljno EVT-a.
- **Kada:** dobrovoljno spali dio svojih tokena.
- **Tada:** njegovo stanje i ukupna količina smanje se za spaljeni iznos.

### K4 — Spaljivanje iznad vlastitog stanja
- **Zadano:** nositelj nema dovoljno EVT-a za traženo spaljivanje.
- **Kada:** pokuša spaliti iznos veći od vlastitog stanja.
- **Tada:** transakcija se odbija s točnom porukom `Insufficient token balance`.

### K5 — Upravljanje administratorima
- **Zadano:** pozivatelj nije vlasnik ugovora.
- **Kada:** pokuša dodati ili ukloniti administratora.
- **Tada:** transakcija se odbija s točnom porukom `Caller is not the owner`.

### K6 — Zaštita vlasnika
- **Zadano:** adresa je vlasnik ugovora.
- **Kada:** administrator pokuša ukloniti vlasnika.
- **Tada:** transakcija se odbija s točnom porukom `Owner cannot be removed`.

### K7 — Upravljanje pravilima i organizatorima
- **Zadano:** pozivatelj nije administrator.
- **Kada:** pokuša promijeniti pravilo cijene preprodaje ili popis ovlaštenih organizatora.
- **Tada:** transakcija se odbija s točnom porukom `Caller is not an administrator`.

### K8 — Izdavanje članske iskaznice ovlaštenom organizatoru
- **Zadano:** organizator je ovlašten, a adresa nema aktivnu iskaznicu za taj događaj ili sezonu.
- **Kada:** organizator izda iskaznicu.
- **Tada:** iskaznica se izda kao neprenosiva i sadrži naziv projekta, događaj, vrstu iskaznice i razdoblje valjanosti, bez osobnih podataka.

### K9 — Odbijanje neovlaštenog izdavanja iskaznice
- **Zadano:** pozivatelj nije ovlašteni organizator.
- **Kada:** pokuša izdati člansku iskaznicu.
- **Tada:** transakcija se odbija s točnom porukom `Organizer not authorized`.

### K10 — Jedna aktivna iskaznica po adresi i događaju/sezoni
- **Zadano:** adresa već ima aktivnu iskaznicu za isti događaj ili sezonu.
- **Kada:** organizator pokuša izdati još jednu aktivnu iskaznicu.
- **Tada:** transakcija se odbija s točnom porukom `Active membership already exists`.

### K11 — Predprodaja samo za nositelje iskaznice
- **Zadano:** kupac nema aktivnu iskaznicu za događaj.
- **Kada:** pokuša kupiti ulaznicu u predprodaji.
- **Tada:** transakcija se odbija s točnom porukom `Membership required for presale`.

### K12 — Ograničenje broja kupljenih ulaznica
- **Zadano:** kupac je dosegnuo ograničenje od pet ulaznica za događaj zbrojeno kroz predprodaju i redovnu prodaju.
- **Kada:** pokuša kupiti dodatnu ulaznicu u jednoj od tih faza.
- **Tada:** transakcija se odbija s točnom porukom `Ticket limit exceeded`.

### K13 — Gornja cijena preprodaje
- **Zadano:** izvorna cijena ulaznice poznata je.
- **Kada:** vlasnik pokuša preprodati ulaznicu po cijeni većoj od 120 % izvorne cijene.
- **Tada:** transakcija se odbija s točnom porukom `Resale price exceeds limit`.

### K14 — Samo jedna preprodaja po ulaznici
- **Zadano:** ulaznica je već jednom preprodana.
- **Kada:** trenutačni vlasnik pokuša ponovno preprodati istu ulaznicu.
- **Tada:** transakcija se odbija s točnom porukom `Ticket can only be resold once`.

### K15 — Samo vlasnik može preprodati ulaznicu
- **Zadano:** pozivatelj nije trenutačni vlasnik ulaznice.
- **Kada:** pokuša preprodati ulaznicu.
- **Tada:** transakcija se odbija s točnom porukom `Only ticket owner can resell`.

### K16 — Neprenosivost članske iskaznice
- **Zadano:** adresa posjeduje člansku iskaznicu.
- **Kada:** pokuša prenijeti iskaznicu drugoj adresi.
- **Tada:** transakcija se odbija s točnom porukom `Membership not transferable`.

### K17 — Ograničene ovlasti administratora
- **Zadano:** administrator nije vlasnik ulaznice niti ovlašten za upravljanje sredstvima.
- **Kada:** pokuša upravljati tuđom ulaznicom ili sredstvima.
- **Tada:** transakcija se odbija s točnom porukom `Administrator cannot manage tickets or funds`.

## Izvan opsega

- Naknadno izdavanje EVT-a i prijenos EVT-a između adresa.
- Vraćanje tokena ili iskaznice zbog izgubljenog korisničkog ključa.
- Pohrana osobnih podataka u metapodacima članske iskaznice.
- Administratorsko upravljanje tuđim ulaznicama ili sredstvima.
- Funkcionalnosti koje nisu navedene u ovoj specifikaciji.

## Otvorena pitanja

1. Koja adresa prima početnih 1.000.000 EVT i kako se početna količina raspodjeljuje?
2. Jesu li `approve` i spaljivanje tuđih tokena uz odobrenje podržani, s obzirom na ograničenje `transferFrom`?
3. Tko smije opozvati člansku iskaznicu? Može li se nakon opoziva izdati nova iskaznica za istu adresu i događaj/sezonu?
4. Kako se definira „osoba” za ograničenje od pet ulaznica ako kupac koristi više adresa ili iskaznicu: adresa novčanika, identifikator iskaznice ili drugo?
5. Primjenjuje li se ograničenje od pet ulaznica i na kupnje u preprodaji?
6. Mogu li nositelji članske iskaznice kupovati i u redovnoj prodaji?
7. Je li ograničenje od 20 % fiksno ili ga administrator može mijenjati? Ako je promjenjivo, koja je najveća dopuštena vrijednost?
8. U kojoj valuti/jedinici se zadaju izvorna cijena i cijena preprodaje te kako se zaokružuje izračun od 20 %?
9. Kako se određuju događaji, cijena i količina ulaznica, razdoblja predprodaje/redovne prodaje te način plaćanja?
10. U kojem se obliku ulaznica predstavlja na lancu i kako se određuju njeni metapodaci?
11. Koje su točne granice valjanosti iskaznice i koji identifikatori određuju istu sezonu ili događaj?

## Sljedivost

Popunjava se u etapi 3.
