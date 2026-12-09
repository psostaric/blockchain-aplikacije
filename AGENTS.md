# Pravila projekta

## Projekt
- Naziv: Sustav za izdavanje i prodaju ulaznica
- Zajednica: Fanovi i organizatori događaja koji žele poštenu prodaju ulaznica.
- Opis: Decentralizirani sustav za izdavanje ulaznica za događaje i njihovu prodaju i preprodaju. Sustav je za sve koji žele sigurnost i autentičnost te regulaciju preprodaje postavljajući najvišu cijenu preprodaje.

## Stack (koristi točno ove verzije)
- Frontend: Vue 3 (script setup), Pinia, Vite, u mapi frontend/
- Pametni ugovori (od T4): Solidity ^0.8.24, OpenZeppelin Contracts 5.x,
  Hardhat 3 (ESM, TypeScript), testovi: Mocha + ethers v6
- Mreža: Sepolia (chainId 11155111)

## Pravila rada
- Prije pisanja koda predloži kratak plan i pričekaj potvrdu.
- Mijenjaj samo datoteke potrebne za zadatak.
- Ne dodaj nove biblioteke bez pitanja.
- Svaka nova funkcija ugovora mora imati test, uključujući neuspješan slučaj.
- Za slanje ETH-a koristi call s provjerom, nikad transfer.
- Poruke u require piši bez dijakritike.
- Nikad ne traži, ne ispisuj i ne spremaj privatne ključeve.
- Na kraju ukratko objasni što si promijenio i zašto.

## Greške koje je AI već radio u ovom projektu
- U tokenu je u removeAdmin bio krivi redoslijed provjera (K6)
- Prva verzija preprodaje bila je nepotpuna
- Uz revokeMembership stajala je kriva oznaka K17
- Modul je lokalno provjeren samo s kompajlerom 0.8.39, ne i s 0.8.24 u Remixu
- AI je pokušao urediti datoteke Python skriptom, a Python nije instaliran
