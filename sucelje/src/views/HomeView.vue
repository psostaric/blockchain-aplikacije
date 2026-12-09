<script setup>
import { ref } from 'vue'
import { formatUnits, parseUnits } from 'ethers'
import { useWalletStore } from '@/stores/wallet'

const wallet = useWalletStore()
const saldo = ref('')
const iznos = ref('')
const poruka = ref('')
const greska = ref('')

// Citanje - ne trazi potpis
async function dohvatiSaldo() {
  greska.value = ''
  try {
    const rezultat = await wallet.token().balanceOf(wallet.adresa) // bigint
    saldo.value = formatUnits(rezultat, 18)
  } catch (e) {
    greska.value = e.reason || e.shortMessage || e.message
  }
}

// Pisanje - trazi potpis i ceka potvrdu
async function spali() {
  greska.value = ''
  poruka.value = ''
  try {
    const tx = await wallet.token().burn(parseUnits(iznos.value, 18))
    poruka.value = 'Cekam potvrdu...'
    await tx.wait()
    poruka.value = 'Tokeni su spaljeni.'
    await dohvatiSaldo()
  } catch (e) {
    poruka.value = ''
    greska.value = e.reason || e.shortMessage || e.message
  }
}
</script>

<template>
  <main>
    <button v-if="!wallet.adresa" @click="wallet.spoji">Spoji MetaMask</button>

    <div v-else>
      <p>Spojen racun: {{ wallet.adresa }}</p>

      <button @click="dohvatiSaldo">Prikazi saldo</button>
      <p v-if="saldo">Saldo: {{ saldo }} EVT</p>

      <input v-model="iznos" placeholder="Iznos EVT" />
      <button @click="spali">Spali tokene</button>
      <p v-if="poruka">{{ poruka }}</p>
    </div>

    <p v-if="wallet.greska || greska" class="greska">{{ wallet.greska || greska }}</p>
  </main>
</template>

<style scoped>
button {
  padding: 0.5rem 1rem;
  margin: 0.25rem 0;
  cursor: pointer;
}

.greska {
  color: #d33;
}
</style>