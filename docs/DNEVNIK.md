# AI dnevnik

## T1 — Postavljanje projekta (18.11.2026.)
- Cilj termina: Napraviti 1. etapu tj. postaviti što nije postavljeno na predavanju.
- Niša: Decentralizirani sustav za izdavanje ulaznica za događaje i njihovu prodaju i preprodaju. Sustav je za sve koji žele sigurnost i autentičnost te regulaciju preprodaje postavljajući najvišu cijenu preprodaje.
- Modul: Članska iskaznica (NFT)
- Tri odbijena prijedloga: 1. Ubacivanje prijave problema u sustav jer to zahtijeva ekstra funkcionalnosti i dosta logike za koju sumnjam da ću imati vremena, a i smatram da nije potrebna za opseg studentskog projekta; 2. Da organizator može tijekom procesa prodaje ulaznica povlačiti novac uz objašnjenje da možda neće moći platiti dvoranu - odbijeno jer smatram da organizator mora imati novce za događaj, a onda se nakon njegovog održavanja pokriva njime; 3. Veće ovlasti osoblju na ulazu - nepotrebno, njihova funkcionalnost je da samo provjere valjanost ulaznice na ulazu.
- Što sam dodao u AGENTS.md: Dodan naziv projekta, zajednica i opis projekta te greške koje je AI radio u projektu.
- Provjera: Provjerila sam je li AI sve dobro upisao te imam li spremne najbitnije stavke projekta prije nego krenem na 2. etapu.
- Commit: Commitana niša, modul i tri odbijena prijedloga.

- ### Prva transakcija
- Moja adresa: 0xe2b7029FaE479D7a479663FDAF28bf6d7d9Ee4E6
- Hash: 0x6426f542c1bb4c15dbb275ad4f9a1486c52817ecfc2e49ee81988ea860b1e07e
- Broj blokova: 12164017
- Nonce: 0
- Gas used: 204,600 (65.77%)
- Gas price: 1.500000015 Gwei (0.000000001500000015 ETH)
- Gas fees: Base: 0.000000015 Gwei |Max: 1.500000021 Gwei |Max Priority: 1.5 Gwei
- Transaction fee: 0.000306900003069 ETH
- Gas used x Gas Price: 306.900003069 (0.000306900003069 ETH) - jednako je naknadi

- ## 1. 18.11. Odabir niše i modula
- **Tražila sam:** prijedloge za nišu i funkcionalnosti
- **AI je vratio:** među ostalim prijavu problema, povlačenje novca tijekom prodaje i veće ovlasti osoblju na ulazu
- **Provjerila i ispravila:** Tri gore navedena sam prijedloga odbila, prihvatila sam prijedlog za administratora s ograničenim ovlastima.
- **Naučila sam:** AI predlaže više nego što stane u opseg projekta te nije uvijek precizan i previše generalizira.

## T2 — Specifikacija (5.12.2026.)

- ### Tablica odluka
| Nalaz | Odluka (prihvaćeno / odbijeno) | Obrazloženje |
| ------------- | ------------- | ------------- |
| Fiksnih 20 % ili administrator može mijenjati | Djelomično prihvaćeno | Administrator može mijenjati pravilo, ali najviše do 120 % izvorne cijene. Veća vrijednost vraća Resale percentage exceeds limit. Donja granica pravila nije određena. |
| K6 je logički pogrešno formuliran | Prihvaćeno | Svaki pokušaj uklanjanja vlasnika vraća Owner cannot be removed. |
| Kupnja ulaznice poslije završetka događaja ili pretprodaje | Odbijeno | Članovi koji imaju člansku iskaznicu mogu sudjelovati i u običnoj prodaji. |
| Ograničenje preprodaje ne ograničava donju cijenu | Odbijeno | Ograničena je samo najviša cijena. Vlasnik može ponuditi ulaznicu po bilo kojoj nižoj cijeni, uključujući nulu. |
| Ograničenje od pet ulaznica djelomično je dvosmisleno | Odbijeno | Limit od pet ulaznica odnos se na jedan događaj, bilo da je su ulaznice kupljene u preprodaji ili redovnoj prodaji. |
| Prazni i višestruki događaji | Djelomično prihvaćeno | Svaki eventId je valjan, bez provjere postojanja, prodajne faze i kapaciteta. Kupnja nula ulaznica vraća Quantity must be greater than zero, a više od pet Ticket limit exceeded. |
| Istodobne kupnje mogu zaobići limit od pet | Djelomično prihvaćeno | Limit od pet ulaznica po događaju vrijedi po adresi novčanika. Identitet kupca se ne provjerava, pa korištenje više adresa nije spriječeno. |
| Opozvana iskaznica nema definirano ponašanje | Prihvaćeno | Iskaznicu opoziva administrator ili organizator koji ju je izdao. Ponovljeni opoziv vraća Membership already revoked, a opoziv nepostojeće Membership does not exist. Nakon opoziva može se izdati nova. |
| Valjanost iskaznice nema precizne granice | Prihvaćeno | Ako je trenutni Unix timestamp strogo izvan [validFrom, validUntil], kupnja predprodaje vraća Membership required for presale; granice se uključuju ako je vriijednost validFrom <= now <= validUntil. |
| Kupnja ulaznice poslije završetka događaja ili pretprodaje | Odbijeno | Članovi sa članskom iskaznicom moći će kupiti ulaznice i u redovnoj prodaji. |
| Preprodaja iste ulaznice kroz više adresa | Prihvaćeno | Samo adresa iz polja currentOwner može pozvati preprodaju; sve ostale adrese vraća se Only ticket owner can resell, a prijenos se evidentira tek nakon uspješne preprodaje. |
| Administrator može zamijeniti pravilo cijene radi tržišne zloupotrebe | Djelomično prihvaćeno | Pravilo nikada ne može prijeći 120 %. Učestalost izmjena nije ograničena. Poziv računa koji nije administrator vraća Caller is not an administrator. |
| Neovlaštena igra članstvom i pozivima za opoziv | Djelomično prihvaćeno | Opoziv smiju pozvati samo administrator i organizator izdavatelj; ostali dobivaju Not authorized to revoke. Razlog opoziva se ne unosi. |
| Odobrenja za NFT mogu zaobići zabranu prijenosa | Djelomično prihvaćeno | approve i setApprovalForAll rade standardno, ali transferFrom i safeTransferFrom uvijek vraćaju Membership not transferable, pa odobrenje ne omogućuje prijenos. |
| Početna adresa nije određena | Prihvaćeno |  Pri deploymentu se adresa primatelja mora navesti kao nepromjenjiv konstruktor-parametar i mora imati balans točno 1000000 * 10^18, dok sve ostale adrese imaju nula. |
| „Bez osobnih podataka” nije tehnički provjerljiv kriterij | Djelomično prihvaćeno | Metapodaci sadrže samo naziv projekta, događaj, vrstu iskaznice i razdoblje valjanosti. Ugovor ne provjerava sadržaj tih polja, pa je za to odgovoran organizator. |
| Valuta i zaokruživanje izračuna nisu određeni | Prihvaćeno |  Cijene se izražavaju u 18-decimalnim najmanjim jedinicama te se najveća dopuštena cijena izračunava kao originalPrice * 120 / 100 na cjelobrojnoj osnovi. Za razlomak prema dolje se primjenjuje samo precizno utvrđeno pravilo zaokruživanja. |
| „Zlouporabljena” iskaznica nije mjerljiv uvjet | Odbijeno | Razlog opoziva procjenjuje administrator ili organizator izdavatelj; ugovor ne vodi popis razloga. |

## 2. 5.12. Pregled specifikacije
- **Tražila sam:** da AI pronađe rupe u specifikaciji
- **AI je vratio:** popis nalaza te dao prijedloge što bi bilo dobro, a što ne
- **Provjerila i ispravila:** Dio prijedloga sam prihvatila, dio djelomično prihvatila, a dio odbila jer sam smatrala ili da su prekompleksni za opseg projekta ili ne ono što želim u svom projektu.
- **Naučila sam:** Svaki nalaz treba procijeniti, a ne automatski prihvatiti jer ne moraju svi prijedlozi odgovarati onome što radimo, a mogu i dodatno zakomplicirati situaciju.

## T3 - Sučelje i token (7.12.2026.)

U 1. dijelu etape 3 tražila sam AI da napravi sučelje po predlošku zadanom u dokumentu. AI je postavio nekoliko otvorenih pitanja na koja sam dala odgovor (Točne potpise funkcija i događaja, Tipovi identifikatora, cijena i razdoblja, Otvorene uloge i pravila) te je prema mojim odgovorima napravio kod za sučelje. Kompajliranje u Remix-u je prošlo bez poteškoća. Pregledala sam kod da potvrdim da je sve onako kako sam rekla AI-ju da napravi. Nakon toga sam popunila tablicu sljedivosti u SPEC.md daototeci povezujući funkcije koje su dodane u ugovor sa zadanim kriterijima. 

| Kriterij | Što sam kliknula | Očekivano | Dobiveno (poruka iz konzole) |
| ------------- | ------------- | ------------- | ------------- |
| K2 | Na transferu s glavnom računa pokušala prebaviti 1 EVT na drugi račun. | Pada: "Token not transferable." | Pada: "Token not transferable." |
| K3 | S glavnog računa sam prvo pozvala balanceOf i totalSupply računa primatelja, nakon toga sam obavila transakciju s funkcijom burn | Molekularni iznos manji za 1000000000000000000. | Molekularni iznos manji za 1000000000000000000. |
| K5 | Odabrala sam drugi račun i u addAdmin dodala drugu adresu. | Pada: "Caller is not the owner." | Pada: "Caller is not the owner." |

## 3. 7.12. Sučelje ugovora
- **Tražila sam:** Sučelje po predlošku
- **AI je vratio:** Prvo pitanja o potpisima funkcija, tipovima i ulogama, zatim kod
- **Provjerila i ispravila:** Prvo sam provjerila kod u VSC, pogledala kojim kriterijima odgovara, tražila dodatna objašnjenja za nejasnoće. Nakon toga sam ga kompajlirala u Remixu.
- **Naučila sam:** Bolji je rezultat kad AI pita, nego kada ga pretpostavlja jer ne pohvata uvijek sve kriterije i ne napravi sve sto bi trebao.

## T4 - Modul i testovi (8.12.2026.)

| Zapis | Pogreška | Ispravak |
| ------------- | ------------- | ------------- |
| Greška u kodu u K6 | Kad je administrator pokušao ukloniti vlasnika, dobio je Caller is not the owner umjesto Owner cannot be removed. | Zamijenjen je redoslijed dviju provjera u removeAdmin. |
| Preprodaja nije bila potpuna | Ulaznica se mogla ponuditi, ali ne i kupiti. | Dodana je funkcija buyResaleTicket. |
| Pogrešna oznaka | Uz revokeMembership je stajao i K17, a pripada mu samo K18. | Prepravljeno da piše samo K18. |
| SPEC je bio nepotpun | Nedostajala je cijena, plaćanje, preprodaja i dio poruka grešaka. | SPEC.md je dopisan. |

## 4. 8.12. Modul i otvorena pitanja
- **Tražila sam:** EventgateModul.sol strogo po specifikaciji
- **AI je vratio:** Vratio je osam pitanja (cijena, plaćanje, preprodaja, poruke grešaka)
- **Provjerila i ispravila:** Provjerila i prihvatila prijedloge ukoliko su validni te ih ih dopisati u SPEC.md
- **Naučila sam:** U specifikaciji se još uvijek mogu naći greške te ju uvijek treba nadopunjavati kako bi kod bio što bolji.
  
## 5. 8.12. Nepotpuna preprodaja
- **Tražila sam:** modul s preprodajom
- **AI je vratio:** funkciju koja samo bilježi ponudu, bez kupnje
- **Provjerila i ispravila:** zatražila dopunu pa je dodan buyResaleTicket
- **Naučila sam:** Kod se može kompajlirati, a da korisnik ne može dovršiti radnju i AI može pogriješiti i može mu promaknuti osnovna funkcija.

## 6. 8.12. Greška u K6
- **Tražila sam:** testove za sve kriterije
- **AI je vratio:** testove, od kojih je K6 pao jer su provjere u removeAdmin bile posložene krivim redoslijedom
- **Provjerila i ispravila:** zamijenjen redoslijed provjera, svi testovi prolaze
- **Naučila sam:** ručna provjera u Remixu (K2, K3, K5) nije obuhvatila K6, a test je te su zato testovi potrebni kako bi se uhvatila i pogreška koja lako prođe kroz ručnu provjeru.

## 7. 8.12. Kompajliranje u Remixu
- **Tražila sam:** pomoć jer Remix javlja "mcopy not found"
- **AI je vratio:** objašnjenje da treba EVM verzija cancun, dok je prije toga kod provjerio samo novijim kompajlerom
- **Provjerila i ispravila:** promijenila postavku u cancun i ponovno kompajlirala ugovor
- **Naučila sam:** Iako nešto radi na lokalnoj razini, ne znači da radi uz druge postavke te sve funkcije nisu dostupne u svim dostupnihm verzijama. AI također može to predvidjeti i napisati kod krivo.

## 8. 9.12. Objava na Sepoliji
- **Tražila sam:** što odabrati u Remixu jer nema opcije iz uputa
- **AI je vratio:** Browser Extension → Sepolia Testnet - MetaMask i redoslijed objave
- **Provjerila i ispravila:** objavila token i modul te provjerila linkove za Etherscan i adresu koja je tamo zapisana
- **Naučila sam:** token se objavljuje prvi jer modul treba njegovu adresu te također u različitim verzijama programa nazivi i postavke mogu se promijeniti.

## 9. 9.12. Spajanje sučelja
- **Tražila sam:** spajanje MetaMaska i pozive funkcija
- **AI je vratio:** Pinia store i kod s balanceOf i burn
- **Provjerila i ispravila:** Prvo sam provjerila saldo, nakon toga sam probala spaliti 1 token što je bilo uspješno. Nakon uspješnog spaljivanja, pokušala sam spaliti puno veći iznos (200000) koji je vratio grešku da nema dovoljno sredstava za spaljivanje.
- **Naučila sam:** Primjer se prilagođava vlastitom ugovoru jer neće sve funkcije i pozivi biti identični, kako spojiti MetaMask i odraditi spaljivanje.

