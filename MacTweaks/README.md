<p align="center"><img src="Icon.png" width="128" alt="Icona MacTweaks"></p>

# MacTweaks

Pannello di controllo per macOS 26 Tahoe (compatibile da macOS 13) con interruttori a levetta per Gatekeeper e per le impostazioni nascoste di Finder, Dock, tastiera, schermo e finestre.

**Created by Savio™** — Savio Patruno · saviopatruno@gmail.com

## Funzioni
- Interruttori a levetta con LED di stato e controllo dello stato reale del sistema (Gatekeeper, SIP, FileVault)
- Gatekeeper con procedura guidata: dopo il comando si apre Privacy e sicurezza per scegliere «Ovunque»
- Monitor in tempo reale di CPU, RAM e GPU, con il modello (anche con più GPU)
- Periferiche USB e Thunderbolt collegate, con porta e velocità
- Strumenti per singola app: rimozione quarantena e ri-firma ad-hoc
- Registro delle operazioni, ripristino dei predefiniti, pagina Informazioni, donazione PayPal

## Scarica
[**⬇ MacTweaks 1.2 per macOS (DMG)**](https://github.com/SavioAthos/app-mac/raw/main/MacTweaks/download/MacTweaks-1.2-macOS.dmg). Un solo file funziona su Mac Apple Silicon e Intel, con macOS 13 o successivo ([versione zip](https://github.com/SavioAthos/app-mac/raw/main/MacTweaks/download/MacTweaks-1.2-macOS.zip)).

Apri il DMG e trascina **MacTweaks** sulla cartella *Applications*. L'app non è notarizzata da Apple, quindi la prima volta fai clic destro → Apri (su macOS 15 o successivo: *Impostazioni di Sistema › Privacy e sicurezza › Apri comunque*).

## Compilare dai sorgenti
```sh
xcode-select --install   # una sola volta
git clone https://github.com/SavioAthos/app-mac && cd app-mac/MacTweaks
./build.sh               # crea MacTweaks.app
```
In alternativa: `swiftc -parse-as-library -O -o MacTweaks MacTweaks.swift && ./MacTweaks`

## Disclaimer
Software fornito «così com'è», senza garanzie. Alcune funzioni riducono la protezione del Mac (per esempio Gatekeeper): l'uso è a tuo esclusivo rischio; fai un backup prima di modificare impostazioni importanti. Apple, macOS, Thunderbolt, USB e PayPal sono marchi dei rispettivi proprietari; il progetto non è affiliato ad Apple. Il testo completo è nella pagina Informazioni dell'app.

## Donazioni
Libere e volontarie via PayPal: https://www.paypal.me/saviopatruno, non danno diritto ad alcun servizio.

© 2026 Savio Patruno. Tutti i diritti riservati. «Savio™» è un marchio dell'autore.
