# Specifikacija: EventGate

## Opis

Decentralizirani sustav za izdavanje, prodaju i preprodaju ulaznica za događaje. Sustav uključuje zajednički ERC-20 token Eventora (EVT) i NFT člansku iskaznicu koja omogućuje pristup predprodaji za pripadajući događaj ili sezonu. Cijena preprodaje ograničena je na najviše 20 % iznad izvorne cijene ulaznice.

## Korisnici i uloge

- **Vlasnik ugovora** — upravlja popisom administratora. Vlasništvo se može držati na multisig novčaniku.
- **Administrator** — upravlja pravilima prodaje i popisom ovlaštenih organizatora. Nema ovlasti upravljati tuđim ulaznicama ni sredstvima.
- **Organizator** — organizator događaja koji je ovlašten u sustavu; izdaje članske iskaznice.
- **Kupac** — kupuje ulaznice u redovnoj prodaji; ograničen je na najviše pet ulaznica za jedan događaj.
- **Član / fan s iskaznicom** — nositelj aktivne članske iskaznice koji može sudjelovati u pripadajućoj predprodaji.
- **Preprodavatelj** — trenutačni vlasnik ulaznice koji je može preprodati najviše jednom i unutar zadanog cjenovnog ograničenja.

Jedna adresa može sudjelovati u više uloga. Identitet kupca za ograničenje od pet ulaznica određuje se adresom novčanika.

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

Početna količina dodjeljuje se primatelju odabranom pri pokretanju ugovora; naknadna izdanja nisu dopuštena.

## Odluke o modulu

### Članska iskaznica NFT

- Organizator izdaje iskaznicu za određenu sezonu ili događaj.
- Jedna adresa može imati najviše jednu aktivnu iskaznicu za istu sezonu ili događaj.
- Iskaznica vrijedi samo za pripadajuću predprodaju, nije prenosiva i može se opozvati ako je izdana greškom ili je zlouporabljena.
- Iskaznica je aktivna za predprodaju ako nije opozvana i vrijedi `validFrom <= sada <= validUntil`.
- Izdavanje nove iskaznice blokira svaka neopozvana i neistekla iskaznica za istu adresu i događaj, uključujući onu koja još nije počela vrijediti.
- Opozvana iskaznica se ne spaljuje, nego se označava kao opozvana.
- NFT ima naziv `Eventora Membership` i oznaku `EVTM`.
- `approve` i `setApprovalForAll` rade standardno po ERC-721, ali svaki prijenos se odbija.
- `tokenURI` vraća JSON generiran na lancu.
- Metapodaci sadrže naziv projekta, događaj, vrstu iskaznice i razdoblje valjanosti.
- Metapodaci ne smiju sadržavati osobne podatke.

### Prodaja i preprodaja ulaznica

- Predprodaja je dostupna samo nositeljima aktivne članske iskaznice za odgovarajući događaj.
- Redovna prodaja dostupna je ostalim kupcima.
- Kupac može kupiti najviše pet ulaznica za jedan događaj kroz predprodaju, redovnu prodaju i kupnju preprodanih ulaznica.
- Sve ulaznice imaju istu cijenu, zadanu pri pokretanju modula. Svaki `eventId` je valjan; nema ograničenja zalihe ni razdoblja prodaje.
- Plaća se točan iznos u ETH. Uplata za predprodaju i redovnu prodaju odmah se prosljeđuje primatelju zadanom pri pokretanju modula.
- Ulaznica se može preprodati samo jednom.
- Preprodaja ima dva koraka: vlasnik ponudi ulaznicu po cijeni, a kupac je kupi. Tek kupnjom se mijenja vlasnik, a uplata ide prodavatelju.
- Ponuda za preprodaju ne može se povući ni promijeniti.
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
- **Kada pada:** organizator nije ovlašten (`Organizer not authorized`), kraj valjanosti nije nakon početka (`Invalid validity period`) ili adresa već ima aktivnu iskaznicu za tu sezonu ili događaj (`Active membership already exists`).

### Opoziv članske iskaznice

- **Tko:** administrator i organizator koji je izdao iskaznicu.
- **Ulazi:** identifikator iskaznice.
- **Što radi:** opoziva iskaznicu izdanu greškom ili zlouporabljenu. Organizator izdavatelj mora i dalje biti ovlašten.
- **Kada pada:** iskaznica ne postoji (`Membership does not exist`), pozivatelj nije ovlašten za opoziv (`Not authorized to revoke`) ili je iskaznica već opozvana (`Membership already revoked`).

### Prijenos članske iskaznice

- **Tko:** nijedan korisnik.
- **Ulazi:** identifikator iskaznice i odredišna adresa.
- **Što radi:** prijenos nije dopušten.
- **Kada pada:** svaki pokušaj prijenosa vraća `Membership not transferable`.

### Kupnja ulaznice u predprodaji

- **Tko:** kupac s aktivnom iskaznicom za odgovarajući događaj.
- **Ulazi:** identifikator događaja, broj ulaznica i uplata u ETH.
- **Što radi:** prodaje ulaznice u predprodaji samo nositelju odgovarajuće aktivne iskaznice te primjenjuje ograničenje od najviše pet ulaznica po kupcu za događaj.
- **Kada pada:** kupac nema odgovarajuću aktivnu iskaznicu (`Membership required for presale`), broj ulaznica je nula (`Quantity must be greater than zero`), kupac bi premašio ograničenje (`Ticket limit exceeded`) ili uplata nije točna (`Incorrect payment amount`).

### Kupnja ulaznice u redovnoj prodaji

- **Tko:** kupac.
- **Ulazi:** identifikator događaja, broj ulaznica i uplata u ETH.
- **Što radi:** prodaje ulaznice u redovnoj prodaji i primjenjuje ograničenje od najviše pet ulaznica po kupcu za događaj, zajedno s kupnjama u predprodaji.
- **Kada pada:** broj ulaznica je nula (`Quantity must be greater than zero`), kupac bi premašio ograničenje (`Ticket limit exceeded`) ili uplata nije točna (`Incorrect payment amount`).

### Preprodaja ulaznice

- **Tko:** trenutačni vlasnik ulaznice.
- **Ulazi:** identifikator ulaznice i cijena preprodaje.
- **Što radi:** nudi ulaznicu na preprodaju po cijeni koja nije veća od dopuštenog postotka njezine izvorne cijene (najviše 120 %) i označava je kao preprodanu. Vlasnik ostaje isti dok je netko ne kupi.
- **Kada pada:** ulaznica ne postoji (`Ticket does not exist`), pozivatelj nije vlasnik (`Only ticket owner can resell`, a za administratora `Administrator cannot manage tickets or funds`), ulaznica je već preprodana (`Ticket can only be resold once`) ili je cijena viša od dopuštene (`Resale price exceeds limit`).

### Kupnja preprodane ulaznice

- **Tko:** kupac.
- **Ulazi:** identifikator ulaznice i uplata u ETH.
- **Što radi:** prenosi ponuđenu ulaznicu na kupca i prosljeđuje uplatu prodavatelju. Kupnja se broji u ograničenje od pet ulaznica; prodavatelju se prodajom to mjesto ne oslobađa. Novi vlasnik ne može ponovno preprodati ulaznicu.
- **Kada pada:** ulaznica ne postoji (`Ticket does not exist`), nije ponuđena na preprodaju (`Ticket not for sale`), kupac bi premašio ograničenje (`Ticket limit exceeded`) ili uplata nije točna (`Incorrect payment amount`).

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
| Postaviti pravilo cijene preprodaje | Ne | Da | Ne | Ne |
| Ovlastiti ili ukloniti organizatora | Ne | Da | Ne | Ne |
| Izdati člansku iskaznicu | Ne | Ne | Da | Ne |
| Opozvati člansku iskaznicu | Ne | Da | Da, samo vlastitu izdanju | Ne |
| Kupiti u predprodaji | Ne | Ne | Ne | Da, uz odgovarajuću aktivnu iskaznicu |
| Kupiti u redovnoj prodaji | Ne | Ne | Ne | Da |
| Preprodati ulaznicu | Ne | Ne | Ne | Da, samo vlasnik i samo jednom |
| Kupiti preprodanu ulaznicu | Ne | Ne | Ne | Da |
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
- Za ponudu preprodaje: cijena i je li ponuda aktivna.
- Evidencija kupljenog broja ulaznica po kupcu i događaju radi ograničenja od pet ulaznica kroz predprodaju, redovnu prodaju i kupnju preprodanih ulaznica.
- Cijena ulaznice i adresa primatelja uplata.

Identifikatori događaja i sezone koriste `uint256 eventId`, cijene i iznosi koriste `uint256`, a valjanost `uint64` vremenske oznake.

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
- **Zadano:** kupac je dosegnuo ograničenje od pet ulaznica za događaj zbrojeno kroz predprodaju, redovnu prodaju i kupnju preprodanih ulaznica.
- **Kada:** pokuša kupiti dodatnu ulaznicu na bilo koji od tih načina.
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

### K18 — Opoziv članske iskaznice
- **Zadano:** administrator ili organizator želi opozvati člansku iskaznicu.
- **Kada:** ovlašteni administrator ili organizator koji je izdao iskaznicu opozove iskaznicu izdanu greškom ili zlouporabom.
- **Tada:** iskaznica postaje neaktivna i ista adresa može dobiti novu iskaznicu za isti `eventId` tek nakon opoziva.

### K19 — Kupnja preprodane ulaznice
- **Zadano:** ulaznica je ponuđena na preprodaju, a kupac nije dosegnuo ograničenje.
- **Kada:** plati točnu cijenu preprodaje.
- **Tada:** postaje vlasnik ulaznice, a uplata se prosljeđuje prodavatelju.

### K20 — Kupnja ulaznice koja nije ponuđena
- **Zadano:** ulaznica nije ponuđena na preprodaju ili je ponuda već iskorištena.
- **Kada:** kupac je pokuša kupiti.
- **Tada:** transakcija se odbija s točnom porukom `Ticket not for sale`.

## Izvan opsega

- Naknadno izdavanje EVT-a i prijenos EVT-a između adresa.
- Vraćanje tokena ili iskaznice zbog izgubljenog korisničkog ključa.
- Pohrana osobnih podataka u metapodacima članske iskaznice.
- Administratorsko upravljanje tuđim ulaznicama ili sredstvima.
- Funkcionalnosti koje nisu navedene u ovoj specifikaciji.

## Odgovorena i otvorena pitanja

### Odgovorene odluke

- Početnih 1.000.000 EVT dodjeljuje se primatelju odabranom pri pokretanju ugovora. Naknadna izdanja nisu dopuštena.
- `approve` ostaje dio ERC-20 sučelja radi standardne kompatibilnosti, ali ne dopušta prijenos; `transfer` i `transferFrom` vraćaju `Token not transferable`. Spaljivanje tuđih tokena nije podržano.
- Člansku iskaznicu mogu opozvati administrator i organizator koji ju je izdao. Nakon opoziva može se izdati nova iskaznica za istu adresu i isti `eventId` ako prethodna iskaznica nije aktivna.
- Kupac se za ograničenje od pet ulaznica identificira adresom novčanika. Identitet kupca nije povezan s identifikatorom iskaznice.
- Ograničenje od pet ulaznica zbraja kupnje u predprodaji, redovnoj prodaji i kupnje preprodanih ulaznica za istu adresu i događaj.
- Nositelj aktivne članske iskaznice može kupovati ulaznice i u redovnoj prodaji.
- Maksimalna cijena preprodaje zadano je 120 %. Administrator može mijenjati pravilo, ali najveća dopuštena vrijednost ostaje 120 %.
- Izvorna cijena i cijena preprodaje predstavljaju se kao `uint256` u wei jedinicama. Granica se izračunava množenjem izvorne cijene cijelim postotkom i dijeljenjem sa 100.
- Članska iskaznica predstavlja se ERC-721 NFT-om s `uint256` identifikatorom. Ulaznica se predstavlja identifikatorom `uint256` i podacima o događaju, izvornoj cijeni, trenutačnom vlasniku i statusu preprodaje.
- Događaj ili sezona određeni su `uint256 eventId`. Valjanost iskaznice određena je `uint64 validFrom` i `uint64 validUntil` Unix vremenskim oznakama.

- Svaki `eventId` je valjan. Sve ulaznice imaju istu cijenu zadanu pri pokretanju modula; nema ograničenja zalihe ni razdoblja prodaje.
- Plaća se točan iznos u ETH. Prihod od prodaje odmah se prosljeđuje primatelju zadanom pri pokretanju modula, a uplata za preprodanu ulaznicu prodavatelju.

### Još otvorena pitanja

Trenutačno nema otvorenih pitanja o modulu.

## Sljedivost

| Funkcija | Kriteriji |
|---|---|
| Inicijalizacija ugovora / početno izdavanje EVT-a | K1 |
| `addAdmin(address)` | K5 |
| `removeAdmin(address)` | K5, K6 |
| `setMaxResalePercentage(uint256)` | K7, K13 |
| `authorizeOrganizer(address)` | K7 |
| `removeOrganizer(address)` | K7 |
| `issueMembership(address, uint256, string, string, string, uint64, uint64)` | K8, K9, K10 |
| `revokeMembership(uint256)` | K18 |
| `safeTransferFrom(address, address, uint256, bytes)` | K16 |
| `safeTransferFrom(address, address, uint256)` | K16 |
| `transferFrom(address, address, uint256)` | K16 |
| `buyPresaleTickets(uint256, uint256)` | K11, K12 |
| `buyTickets(uint256, uint256)` | K12 |
| `resellTicket(uint256, uint256)` | K13, K14, K15, K17 |
| `buyResaleTicket(uint256)` | K12, K19, K20 |
| `transfer(address, uint256)` | K2 |
| `transferFrom(address, address, uint256)` | K2 |
| `burn(uint256)` | K3, K4 |
| Upravljanje tuđom ulaznicom ili sredstvima administratora | K17 |

### Kriteriji i testovi

Imena testova navedena su točno kako su zapisana u kodu. Kriteriji K1–K7 provjeravaju se u `test/EventGate.ts`, a K8–K20 u `test/EventgateModul.ts`.

| Kriterij | Test |
|---|---|
| K1 | `K1: izda se tocno 1.000.000 EVT s 18 decimala primatelju, bez funkcije za naknadno izdavanje` |
| K2 | `K2: transfer se odbija` |
| K2 | `K2: transferFrom se odbija i uz prethodni approve` |
| K3 | `K3: spaljivanje vlastitih tokena smanjuje stanje i ukupnu kolicinu` |
| K4 | `K4: spaljivanje iznad vlastitog stanja se odbija` |
| K5 | `K5: racun koji nije vlasnik ne moze dodati administratora` |
| K5 | `K5: racun koji nije vlasnik ne moze ukloniti administratora` |
| K6 | `K6: administrator ne moze ukloniti vlasnika` |
| K7 | `K7: racun koji nije administrator ne moze promijeniti pravilo cijene preprodaje` |
| K7 | `K7: racun koji nije administrator ne moze mijenjati popis organizatora` |
| K8 | `K8: ovlasteni organizator izda iskaznicu s metapodacima bez osobnih podataka` |
| K9 | `K9: neovlasteni racun ne moze izdati iskaznicu` |
| K10 | `K10: druga aktivna iskaznica za istu adresu i dogadaj se odbija` |
| K11 | `K11: kupac bez iskaznice ne moze kupiti u predprodaji` |
| K11 | `K11: kupac s aktivnom iskaznicom moze kupiti u predprodaji` |
| K12 | `K12: sesta ulaznica se odbija u predprodaji i u redovnoj prodaji` |
| K12 | `K12: sesta ulaznica se odbija i pri kupnji preprodane` |
| K13 | `K13: preprodaja iznad 120 % se odbija, tocno 120 % prolazi` |
| K14 | `K14: preprodanu ulaznicu novi vlasnik ne moze ponovno preprodati` |
| K15 | `K15: racun koji nije vlasnik ulaznice ne moze je preprodati` |
| K16 | `K16: iskaznica se ne moze prenijeti nijednom funkcijom prijenosa` |
| K17 | `K17: administrator ne moze preprodati tudu ulaznicu` |
| K18 | `K18: organizator izdavatelj opozove iskaznicu i tek tada moze izdati novu` |
| K18 | `K18: administrator moze opozvati iskaznicu, a neovlasteni racun ne moze` |
| K19 | `K19: kupnja preprodane ulaznice mijenja vlasnika i placa prodavatelja` |
| K20 | `K20: ulaznica koja nije ponudena ne moze se kupiti` |
| K20 | `K20: iskoristena ponuda ne moze se ponovno kupiti` |
