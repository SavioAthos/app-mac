<h1 align="center">Le app Mac di Savio Patruno</h1>

<p align="center">
Programmi gratuiti per Mac Intel e Apple Silicon, creati da Savio Patruno™.
</p>

---

<table>
<tr>
<td width="140" align="center"><img src="Estrattore/immagini/Icona-Estrattore.png" width="110" alt="Icona Estrattore"></td>
<td>

### [Estrattore](Estrattore/README.md) · versione 1.0.0
Estrae ZIP, RAR, 7Z, TAR, ISO e gli altri archivi compressi, e ripara da solo gli archivi
danneggiati con i file `.rev`, `.par2` e il recovery record. Interfaccia in vetro, temi e monitor di CPU, GPU e RAM.

[Dettagli e istruzioni per compilare](Estrattore/README.md)

</td>
</tr>
</table>

---

<table>
<tr>
<td width="140" align="center"><img src="MacTweaks/Icon.png" width="110" alt="Icona MacTweaks"></td>
<td>

### [MacTweaks](MacTweaks/README.md) · versione 1.2
Pannello con interruttori a levetta per Gatekeeper e per le impostazioni nascoste di macOS. Monitor in tempo reale di CPU, RAM e GPU,
elenco delle periferiche USB e Thunderbolt con porta e velocità.

**Scarica:** [MacTweaks 1.2 (Apple Silicon e Intel)](https://github.com/SavioAthos/app-mac/raw/main/MacTweaks/download/MacTweaks-1.2-macOS.dmg) · [Dettagli](MacTweaks/README.md)

</td>
</tr>
</table>

---

<table>
<tr>
<td width="140" align="center"><img src="LampoShare/immagini/Icona-LampoShare.png" width="110" alt="Icona LampoShare"></td>
<td>

### [LampoShare](LampoShare/README.md) · versione 1.0.1
Invia e ricevi file tra il Mac e iPhone, iPad e PC Windows, senza cavi.
Dall'iPhone basta inquadrare un codice QR: niente app da installare. macOS 12 o successivo.

**Scarica:** [Apple Silicon](https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-AppleSilicon.dmg) · [Intel](https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-Intel.dmg) · [Dettagli e anteprime](LampoShare/README.md)

<a href="LampoShare/README.md"><img src="LampoShare/immagini/Anteprima-Condividi.png" width="520" alt="Anteprima di LampoShare"></a>

</td>
</tr>
<tr>
<td width="140" align="center"><img src="ValveDACStudio/immagini/Icona-ValveDAC.png" width="110" alt="Icona ValveDAC Studio"></td>
<td>

### [ValveDAC Studio](ValveDACStudio/README.md) · versione 1.1.0
Lettore audio Hi-Res con l'aspetto di un amplificatore a valvole: oscilloscopio, uscita bit-perfect con Core Audio,
equalizzatore a 10 bande, preset automatici e Studio Mixer per voce e strumenti. macOS 12 o successivo.

**Scarica:** [Apple Silicon](https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-AppleSilicon.dmg) · [Intel](https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-Intel.dmg) · [Dettagli e anteprime](ValveDACStudio/README.md)

<a href="ValveDACStudio/README.md"><img src="ValveDACStudio/immagini/Anteprima-Mac.png" width="520" alt="Anteprima di ValveDAC Studio"></a>

</td>
</tr>
</table>

---

## Primo avvio

Scegli **Apple Silicon** se nel menu Apple › *Informazioni su questo Mac* leggi "Chip Apple M…", altrimenti **Intel**.

Apri il file `.dmg` e trascina l'app sulla cartella *Applications*.

Le app non sono ancora notarizzate da Apple: la prima volta fai **clic destro sull'app → Apri**
(su macOS 15 Sequoia: *Impostazioni di Sistema › Privacy e sicurezza › Apri comunque*),
oppure nel Terminale:

```bash
xattr -cr /Applications/Estrattore.app
```

## Sostieni lo sviluppo

Le app sono gratuite. Se ti sono utili puoi offrire una donazione libera con PayPal:

[![Dona con PayPal](https://img.shields.io/badge/Dona%20con-PayPal-ffc439?logo=paypal&logoColor=003087&style=for-the-badge)](https://www.paypal.me/saviopatruno)

## Licenza

Software gratuito, non open source. © 2026 Savio Patruno. Tutti i diritti riservati.
Leggi le condizioni in [LICENZA.md](LICENZA.md).
