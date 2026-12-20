<p align="center"><img src="immagini/Icona-LampoShare.png" width="128" alt="Icona LampoShare"></p>
<h1 align="center">LampoShare™ per Mac</h1>
<p align="center">Invia e ricevi file tra il Mac e iPhone, iPad e PC Windows, senza cavi.</p>

<p align="center">
<a href="https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-AppleSilicon.dmg"><b>⬇ Scarica per Apple Silicon (M1, M2, M3, M4…)</b></a><br>
<a href="https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-Intel.dmg"><b>⬇ Scarica per Mac Intel</b></a><br>
<sub>Preferisci lo zip? <a href="https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-AppleSilicon.zip">Apple Silicon</a> · <a href="https://github.com/SavioAthos/app-mac/raw/main/LampoShare/download/LampoShare-1.0.1-macOS-Intel.zip">Intel</a></sub>
</p>

Non sai quale scegliere? Menu Apple › *Informazioni su questo Mac*: se alla voce *Chip* c'è "Apple M…" scarica Apple Silicon, se c'è "Processore Intel…" scarica Intel.

## Anteprime

| Condividi | iPhone e iPad |
|---|---|
| ![Schermata Condividi](immagini/Anteprima-Condividi.png) | ![Schermata con il codice QR per iPhone](immagini/Anteprima-iPhone-QR.png) |

| Impostazioni | Tema scuro |
|---|---|
| ![Impostazioni](immagini/Anteprima-Impostazioni.png) | ![Tema scuro](immagini/Anteprima-Scuro.png) |

## Cosa fa

**Dall'iPhone o iPad al Mac, senza installare nulla**
1. Apri LampoShare e vai in *iPhone e iPad*.
2. Sull'iPhone apri la Fotocamera, inquadra il codice QR e tocca il link.
3. In Safari tocca *Scegli foto, video o file*. I file arrivano in *Download › LampoShare*
   (la cartella si cambia nelle Impostazioni). Puoi inviare anche testo e link.

**Dal Mac all'iPhone o iPad**
- Senza app: in *iPhone e iPad* aggiungi i file e sull'iPhone toccali in *Ricevi dal Mac*.
- Con l'app gratuita LocalSend: il dispositivo compare in *Condividi* e basta trascinare i file sul suo cerchio.

**Con un PC Windows o un altro Mac**
Apri LampoShare anche sull'altro computer (c'è la [versione per Windows](https://github.com/SavioAthos/app-windows/tree/main/LampoShare)):
si trovano da soli nella stessa rete Wi-Fi.

**Nella barra dei menu**
LampoShare resta attivo in alto a destra per ricevere i file anche a finestra chiusa, e può aprirsi all'accesso al Mac.
Puoi trascinare file sull'icona nel Dock per inviarli.

## Differenze dalla versione Windows

- Niente invio via Bluetooth: macOS non permette alle app di inviare file con il Bluetooth classico. Per questo c'è già AirDrop tra dispositivi Apple; LampoShare serve soprattutto con PC Windows, Android e iPhone senza AirDrop.
- Al primo avvio macOS chiede il permesso di usare la *rete locale*: rispondi **Consenti**, altrimenti gli altri dispositivi non vedono il Mac.

## Requisiti

macOS 12 Monterey o successivo, Mac con chip Apple oppure Intel.

## Primo avvio

Apri il file `.dmg` e trascina **LampoShare** sulla cartella *Applications*. L'app non è ancora notarizzata da Apple, quindi la prima volta:
- fai **clic destro sull'app → Apri → Apri**;
- su macOS 15 Sequoia, se non compare il pulsante, vai in *Impostazioni di Sistema › Privacy e sicurezza* e premi **Apri comunque**;
- oppure, nel Terminale: `xattr -cr /Applications/LampoShare.app`

## Sostieni LampoShare

In fondo alla finestra trovi il pulsante **Dona con PayPal**, oppure:

[![Dona con PayPal](https://img.shields.io/badge/Dona%20con-PayPal-ffc439?logo=paypal&logoColor=003087&style=for-the-badge)](https://paypal.me/saviopatruno)

---

Librerie: protocollo LocalSend (MIT), QRCoder (MIT), Avalonia UI (MIT), SkiaSharp (MIT), .NET 8 (MIT).
Apple, iPhone, iPad, Mac, macOS e AirDrop sono marchi di Apple Inc.; LampoShare non è affiliato ad Apple Inc. né a LocalSend.
© 2026 Savio Patruno. [Licenza](../LICENZA.md) · [Torna a tutte le app](../README.md)
