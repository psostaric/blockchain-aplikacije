# Sustav za izdavanje i prodaju ulaznica

Autor: Patricia Šoštarić

JMBAG:0009074011

Oblik: Online

Jedna rečenica: Decentralizirani sustav za izdavanje ulaznica za događaje i njihovu prodaju i preprodaju. Sustav je za sve koji žele sigurnost i autentičnost te regulaciju preprodaje postavljajući najvišu cijenu preprodaje.

Node version: v26.13.0

Git version: git version 2.56.0.windows.4

# Što aplikacija radi

EventGate je decentralizirani sustav za prodaju i preprodaju ulaznica za događaje na mreži Sepolia. Organizatori fanovima izdaju neprenosive članske iskaznice (NFT) koje daju pristup predprodaji. Svaki kupac može kupiti najviše pet ulaznica po događaju, a ulaznica se može preprodati samo jednom i za najviše 120% od izvorne cijene. Web sučelje omogućuje spajanje MetaMaska, prikaz stanja tokena Eventora (EVT) i njihovo spaljivanje.

## Pokretanje

Potrebni su Node.js i MetaMask postavljen na mrežu Sepolia.

```bash
cd sucelje
npm install
npm run dev
```

Otvara se preko: http://localhost:5173.

Testovi ugovora pokreću se iz glavne mape projekta:

```bash
npm install
npx hardhat test
```

## Adrese ugovora (Sepolia)

- Token (EventGate): [0x620D69a9Bd8419Ebb87Eb1a79098a9A16D0cBC02](https://sepolia.etherscan.io/address/0x620D69a9Bd8419Ebb87Eb1a79098a9A16D0cBC02)
- Modul (EventgateModul): [0x1B4678ae65d0FE9302e421e1D2FbE8a7BD437838](https://sepolia.etherscan.io/address/0x1B4678ae65d0FE9302e421e1D2FbE8a7BD437838)

## Refleksija

Naučila sam da se s dobrom specifikacijom može daleko dogurati. Ako je specifikacija loša, posao je otežan te se i jednostavne stvari zakompliciraju. Kada se za kriterij odredi točno stanje, radnja i poruka greške, lakše je provjeriti funkcionira li ugovor onako kako bi trebao. Ukoliko specifikacija nije bila potpuna, na primjer nedostajala je cijena ulaznice ili tijek preprodaje, bilo je važno donijeti naknadnu odluku kako ne bi došlo do neželjenih grešaka koje nisu na prvu možda ni vidljive. 
Uz pomoć AI-ja sam puno brže napravila ovaj projekt, nego što bih bez njega, no bilo je važno razumijeti ono što AI radi i uočiti kada napravi grešku. Na primjer, provjera za uklanjanje vlasnika bila je napisana krivim redoslijedom što je otkrio tek test. Isto tako, prva verzije preprodaje omogućavala je ponudu ulaznice, ali ne i kupnju.
Također, unazadilo me to što nisam shvatila da sam u krivom folderu tijekom odrade testova pa je se kompajliranje malo zakompliciralo. To mi je pouka da drugi put više pazim u kojem folderu sam pozicionirana u Terminalu.
Kada bih sljedeći put radila ovaj projekt, ranije bih odredila sve pojedniosti u specifikaciji te si dala više vremena razmisliti o njima i njihovoj svrsi. Mislim da bi bilo bolje pisati testove zajedno s kodom, a ne tek na kraju kada je skoro sve gotovo. Također bih bolje pripazila na to koju EVM verziju trebam koristiti mi možda ranije testirala objavu kako bih ranije uočila problem. 
