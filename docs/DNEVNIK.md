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

## T2 — Specifikacija (5.12.2026.)

- ### Tablica odluka
| Nalaz | Odluka (prihvaćeno / odbijeno) | Obrazloženje |
| ------------- | ------------- | ------------- |
| Fiksno ograničenje od 20 % nasuprot administratorskoj izmjeni | Prihvaćeno |  Ako je pravilo promjenjivo, administrator može postaviti samo vrijednosti u rasponu od 100 % do unaprijed određenog maksimuma; svaka izvanrasponska vrijednost vraća Invalid resale limit. Ako je pravilo fiksno, administrator ga ne može promijeniti i svaka takva pozivnica se odbija s Caller is not an administrator ili novom točno definiranom porukom. |
| K6 je logički pogrešno formuliran | Prihvaćeno | Kada bilo koja adresa, uključujući administratora, pokušava ukloniti adresu koja trenutno ima ulogu vlasnika, transakcija se odbija s Owner cannot be removed; pokušaj vlasnika da ukloni samoga sebe također se odbija istom porukom. |
| Kupnja ulaznice poslije završetka događaja ili pretprodaje | Odbijeno | Članovi koji imaju člansku iskaznicu mogu sudjelovati i u običnoj prodaji. |
| Ograničenje preprodaje ne ograničava donju cijenu | Prihvaćeno | Preprodajna cijena mora biti cijeli broj veći od nule i ne smije prelaziti točno izračunati maksimum; cijena nula ili negativna vraća Invalid resale price. |
| Ograničenje od pet ulaznica djelomično je dvosmisleno | Odbijeno | Limit od pet ulaznica odnos se na jedan događaj, bilo da je su ulaznice kupljene u preprodaji ili redovnoj prodaji. |
| Prazni i višestruki događaji | Prihvaćeno | Za događaj koji ne postoji ili nije u prodajnoj fazi vraća se Event not available; nula, negativan ili necelobrojni broj ulaznica vraća Invalid ticket quantity. Količina mora biti cijeli broj od 1 do raspoloživog kapaciteta. |
| Istodobne kupnje mogu zaobići limit od pet | Prihvaćeno | Za svaku kupnju sustav u jednoj atomarnoj transakciji provjerava zbroj prethodno kupljenih i novih ulaznica; šesti validan zahtjev iz bilo koje faze vraća Ticket limit exceeded. |
| Opozvana iskaznica nema definirano ponašanje | Prihvaćeno | Samo administrator ili ovlašteni organizator definiran u konfiguraciji može opozvati postojeću aktivnu iskaznicu. Ponavljeni opoziv vraća Membership already revoked; opoziv nepostojeće Membership not found; nakon opoziva nova se iskaznica može izdati samo ako je prošli opoziv zbog pogreške iako protokol jasno evidentira to. |
| Valjanost iskaznice nema precizne granice | Prihvaćeno | Ako je trenutni Unix timestamp strogo izvan [validFrom, validUntil], kupnja predprodaje vraća Membership required for presale; granice se uključuju ako je vriijednost validFrom <= now <= validUntil. |
| Kupnja ulaznice poslije završetka događaja ili pretprodaje | Odbijeno | Članovi sa članskom iskaznicom moći će kupiti ulaznice i u redovnoj prodaji. |
| Preprodaja iste ulaznice kroz više adresa | Prihvaćeno | : Samo adresa iz polja currentOwner može pozvati preprodaju; sve ostale adrese vraća se Only ticket owner can resell, a prijenos se evidentira tek nakon uspješne preprodaje. |
| Zaobilaženje limit od pet korištenjem više adresa | Prihvaćeno | Specifikacija mora odrediti dokazivanje osobnog identiteta ili blokirati transakcije po adresi; minimalno, zbroj kupnje istog događaja po jednoj adresi ne smije prijeći pet, uz točno definiranu strategiju za više adresa. |
| Administrator može zamijeniti pravilo cijene radi tržišne zloupotrebe | Prihvaćeno | Nova maksimalna cijena ne smije prelaziti 120 % niti se smije mijenjati više od jednom u određenom razdoblju; svaka neovlaštena izmjena vraća Invalid resale limit. |
| Neovlaštena igra članstvom i pozivima za opoziv | Prihvaćeno | Samo jasno određena uloga smije opozvati iskaznicu. Svi ostali pozivatelji vraćaju Caller is not authorized to revoke; svaki poziv mora sadržavati razlog, ali razlog ne može biti prazno polje. |
| Odobrenja za NFT mogu zaobići zabranu prijenosa | Prihvaćeno | Poziv svakog transfer, safeTransferFrom, approve ili setApprovalForAll za NFT vraća Membership not transferable; neuspjeli prijenos ne smije promijeniti stanje ni odobrenja. |
| Početna adresa nije određena | Prihvaćeno |  Pri deploymentu se adresa primača mora navesti kao nepromjenjiv konstruktor-parametar i mora imati balans točno 1000000 * 10^18, dok sve ostale adrese imaju nula. |
| „Bez osobnih podataka” nije tehnički provjerljiv kriterij | Prihvaćeno | Metapodaci moraju sadržavati samo projectName, eventId, membershipType, validFrom i validUntil; zahtjev s drugim poljem ili vrijednošću koja odgovara adresi e-pošte, osobnom identifikatoru ili pravom imenu vraća Invalid membership metadata. |
| Valuta i zaokruživanje izračuna nisu određeni | Prihvaćeno |  Cijene se izražavaju u 18-decimalnim najmanjim jedinicama te se najveća dopuštena cijena izračunava kao originalPrice * 120 / 100 na cijelobrojnoj osnovi. Za razlomak prema dolje se primjenjuje samo precizno utvrđeno pravilo zaokruživanja. |
| „Zlouporabljena” iskaznica nije mjerljiv uvjet | Prihvaćeno | Opoziv zbog zlouporabe dopušten je samo nakon popisa razlozima duplicated issuance, fraud, policy violation i expired identity check; svi ostali razlozi vraćaju Invalid revoke reason. |

## T3 - Sučelje i token (7.12.2026.)

U 1. dijelu etape 3 tražila sam AI da napravi sučelje po predlošku zadanom u dokumentu. AI je postavio nekoliko otvorenih pitanja na koja sam dala odgovor (Točne potpise funkcija i događaja, Tipovi identifikatora, cijena i razdoblja, Otvorene uloge i pravila) te je prema mojim odgovorima napravio kod za sučelje. Kompajliranje u Remix-u je prošlo bez poteškoća. Pregledala sam kod da potvrdim da je sve onako kako sam rekla AI-ju da napravi. Nakon toga sam popunila tablicu sljedivosti u SPEC.md daototeci povezujući funkcije koje su dodane u ugovor sa zadanim kriterijima. 

| Kriterij | Što sam kliknula | Očekivano | Dobiveno (poruka iz konzole) |
| ------------- | ------------- | ------------- | ------------- |
| K2 | Na transferu s glavnom računa pokušala prebaviti 1 EVT na drugi račun. | Pada: "Token not transferable." | Pada: "Token not transferable." |
| K3 | S glavnog računa sam prvo pozvala balanceOf i totalSupply računa primatelja, nakon toga sam obavila transakciju s funkcijom burn | Molekularni iznos manji za 1000000000000000000. | Molekularni iznos manji za 1000000000000000000. |
| K5 | Odabrala sam drugi račun i u addAdmin dodala drugu adresu. | Pada: "Caller is not the owner." | Pada: "Caller is not the owner." |

## T4 - Modul i testovi (8.12.2026.)

| Zapis | Pogreška | Ispravak |
| ------------- | ------------- | ------------- |
| Greška u kodu u K6 | Kad je administrator pokušao ukloniti vlasnika, dobio je Caller is not the owner umjesto Owner cannot be removed. | Zamijenjen je redoslijed dviju provjera u removeAdmin. |
| Preprodaja nije bila potpuna | Ulaznica se mogla ponuditi, ali ne i kupiti. | Dodana je funkcija buyResaleTicket. |
| Pogrešna oznaka | Uz revokeMembership je stajao i K17, a pripada mu samo K18. | Prepravljeno da piše samo K18. |
| SPEC je bio nepotpun | Nedostajala je cijena, plaćanje, preprodaja i dio poruka grešaka. | SPEC.md je dopisan. |

