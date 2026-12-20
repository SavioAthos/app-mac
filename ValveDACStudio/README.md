<p align="center"><img src="immagini/Icona-ValveDAC.png" width="128" alt="Icona ValveDAC Studio"></p>
<h1 align="center">ValveDAC Studio™ per Mac</h1>
<p align="center">Lettore audio Hi-Res con l'aspetto di un amplificatore a valvole, per macOS.</p>

<p align="center">
<a href="https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-AppleSilicon.dmg"><b>⬇ Scarica per Apple Silicon (M1, M2, M3, M4…)</b></a><br>
<a href="https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-Intel.dmg"><b>⬇ Scarica per Mac Intel</b></a><br>
<sub>Preferisci lo zip? <a href="https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-AppleSilicon.zip">Apple Silicon</a> · <a href="https://github.com/SavioAthos/app-mac/raw/main/ValveDACStudio/download/ValveDACStudio-1.1.0-macOS-Intel.zip">Intel</a></sub>
</p>

Non sai quale scegliere? Menu Apple › *Informazioni su questo Mac*: se alla voce *Chip* c'è "Apple M…" scarica Apple Silicon, se c'è "Processore Intel…" scarica Intel.

## Anteprime

| Finestra principale | Studio Mixer |
|---|---|
| ![Finestra principale](immagini/Anteprima-Mac.png) | ![Studio Mixer](immagini/Anteprima-Studio-Mixer.png) |

| Tema "Apple Chiaro" | Tema "Noce Classico" |
|---|---|
| ![Tema Apple Chiaro](immagini/Anteprima-Apple-Chiaro.png) | ![Tema Noce Classico](immagini/Anteprima-Noce-Classico.png) |

## Cosa fa

- **POWER**: alza la levetta e le valvole si scaldano.
- **Lettore Hi-Res su Core Audio**: apri o trascina nella finestra FLAC, ALAC, WAV, AIFF, AAC, MP3 e CAF. Il pannello mostra LOSSLESS / HI-RES / LOSSY, campionamento, bit, canali, bitrate, banda reale e dinamica.
- **EXCL (bit-perfect)**: il DAC passa da solo alla frequenza del brano (44,1, 96, 192 kHz…), così macOS non ricampiona. Quando chiudi il brano torna com'era.
- **AUTO HQ**: sceglie equalizzazione e DSP in base alla periferica (DAC USB, cuffie, altoparlanti, Bluetooth, HDMI), al formato e all'analisi del segnale.
- **EQ/DSP, VALVOLA, X-FEED, LIMITER**: equalizzatore a 10 bande, calore armonico, crossfeed per cuffie e anti-clipping.
- **Studio Mixer**: separa in tempo reale voce, bassi, batteria e strumenti, con modalità Karaoke, Solo voce e Smart Mix.
- **Oscilloscopio**: forma d'onda, Lissajous e spettro.
- **Periferiche**: elenca le uscite e gli ingressi del Mac con collegamento e formato, e verifica le frequenze che il DAC accetta.
- **Temi & Skin**: temi Apple chiaro e scuro, temi con fianchi in legno, skin e finiture dell'amplificatore, dal menu *Temi*.

## Differenze dalla versione Windows

- Equalizzatore e oscilloscopio lavorano sui brani aperti in ValveDAC Studio. macOS non permette a un'app di ascoltare o modificare l'audio delle altre app (Spotify, Safari…) senza installare un driver di sistema, quindi non c'è il monitor dell'audio di sistema né Equalizer APO.
- Al posto di WASAPI esclusivo, la levetta **EXCL** imposta la frequenza del DAC con Core Audio.

## Note oneste

Nessun software può superare i limiti fisici di DAC, amplificatore e cuffie: ValveDAC Studio evita conversioni inutili,
clipping e impostazioni sbagliate, così senti il meglio della tua catena audio.

## Requisiti

macOS 12 Monterey o successivo, Mac con chip Apple oppure Intel.

## Primo avvio

Apri il file `.dmg` e trascina **ValveDAC Studio** sulla cartella *Applications*. L'app non è ancora notarizzata da Apple, quindi la prima volta:
- fai **clic destro sull'app → Apri → Apri**;
- su macOS 15 Sequoia, se non compare il pulsante, vai in *Impostazioni di Sistema › Privacy e sicurezza* e premi **Apri comunque**;
- oppure, nel Terminale: `xattr -cr "/Applications/ValveDAC Studio.app"`

## Sostieni lo sviluppo

ValveDAC Studio è gratuito. In basso nella finestra trovi il pulsante giallo **Dona con PayPal**, oppure:

[![Dona con PayPal](https://img.shields.io/badge/Dona%20con-PayPal-ffc439?logo=paypal&logoColor=003087&style=for-the-badge)](https://paypal.me/saviopatruno)

---

Librerie: NAudio (MIT), Avalonia UI (MIT), SkiaSharp (MIT), .NET 8 (MIT).
L'illustrazione dell'amplificatore è un disegno originale; ValveDAC Studio non è affiliato a produttori di amplificatori né ne riproduce marchi o loghi.
© 2026 Savio Patruno. [Licenza](../LICENZA.md) · [Torna a tutte le app](../README.md)
