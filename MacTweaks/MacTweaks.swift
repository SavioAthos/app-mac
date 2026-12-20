// MacTweaks.swift  —  "Cockpit" edition  ·  versione 1.2
// Pannello di controllo per Gatekeeper e impostazioni nascoste di macOS (pensato per macOS 26 Tahoe).
//
// Compilazione ed esecuzione:
//   swiftc -parse-as-library -O -o MacTweaks MacTweaks.swift && ./MacTweaks
// (richiede i Command Line Tools: xcode-select --install)
//
// © 2026 Savio Patruno — created by Savio™

import SwiftUI
import AppKit
import UniformTypeIdentifiers
import IOKit
import Darwin

// MARK: - Shell helper

@discardableResult
func run(_ cmd: String, admin: Bool = false) -> (code: Int32, out: String) {
    let p = Process()
    if admin {
        let esc = cmd.replacingOccurrences(of: "\\", with: "\\\\")
                     .replacingOccurrences(of: "\"", with: "\\\"")
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = ["-e", "do shell script \"\(esc)\" with administrator privileges"]
    } else {
        p.executableURL = URL(fileURLWithPath: "/bin/zsh")
        p.arguments = ["-c", cmd]
    }
    let pipe = Pipe()
    p.standardOutput = pipe
    p.standardError = pipe
    do { try p.run() } catch { return (-1, error.localizedDescription) }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    let s = String(data: data, encoding: .utf8) ?? ""
    return (p.terminationStatus, s.trimmingCharacters(in: .whitespacesAndNewlines))
}

func shQuote(_ s: String) -> String {
    "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'"
}

// MARK: - Tema

enum Theme {
    static let bg        = Color(red: 0.06, green: 0.07, blue: 0.09)
    static let sidebar   = Color(red: 0.09, green: 0.10, blue: 0.12)
    static let panel     = Color(red: 0.13, green: 0.14, blue: 0.17)
    static let panelHi   = Color(red: 0.17, green: 0.18, blue: 0.22)
    static let amber     = Color(red: 1.00, green: 0.72, blue: 0.20)
    static let green     = Color(red: 0.25, green: 0.92, blue: 0.45)
    static let red       = Color(red: 1.00, green: 0.30, blue: 0.28)
    static let textDim   = Color(white: 0.60)
}

// MARK: - Informazioni sull'app

enum AppInfo {
    static let name = "MacTweaks"
    static let version = "1.2"
    static let build = "4"
    static let released = "20 dicembre 2026"
    static let creator = "Savio™"
    static let fullName = "Savio Patruno"
    static let email = "saviopatruno@gmail.com"
    static let paypalURL = "https://www.paypal.me/saviopatruno"
    static let disclaimerRevision = "1"
    static let bundleID = "com.savio.mactweaks"
    static let summary = "Pannello di controllo per Gatekeeper e per le impostazioni nascoste di macOS, pensato per macOS 26 Tahoe."
    static let features = [
        "Interruttori a levetta con LED di stato per ogni impostazione",
        "Controllo dello stato reale del sistema (Gatekeeper, SIP, FileVault)",
        "Gatekeeper con procedura guidata di conferma in Impostazioni",
        "Impostazioni di Finder, Dock, tastiera, schermo e finestre",
        "Strumenti per singola app: rimozione quarantena e ri-firma ad-hoc",
        "Monitor in tempo reale di CPU, RAM e GPU con indicazione del modello",
        "Elenco delle periferiche USB e Thunderbolt con porta e velocità",
        "Registro delle operazioni e ripristino dei valori predefiniti",
    ]
    static let disclaimer = "Il software è fornito «così com'è», senza garanzie di alcun tipo. Alcune funzioni modificano impostazioni di sistema e riducono la protezione del Mac (per esempio Gatekeeper): l'uso è a tua esclusiva responsabilità. Prima di cambiare impostazioni importanti, assicurati di avere un backup."
    static let disclaimers: [(title: String, text: String)] = [
        ("Nessuna garanzia", "\(name) è fornito «così com'è» e «come disponibile», senza garanzie di alcun tipo, esplicite o implicite, comprese quelle di commerciabilità, idoneità a uno scopo particolare e assenza di difetti."),
        ("Limitazione di responsabilità", "In nessun caso l'autore, Savio Patruno, potrà essere ritenuto responsabile di danni diretti o indiretti, perdita di dati, malfunzionamenti, interruzioni o altri pregiudizi derivanti dall'uso o dall'impossibilità di usare il software."),
        ("Modifiche al sistema", "Molte funzioni modificano impostazioni nascoste o non documentate di macOS tramite comandi di sistema. Gli effetti possono cambiare o scomparire con gli aggiornamenti di macOS e alcune impostazioni potrebbero non essere supportate dalla tua versione."),
        ("Sicurezza del Mac", "Disattivare Gatekeeper o altre protezioni espone il Mac a software dannoso. Fallo solo se comprendi i rischi, scarica app esclusivamente da fonti affidabili e riattiva le protezioni quando non servono più."),
        ("Backup", "Prima di modificare impostazioni importanti esegui un backup (per esempio con Time Machine). Il ripristino ai valori predefiniti non garantisce di annullare ogni modifica effettuata in precedenza."),
        ("Privilegi di amministratore", "Alcune operazioni richiedono la password dell'amministratore. L'app non la memorizza né la trasmette: la richiesta è gestita direttamente da macOS."),
        ("Dati e privacy", "Il software funziona interamente in locale: non raccoglie, non salva e non invia dati personali né telemetria. I monitor leggono solo contatori di sistema e l'elenco delle periferiche collegate, che restano sul tuo Mac."),
        ("Monitor e periferiche", "I valori di CPU, RAM, GPU e le velocità delle porte sono indicativi, ricavati dalle informazioni esposte da macOS: possono differire dalle misure di altri strumenti. La velocità indicata per USB e Thunderbolt è quella negoziata, non la velocità reale di trasferimento."),
        ("Donazioni", "Le donazioni via PayPal.Me sono volontarie, libere e non danno diritto a servizi, assistenza, funzioni aggiuntive o aggiornamenti. Sono gestite interamente da PayPal secondo le sue condizioni. Salvo obblighi di legge non sono rimborsabili."),
        ("Marchi di terzi", "Apple, macOS, Finder, Dock, Thunderbolt, USB, PayPal e gli altri nomi citati sono marchi dei rispettivi proprietari. \(name) è un progetto indipendente, non affiliato, approvato o sponsorizzato da Apple Inc. né da PayPal."),
        ("Licenza e diritti", "© 2026 Savio Patruno. Tutti i diritti riservati. «Savio™» è un marchio dell'autore. È vietata la rimozione dei riferimenti all'autore. Il software non può essere ridistribuito a pagamento senza consenso scritto."),
        ("Uso a proprio rischio", "Usando \(name) dichiari di aver letto queste avvertenze e di accettare che l'uso avvenga a tuo esclusivo rischio e sotto la tua responsabilità."),
    ]
}

func showAboutPanel() {
    let credits = NSAttributedString(
        string: "Created by \(AppInfo.creator) — \(AppInfo.fullName)\n\(AppInfo.email)\n\(AppInfo.summary)\n\nVersione \(AppInfo.version) (build \(AppInfo.build)) · \(AppInfo.released)",
        attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor])
    NSApp.orderFrontStandardAboutPanel(options: [
        .applicationName: AppInfo.name,
        .applicationVersion: AppInfo.version,
        .version: AppInfo.build,
        .credits: credits,
    ])
    NSApp.activate(ignoringOtherApps: true)
}

// MARK: - Modello

struct Tweak: Identifiable {
    let id: String
    let category: String
    let icon: String
    let title: String
    let detail: String
    let status: String   // comando che stampa "1" se attivo, altrimenti "0"
    let on: String
    let off: String
    var key: String = ""
    var admin = false
    var critical = false // mostra la "copertura di sicurezza" rossa sulla levetta
}

/// Crea un tweak basato su `defaults`.
func d(_ cat: String, _ icon: String, _ title: String, _ detail: String,
       domain: String, key: String, type: String = "bool", value: String = "true",
       off: String? = nil, restart: String? = nil) -> Tweak {
    let readVal = type == "bool" ? (value == "true" ? "1" : "0") : value
    let suffix = restart.map { "; killall \($0) 2>/dev/null; true" } ?? ""
    let status = "[ \"$(defaults read \(domain) \(key) 2>/dev/null)\" = \"\(readVal)\" ] && echo 1 || echo 0"
    let onCmd = "defaults write \(domain) \(key) -\(type) \(value)" + suffix
    let offCmd: String
    if let o = off {
        offCmd = "defaults write \(domain) \(key) -\(type) \(o)" + suffix
    } else {
        offCmd = "defaults delete \(domain) \(key) 2>/dev/null; true" + suffix
    }
    return Tweak(id: "\(domain).\(key)", category: cat, icon: icon, title: title, detail: detail,
                 status: status, on: onCmd, off: offCmd, key: "\(domain) › \(key)")
}

let categoryIcons: [(name: String, icon: String)] = [
    ("Sicurezza", "lock.shield"),
    ("Finder", "folder"),
    ("Dock", "dock.rectangle"),
    ("Tastiera e testo", "keyboard"),
    ("Schermo e finestre", "macwindow"),
]

func iconFor(_ category: String) -> String {
    categoryIcons.first(where: { $0.name == category })?.icon ?? "gearshape"
}

let allTweaks: [Tweak] = [
    // --- Sicurezza ---
    Tweak(id: "gatekeeper", category: "Sicurezza", icon: "lock.shield",
          title: "Gatekeeper OFF (app da qualsiasi sorgente)",
          detail: "Esegue 'spctl --global-disable', poi serve la conferma manuale: Impostazioni → Privacy e sicurezza → \"Ovunque\". Le app non firmate vanno comunque ri-firmate (Strumenti app). Riduce la protezione dal malware.",
          status: "spctl --status 2>&1 | grep -q disabled && echo 1 || echo 0",
          on: "spctl --global-disable",
          off: "spctl --global-enable",
          key: "spctl --global-disable", admin: true, critical: true),
    d("Sicurezza", "exclamationmark.shield", "Niente avviso di quarantena",
      "Imposta LSQuarantine=false per l'utente. Su macOS recenti l'effetto può essere limitato.",
      domain: "com.apple.LaunchServices", key: "LSQuarantine", value: "false"),

    // --- Finder ---
    d("Finder", "eye", "Mostra file nascosti", "File che iniziano con il punto e file di sistema nascosti.",
      domain: "com.apple.finder", key: "AppleShowAllFiles", restart: "Finder"),
    d("Finder", "arrow.turn.down.right", "Barra del percorso", "Mostra il percorso in fondo alla finestra.",
      domain: "com.apple.finder", key: "ShowPathbar", restart: "Finder"),
    d("Finder", "rectangle.bottomthird.inset.filled", "Barra di stato", "Numero elementi e spazio disponibile.",
      domain: "com.apple.finder", key: "ShowStatusBar", restart: "Finder"),
    d("Finder", "terminal", "Percorso POSIX nel titolo", "Titolo finestra tipo /Users/nome/Documenti.",
      domain: "com.apple.finder", key: "_FXShowPosixPathInTitle", restart: "Finder"),
    d("Finder", "folder.badge.plus", "Cartelle sempre in cima", "Ordina le cartelle prima dei file.",
      domain: "com.apple.finder", key: "_FXSortFoldersFirst", restart: "Finder"),
    d("Finder", "doc.text", "Mostra tutte le estensioni", "Visualizza sempre .txt, .png, ecc.",
      domain: "NSGlobalDomain", key: "AppleShowAllExtensions", restart: "Finder"),
    d("Finder", "exclamationmark.bubble", "Niente avviso cambio estensione", "Non chiedere conferma quando rinomini l'estensione.",
      domain: "com.apple.finder", key: "FXEnableExtensionChangeWarning", value: "false", restart: "Finder"),
    d("Finder", "trash.slash", "Niente avviso svuota Cestino", "Svuota il Cestino senza conferma.",
      domain: "com.apple.finder", key: "WarnOnEmptyTrash", value: "false", restart: "Finder"),
    d("Finder", "trash", "Cestino automatico a 30 giorni", "Rimuove i vecchi elementi del Cestino.",
      domain: "com.apple.finder", key: "FXRemoveOldTrashItems", restart: "Finder"),
    d("Finder", "magnifyingglass", "Ricerca nella cartella corrente", "Ambito di ricerca predefinito: cartella attuale.",
      domain: "com.apple.finder", key: "FXDefaultSearchScope", type: "string", value: "SCcf", restart: "Finder"),
    d("Finder", "list.bullet", "Vista a elenco predefinita", "Usa la vista a elenco in tutte le cartelle.",
      domain: "com.apple.finder", key: "FXPreferredViewStyle", type: "string", value: "Nlsv", restart: "Finder"),
    d("Finder", "internaldrive", "Dischi sulla Scrivania", "Mostra i dischi rigidi sulla Scrivania.",
      domain: "com.apple.finder", key: "ShowHardDrivesOnDesktop", restart: "Finder"),
    d("Finder", "externaldrive", "Volumi esterni sulla Scrivania", "Mostra i dischi esterni sulla Scrivania.",
      domain: "com.apple.finder", key: "ShowExternalHardDrivesOnDesktop", restart: "Finder"),
    d("Finder", "opticaldiscdrive", "Supporti rimovibili sulla Scrivania", "Mostra i supporti rimovibili sulla Scrivania.",
      domain: "com.apple.finder", key: "ShowRemovableMediaOnDesktop", restart: "Finder"),
    d("Finder", "power", "Esci dal Finder (⌘Q)", "Aggiunge \"Esci dal Finder\" al menu.",
      domain: "com.apple.finder", key: "QuitMenuItem", restart: "Finder"),
    d("Finder", "network", "No .DS_Store su rete", "Non crea file .DS_Store sulle unità di rete.",
      domain: "com.apple.desktopservices", key: "DSDontWriteNetworkStores"),
    d("Finder", "externaldrive.badge.xmark", "No .DS_Store su USB", "Non crea file .DS_Store sulle unità USB.",
      domain: "com.apple.desktopservices", key: "DSDontWriteUSBStores"),
    Tweak(id: "showLibrary", category: "Finder", icon: "books.vertical",
          title: "Mostra cartella ~/Library",
          detail: "Rimuove il flag 'hidden' dalla Libreria dell'utente.",
          status: "ls -ldO ~/Library | grep -q hidden && echo 0 || echo 1",
          on: "chflags nohidden ~/Library",
          off: "chflags hidden ~/Library",
          key: "chflags nohidden ~/Library"),

    // --- Dock ---
    d("Dock", "timer", "Dock senza ritardo", "autohide-delay = 0 per un'apparizione immediata.",
      domain: "com.apple.dock", key: "autohide-delay", type: "float", value: "0", restart: "Dock"),
    d("Dock", "hare", "Dock con animazione rapida", "autohide-time-modifier = 0.15.",
      domain: "com.apple.dock", key: "autohide-time-modifier", type: "float", value: "0.15", restart: "Dock"),
    d("Dock", "arrow.up.forward.app", "Niente rimbalzo all'apertura", "Disattiva l'animazione di avvio delle app.",
      domain: "com.apple.dock", key: "launchanim", value: "false", restart: "Dock"),
    d("Dock", "clock.arrow.circlepath", "Nascondi app recenti", "Rimuove la sezione delle app recenti.",
      domain: "com.apple.dock", key: "show-recents", value: "false", restart: "Dock"),
    d("Dock", "square.grid.2x2", "Solo app aperte", "Dock minimale con le sole app in esecuzione.",
      domain: "com.apple.dock", key: "static-only", restart: "Dock"),
    d("Dock", "cursorarrow.motionlines", "Evidenzia pile al passaggio", "Evidenzia gli elementi sotto il cursore.",
      domain: "com.apple.dock", key: "mouse-over-hilite-stack", restart: "Dock"),
    d("Dock", "rectangle.3.group", "Spaces in ordine fisso", "Non riordina automaticamente gli Spaces.",
      domain: "com.apple.dock", key: "mru-spaces", value: "false", restart: "Dock"),
    d("Dock", "square.stack.3d.up", "Raggruppa finestre per app", "Mission Control raggruppa per app.",
      domain: "com.apple.dock", key: "expose-group-apps", restart: "Dock"),

    // --- Tastiera e testo ---
    d("Tastiera e testo", "keyboard", "Ripetizione tasti", "Disattiva il menu accenti a pressione prolungata (serve nuovo login).",
      domain: "NSGlobalDomain", key: "ApplePressAndHoldEnabled", value: "false"),
    d("Tastiera e testo", "textformat.abc", "No correzione automatica", "Disattiva la correzione ortografica automatica.",
      domain: "NSGlobalDomain", key: "NSAutomaticSpellingCorrectionEnabled", value: "false"),
    d("Tastiera e testo", "quote.opening", "No virgolette tipografiche", "Mantiene le virgolette dritte.",
      domain: "NSGlobalDomain", key: "NSAutomaticQuoteSubstitutionEnabled", value: "false"),
    d("Tastiera e testo", "minus", "No trattini automatici", "Disattiva la sostituzione dei trattini.",
      domain: "NSGlobalDomain", key: "NSAutomaticDashSubstitutionEnabled", value: "false"),
    d("Tastiera e testo", "textformat.size", "No maiuscole automatiche", "Disattiva le maiuscole automatiche.",
      domain: "NSGlobalDomain", key: "NSAutomaticCapitalizationEnabled", value: "false"),
    d("Tastiera e testo", "text.append", "No punto con doppio spazio", "Disattiva il punto automatico.",
      domain: "NSGlobalDomain", key: "NSAutomaticPeriodSubstitutionEnabled", value: "false"),
    d("Tastiera e testo", "doc.plaintext", "TextEdit in testo semplice", "Nuovi documenti in testo semplice.",
      domain: "com.apple.TextEdit", key: "RichText", type: "int", value: "0"),

    // --- Schermo e finestre ---
    d("Schermo e finestre", "square.and.arrow.down", "Pannello Salva espanso", "Mostra tutte le opzioni nel pannello Salva.",
      domain: "NSGlobalDomain", key: "NSNavPanelExpandedStateForSaveMode"),
    d("Schermo e finestre", "square.and.arrow.down.on.square", "Pannello Salva espanso (2)", "Variante per le nuove finestre di dialogo.",
      domain: "NSGlobalDomain", key: "NSNavPanelExpandedStateForSaveMode2"),
    d("Schermo e finestre", "printer", "Pannello Stampa espanso", "Mostra tutte le opzioni di stampa.",
      domain: "NSGlobalDomain", key: "PMPrintingExpandedStateForPrint"),
    d("Schermo e finestre", "icloud.slash", "Salva su disco, non su iCloud", "I nuovi documenti sono salvati localmente.",
      domain: "NSGlobalDomain", key: "NSDocumentSaveNewDocumentsToCloud", value: "false"),
    d("Schermo e finestre", "macwindow", "Niente animazioni finestre", "Disattiva le animazioni di apertura.",
      domain: "NSGlobalDomain", key: "NSAutomaticWindowAnimationsEnabled", value: "false"),
    d("Schermo e finestre", "camera.viewfinder", "Screenshot senza ombra", "Rimuove l'ombra dalle finestre catturate.",
      domain: "com.apple.screencapture", key: "disable-shadow", restart: "SystemUIServer"),
]

// MARK: - Store

struct SysInfo {
    var name = "—"
    var os = "—"
    var build = "—"
    var chip = "—"
    var sip = "—"
    var fileVault = "—"
}

final class Store: ObservableObject {
    @Published var states: [String: Bool] = [:]
    @Published var info = SysInfo()
    @Published var log = ""
    @Published var busy = false
    @Published var lastApp = ""
    @Published var lastRefresh: Date? = nil
    @Published var gatekeeperPending = false      // comando eseguito, manca la conferma in Impostazioni
    @Published var showGatekeeperGuide = false
    let tweaks = allTweaks

    func isOn(_ id: String) -> Bool { states[id] ?? false }

    func activeCount(in category: String? = nil) -> Int {
        tweaks.filter { (category == nil || $0.category == category) && isOn($0.id) }.count
    }

    func total(in category: String? = nil) -> Int {
        tweaks.filter { category == nil || $0.category == category }.count
    }

    func refresh() {
        let list = tweaks
        busy = true
        DispatchQueue.global().async {
            var r: [String: Bool] = [:]
            for t in list { r[t.id] = run(t.status).out == "1" }

            var i = SysInfo()
            i.name = run("scutil --ComputerName").out
            i.os = run("sw_vers -productVersion").out
            i.build = run("sw_vers -buildVersion").out
            i.chip = run("sysctl -n machdep.cpu.brand_string").out
            let sip = run("csrutil status").out.lowercased()
            i.sip = sip.contains("enabled") ? "ATTIVA" : (sip.contains("disabled") ? "DISATTIVA" : "N/D")
            let fv = run("fdesetup status").out
            i.fileVault = fv.contains("On") ? "ATTIVA" : (fv.contains("Off") ? "DISATTIVA" : "N/D")

            DispatchQueue.main.async {
                self.states = r
                if r["gatekeeper"] == true { self.gatekeeperPending = false }
                self.info = i
                self.lastRefresh = Date()
                self.busy = false
            }
        }
    }

    func set(_ t: Tweak, _ value: Bool) {
        busy = true
        DispatchQueue.global().async {
            let res = run(value ? t.on : t.off, admin: t.admin)
            let actual = run(t.status).out == "1"
            DispatchQueue.main.async {
                self.states[t.id] = actual
                self.busy = false
                // Gatekeeper: su macOS recenti il comando da solo non basta, serve la conferma manuale
                // macOS risponde con un "errore" che in realtà è la richiesta di conferma manuale
                let needsConfirm = res.out.localizedCaseInsensitiveContains("confirmed in System Settings")
                let pending = t.id == "gatekeeper" && value && (res.code == 0 || needsConfirm) && !actual
                if t.id == "gatekeeper" {
                    self.gatekeeperPending = pending
                    if pending { self.showGatekeeperGuide = true }
                }
                let ok = res.code == 0 && actual == value
                let hideRaw = pending && needsConfirm
                let icon = pending ? "⏳" : (ok ? "✅" : "⚠️")
                self.log += "\(icon) \(t.title) → \(value ? "ON" : "OFF")"
                if pending {
                    self.log += "\n   Comando eseguito. Ora conferma in Impostazioni → Privacy e sicurezza → Ovunque, poi premi Controlla stato."
                }
                if !res.out.isEmpty && !hideRaw { self.log += "\n   \(res.out)" }
                self.log += "\n"
            }
        }
    }

    func resetAll() {
        busy = true
        let toReset = tweaks.filter { !$0.admin && isOn($0.id) }
        DispatchQueue.global().async {
            for t in toReset { _ = run(t.off) }
            DispatchQueue.main.async {
                self.log += "↩️ Ripristinati \(toReset.count) interruttori ai valori predefiniti\n"
                self.refresh()
            }
        }
    }

    func runTool(_ cmd: String, label: String, admin: Bool) {
        busy = true
        DispatchQueue.global().async {
            let res = run(cmd, admin: admin)
            DispatchQueue.main.async {
                self.busy = false
                self.log += "\(res.code == 0 ? "✅" : "⚠️") \(label)"
                if !res.out.isEmpty { self.log += "\n   \(res.out)" }
                self.log += "\n"
            }
        }
    }
}

// MARK: - Componenti grafici

/// LED di stato con alone luminoso.
struct LED: View {
    let on: Bool
    let color: Color
    var body: some View {
        let fill: [Color] = on ? [Color.white.opacity(0.95), color] : [Color(white: 0.32), Color(white: 0.12)]
        Circle()
            .fill(RadialGradient(colors: fill, center: .topLeading, startRadius: 1, endRadius: 12))
            .frame(width: 13, height: 13)
            .overlay(Circle().stroke(Color.black.opacity(0.6), lineWidth: 1))
            .shadow(color: on ? color.opacity(0.9) : Color.clear, radius: 7)
            .animation(.easeInOut(duration: 0.25), value: on)
    }
}

/// Levetta stile cabina di pilotaggio: su = ON, giù = OFF.
struct LeverSwitch: View {
    let isOn: Bool
    let enabled: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        let metal = LinearGradient(colors: [Color(white: 0.95), Color(white: 0.55), Color(white: 0.85)],
                                   startPoint: .leading, endPoint: .trailing)
        let knobFill = RadialGradient(colors: [Color.white, Color(white: 0.6), Color(white: 0.3)],
                                      center: .topLeading, startRadius: 1, endRadius: 18)
        let housing = LinearGradient(colors: [Color(white: 0.30), Color(white: 0.11)],
                                     startPoint: .top, endPoint: .bottom)
        ZStack {
            RoundedRectangle(cornerRadius: 11)
                .fill(housing)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.black.opacity(0.8), lineWidth: 1.5))
                .frame(width: 56, height: 100)
            Text("ON").font(.system(size: 7, weight: .bold, design: .monospaced))
                .foregroundStyle(isOn ? tint : Theme.textDim)
                .offset(y: -42)
            Text("OFF").font(.system(size: 7, weight: .bold, design: .monospaced))
                .foregroundStyle(isOn ? Theme.textDim : Color.white.opacity(0.85))
                .offset(y: 42)
            Capsule().fill(Color.black).frame(width: 12, height: 62)
            Capsule().fill(metal).frame(width: 8, height: 28)
                .offset(y: isOn ? -14 : 14)
            Circle().fill(knobFill).frame(width: 26, height: 26)
                .overlay(Circle().stroke(isOn ? tint : Color.black.opacity(0.5), lineWidth: 2))
                .shadow(color: Color.black.opacity(0.6), radius: 3, y: isOn ? 3 : -3)
                .offset(y: isOn ? -26 : 26)
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.55), value: isOn)
        .opacity(enabled ? 1 : 0.5)
        .contentShape(Rectangle())
        .onTapGesture {
            guard enabled else { return }
            NSSound(named: NSSound.Name("Tink"))?.play()
            action()
        }
    }
}

struct TweakCard: View {
    @ObservedObject var store: Store
    let tweak: Tweak
    @State private var guardUp = false
    @State private var showInfo = false

    var isOn: Bool { store.isOn(tweak.id) }
    var accent: Color { tweak.critical ? Theme.red : Theme.green }
    var pending: Bool { tweak.id == "gatekeeper" && store.gatekeeperPending && !isOn }
    var lever: Bool { isOn || pending }
    var ledColor: Color { pending ? Theme.amber : accent }

    var infoPopover: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(tweak.title, systemImage: tweak.icon).font(.headline)
            Text(tweak.detail).font(.callout)
            Divider()
            Text("Chiave / comando").font(.caption).foregroundStyle(.secondary)
            Text(tweak.key).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
            Text("Comando ON").font(.caption).foregroundStyle(.secondary)
            Text(tweak.on).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
            Text("Comando OFF").font(.caption).foregroundStyle(.secondary)
            Text(tweak.off).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
            if tweak.admin {
                Label("Richiede la password di amministratore", systemImage: "key.fill")
                    .font(.caption).foregroundStyle(Theme.amber)
            }
        }
        .padding(14)
        .frame(width: 340)
    }

    var leverBlock: some View {
        VStack(spacing: 6) {
            LED(on: lever, color: ledColor)
            ZStack {
                LeverSwitch(isOn: lever, enabled: !store.busy && (!tweak.critical || guardUp), tint: ledColor) {
                    store.set(tweak, !lever)
                }
                if tweak.critical && !guardUp {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(LinearGradient(colors: [Theme.red, Color(red: 0.6, green: 0.1, blue: 0.1)],
                                             startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.black.opacity(0.6), lineWidth: 1))
                        .overlay(
                            VStack(spacing: 2) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                Text("SOLLEVA").font(.system(size: 7, weight: .heavy, design: .monospaced))
                            }.foregroundStyle(Color.white)
                        )
                        .frame(width: 60, height: 70)
                        .shadow(color: Color.black.opacity(0.5), radius: 4, y: 3)
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.25)) { guardUp = true }
                        }
                        .transition(.opacity)
                }
            }
            Text(pending ? "DA CONFERMARE" : (isOn ? "ATTIVO" : "SPENTO"))
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(pending ? Theme.amber : (isOn ? accent : Theme.textDim))
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isOn ? accent.opacity(0.18) : Color.white.opacity(0.06))
                    .frame(width: 42, height: 42)
                Image(systemName: tweak.icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(isOn ? accent : Theme.textDim)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(tweak.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .lineLimit(2)
                    Button { showInfo = true } label: {
                        Image(systemName: "info.circle").foregroundStyle(Theme.textDim)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showInfo) { infoPopover }
                }
                Text(tweak.detail)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textDim)
                    .lineLimit(3)
                if tweak.admin {
                    Label("admin", systemImage: "key.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Theme.amber)
                }
            }
            Spacer(minLength: 4)
            leverBlock
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Theme.panel)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isOn ? accent.opacity(0.55) : Color.white.opacity(0.07), lineWidth: 1.2)
                )
        )
        .shadow(color: isOn ? accent.opacity(0.15) : Color.clear, radius: 10)
    }
}

struct PanelButtonStyle: ButtonStyle {
    var tint: Color = Theme.amber
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Color.black)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(tint.opacity(configuration.isPressed ? 0.7 : 1.0))
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}

struct InfoTile: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.15)))
            VStack(alignment: .leading, spacing: 2) {
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }
}

// MARK: - Monitor hardware e periferiche

struct GPUInfo: Identifiable {
    let id: Int
    var name: String
    var cores: String
    var util: Int?
}

struct Peripheral: Identifiable {
    let id = UUID()
    var name: String
    var kind: String
    var port: String
    var speed: String
    var vendor: String
}

func sysctlString(_ name: String) -> String {
    var size = 0
    guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return "" }
    var buf = [CChar](repeating: 0, count: size)
    guard sysctlbyname(name, &buf, &size, nil, 0) == 0 else { return "" }
    return String(cString: buf)
}

func prettyUSBSpeed(_ raw: String) -> String {
    switch raw {
    case "low_speed": return "1,5 Mb/s (USB 1.0)"
    case "full_speed": return "12 Mb/s (USB 1.1)"
    case "high_speed": return "480 Mb/s (USB 2.0)"
    case "super_speed": return "5 Gb/s (USB 3.0)"
    case "super_speed_plus": return "10 Gb/s (USB 3.1)"
    case "": return "n/d"
    default: return raw.replacingOccurrences(of: "Up to", with: "Fino a")
    }
}

func thunderboltSpeed(_ node: [String: Any]) -> String {
    for (k, v) in node where k.hasPrefix("receptacle_") {
        if let d = v as? [String: Any], let s = d["current_speed_key"] as? String {
            return s.replacingOccurrences(of: "Up to", with: "Fino a")
        }
    }
    return "n/d"
}

func walkUSB(_ node: [String: Any], bus: String, isRoot: Bool, into out: inout [Peripheral]) {
    if !isRoot {
        let name = (node["_name"] as? String) ?? "Dispositivo USB"
        let loc = (node["location_id"] as? String) ?? ""
        let vendor = (node["manufacturer"] as? String) ?? (node["vendor_id"] as? String) ?? ""
        out.append(Peripheral(name: name, kind: "USB",
                              port: loc.isEmpty ? bus : "\(bus) · \(loc)",
                              speed: prettyUSBSpeed((node["device_speed"] as? String) ?? ""),
                              vendor: vendor))
    }
    let children = (node["_items"] as? [[String: Any]]) ?? []
    for c in children { walkUSB(c, bus: bus, isRoot: false, into: &out) }
}

func walkThunderbolt(_ node: [String: Any], portLabel: String, speed: String, isRoot: Bool, into out: inout [Peripheral]) {
    let children = (node["_items"] as? [[String: Any]]) ?? []
    if !isRoot {
        let name = (node["device_name_key"] as? String) ?? (node["_name"] as? String) ?? "Dispositivo Thunderbolt"
        let own = thunderboltSpeed(node)
        out.append(Peripheral(name: name, kind: "Thunderbolt", port: portLabel,
                              speed: own == "n/d" ? speed : own,
                              vendor: (node["vendor_name_key"] as? String) ?? ""))
    }
    for c in children { walkThunderbolt(c, portLabel: portLabel, speed: speed, isRoot: false, into: &out) }
}

func parsePeripherals(_ json: String) -> [Peripheral] {
    guard let data = json.data(using: .utf8),
          let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
    var out: [Peripheral] = []
    for key in ["SPUSBDataType", "SPUSBHostDataType"] {
        let buses = (root[key] as? [[String: Any]]) ?? []
        for bus in buses {
            walkUSB(bus, bus: (bus["_name"] as? String) ?? "Bus USB", isRoot: true, into: &out)
        }
    }
    let tb = (root["SPThunderboltDataType"] as? [[String: Any]]) ?? []
    for (i, bus) in tb.enumerated() {
        walkThunderbolt(bus, portLabel: "Porta Thunderbolt \(i + 1)", speed: thunderboltSpeed(bus), isRoot: true, into: &out)
    }
    var seen = Set<String>()
    return out.filter { seen.insert("\($0.kind)|\($0.name)|\($0.port)").inserted }
}

final class HardwareMonitor: ObservableObject {
    @Published var cpu: Double = 0
    @Published var cpuName = "—"
    @Published var cpuCores = ""
    @Published var ramUsed: Double = 0
    @Published var ramTotal: Double = 0
    @Published var gpus: [GPUInfo] = []
    @Published var peripherals: [Peripheral] = []
    @Published var scanning = false

    private var timer: Timer?
    private var prev: (UInt32, UInt32, UInt32, UInt32)?
    private var gpuStatic: [(name: String, cores: String)] = []
    private var started = false

    func start() {
        if started { return }
        started = true
        let brand = sysctlString("machdep.cpu.brand_string")
        cpuName = brand.isEmpty ? "Processore" : brand
        let p = ProcessInfo.processInfo
        cpuCores = "\(p.activeProcessorCount) core logici"
        ramTotal = Double(p.physicalMemory)
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let r = run("/usr/sbin/system_profiler -json SPDisplaysDataType 2>/dev/null")
            var list: [(name: String, cores: String)] = []
            if let data = r.out.data(using: .utf8),
               let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let arr = root["SPDisplaysDataType"] as? [[String: Any]] {
                for g in arr {
                    let name = (g["sppci_model"] as? String) ?? (g["_name"] as? String) ?? "GPU"
                    let cores = (g["sppci_cores"] as? String).map { "\($0) core" } ?? ""
                    list.append((name: name, cores: cores))
                }
            }
            DispatchQueue.main.async { self?.gpuStatic = list }
        }
        scanPeripherals()
        tick()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in self?.tick() }
    }

    func scanPeripherals() {
        if scanning { return }
        scanning = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let r = run("/usr/sbin/system_profiler -json SPUSBDataType SPThunderboltDataType 2>/dev/null")
            let list = parsePeripherals(r.out)
            DispatchQueue.main.async {
                self?.peripherals = list
                self?.scanning = false
            }
        }
    }

    private func readCPU() -> Double? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { raw in
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, raw, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return nil }
        let t = info.cpu_ticks
        let cur = (t.0, t.1, t.2, t.3)
        defer { prev = cur }
        guard let p = prev else { return nil }
        let user = Double(cur.0 &- p.0)
        let sys = Double(cur.1 &- p.1)
        let idle = Double(cur.2 &- p.2)
        let nice = Double(cur.3 &- p.3)
        let total = user + sys + idle + nice
        return total > 0 ? (user + sys + nice) / total : 0
    }

    private func readRAM() -> Double? {
        var vm = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &vm) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { raw in
                host_statistics64(mach_host_self(), HOST_VM_INFO64, raw, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return nil }
        let pages = Double(vm.active_count) + Double(vm.wire_count) + Double(vm.compressor_page_count)
        return pages * Double(getpagesize())
    }

    private func readGPUUtilization() -> [Int] {
        var it: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &it) == KERN_SUCCESS else { return [] }
        defer { IOObjectRelease(it) }
        var result: [Int] = []
        var svc = IOIteratorNext(it)
        while svc != 0 {
            var props: Unmanaged<CFMutableDictionary>?
            if IORegistryEntryCreateCFProperties(svc, &props, kCFAllocatorDefault, 0) == KERN_SUCCESS,
               let dict = props?.takeRetainedValue() as? [String: Any],
               let perf = dict["PerformanceStatistics"] as? [String: Any] {
                if let u = perf["Device Utilization %"] as? Int { result.append(u) }
                else if let u = perf["GPU Activity(%)"] as? Int { result.append(u) }
            }
            IOObjectRelease(svc)
            svc = IOIteratorNext(it)
        }
        return result
    }

    private func tick() {
        if let c = readCPU() { cpu = c }
        if let r = readRAM() { ramUsed = r }
        let utils = readGPUUtilization()
        var list: [GPUInfo] = []
        if gpuStatic.isEmpty {
            for (i, u) in utils.enumerated() { list.append(GPUInfo(id: i, name: "GPU \(i + 1)", cores: "", util: u)) }
        } else {
            for (i, g) in gpuStatic.enumerated() {
                let u: Int? = i < utils.count ? utils[i] : utils.first
                list.append(GPUInfo(id: i, name: g.name, cores: g.cores, util: u))
            }
        }
        gpus = list
    }
}

func loadColor(_ v: Double) -> Color {
    v < 0.60 ? Theme.green : (v < 0.85 ? Theme.amber : Theme.red)
}

func fmtGB(_ bytes: Double) -> String {
    String(format: "%.1f GB", bytes / 1_073_741_824.0)
}

struct MiniMonitor: View {
    let icon: String
    let title: String
    let value: Double?
    let detail: String
    let model: String

    var body: some View {
        let v = min(max(value ?? 0, 0), 1)
        let color = loadColor(v)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(color)
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
                Spacer()
                Text(value == nil ? "—" : "\(Int((v * 100).rounded()))%")
                    .font(.system(size: 18, weight: .heavy, design: .monospaced))
                    .foregroundStyle(Color.white)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule().fill(color).frame(width: max(4, geo.size.width * v))
                }
            }
            .frame(height: 6)
            Text(detail)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.9))
                .lineLimit(1)
            Text(model)
                .font(.system(size: 10))
                .foregroundStyle(Theme.textDim)
                .lineLimit(2)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }
}

struct MonitorStrip: View {
    @ObservedObject var hw: HardwareMonitor
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("RISORSE IN TEMPO REALE")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(Theme.textDim)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 12)], spacing: 12) {
                MiniMonitor(icon: "cpu", title: "CPU", value: hw.cpu,
                            detail: hw.cpuCores, model: hw.cpuName)
                MiniMonitor(icon: "memorychip", title: "RAM",
                            value: hw.ramTotal > 0 ? hw.ramUsed / hw.ramTotal : nil,
                            detail: "\(fmtGB(hw.ramUsed)) di \(fmtGB(hw.ramTotal))",
                            model: "Memoria fisica installata")
                if hw.gpus.isEmpty {
                    MiniMonitor(icon: "display", title: "GPU", value: nil,
                                detail: "Non rilevata", model: "Nessun dato dalla scheda video")
                } else {
                    ForEach(hw.gpus) { g in
                        MiniMonitor(icon: "display",
                                    title: hw.gpus.count > 1 ? "GPU \(g.id + 1)" : "GPU",
                                    value: g.util.map { Double($0) / 100.0 },
                                    detail: g.util == nil ? "Utilizzo non disponibile" : "In uso",
                                    model: g.cores.isEmpty ? g.name : "\(g.name) · \(g.cores)")
                    }
                }
            }
        }
    }
}

struct PeripheralsPanel: View {
    @ObservedObject var hw: HardwareMonitor
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("PERIFERICHE COLLEGATE")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
                Spacer()
                if hw.scanning { ProgressView().controlSize(.small) }
                Button { hw.scanPeripherals() } label: {
                    Label("Aggiorna", systemImage: "arrow.clockwise")
                }
                .buttonStyle(PanelButtonStyle())
                .disabled(hw.scanning)
            }
            if hw.peripherals.isEmpty {
                Text(hw.scanning ? "Ricerca delle periferiche in corso…" : "Nessuna periferica esterna rilevata.")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textDim)
            } else {
                ForEach(hw.peripherals) { p in
                    HStack(spacing: 10) {
                        Image(systemName: p.kind == "USB" ? "cable.connector" : "bolt.fill")
                            .foregroundStyle(p.kind == "USB" ? Color.cyan : Theme.amber)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color.white)
                                .lineLimit(1)
                            Text(p.vendor.isEmpty ? p.port : "\(p.vendor) · \(p.port)")
                                .font(.system(size: 10))
                                .foregroundStyle(Theme.textDim)
                                .lineLimit(1)
                        }
                        Spacer()
                        Text(p.kind)
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Capsule().fill(Color.white.opacity(0.1)))
                            .foregroundStyle(Color.white.opacity(0.8))
                        Text(p.speed)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(Theme.green)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }
}

struct DevicesView: View {
    @ObservedObject var hw: HardwareMonitor
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Periferiche").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.white)
                    Text("Dispositivi USB e Thunderbolt, porta e velocità di collegamento")
                        .font(.system(size: 12)).foregroundStyle(Theme.textDim)
                }
                PeripheralsPanel(hw: hw)
                Text("La velocità indicata è quella massima negoziata dalla porta o dal dispositivo, non il throughput reale misurato.")
                    .font(.system(size: 10)).foregroundStyle(Theme.textDim)
            }
            .padding(24)
        }
    }
}

// MARK: - Donazioni, contatti e firma

enum Links {
    static func open(_ s: String) {
        if let u = URL(string: s) { NSWorkspace.shared.open(u) }
    }
    static func donate() { open(AppInfo.paypalURL) }
    static func mail() { open("mailto:\(AppInfo.email)?subject=MacTweaks%20\(AppInfo.version)") }
}

struct DonateButton: View {
    var compact = false
    var body: some View {
        Button { Links.donate() } label: {
            HStack(spacing: 6) {
                Image(systemName: "heart.fill")
                Text(compact ? "Dona" : "Dona con PayPal")
            }
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(Capsule().fill(LinearGradient(colors: [Color(red: 0.00, green: 0.44, blue: 0.84),
                                                               Color(red: 0.00, green: 0.30, blue: 0.60)],
                                                      startPoint: .top, endPoint: .bottom)))
            .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .help("Sostieni lo sviluppo con una donazione libera via PayPal")
    }
}

struct SignatureView: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "signature")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.amber)
            Text("Created by")
                .font(.system(size: 11, weight: .regular, design: .serif))
                .italic()
                .foregroundStyle(Theme.textDim)
            Text("Savio™")
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [Theme.amber, Color(red: 1.0, green: 0.93, blue: 0.62), Theme.amber],
                                                startPoint: .leading, endPoint: .trailing))
        }
    }
}

struct DisclaimerSheet: View {
    let onAccept: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.shield.fill")
                    .font(.system(size: 26)).foregroundStyle(Theme.amber)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Condizioni d'uso e avvertenze")
                        .font(.system(size: 18, weight: .bold)).foregroundStyle(Color.white)
                    Text("Leggi con attenzione prima di usare \(AppInfo.name)")
                        .font(.system(size: 11)).foregroundStyle(Theme.textDim)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(AppInfo.disclaimers.enumerated()), id: \.offset) { i, item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(i + 1). \(item.title)")
                                .font(.system(size: 12, weight: .bold)).foregroundStyle(Color.white)
                            Text(item.text)
                                .font(.system(size: 11)).foregroundStyle(Theme.textDim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 300)
            HStack {
                Button("Esci") { NSApp.terminate(nil) }
                    .buttonStyle(PanelButtonStyle(tint: Color.white.opacity(0.85)))
                Spacer()
                Button("Ho letto e accetto") { onAccept() }
                    .buttonStyle(PanelButtonStyle())
            }
        }
        .padding(22)
        .frame(width: 560)
        .background(Theme.bg)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Navigazione

enum Page: Hashable {
    case dashboard
    case category(String)
    case tools
    case devices
    case log
    case info
}

struct SidebarRow: View {
    let icon: String
    let title: String
    let badge: String?
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 22)
                Text(title).font(.system(size: 13, weight: .medium))
                Spacer()
                if let b = badge {
                    Text(b)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(Color.white.opacity(0.1)))
                }
            }
            .foregroundStyle(selected ? Color.black : Color.white.opacity(0.85))
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 9).fill(selected ? Theme.amber : Color.clear))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Pagine

struct DashboardView: View {
    @ObservedObject var store: Store
    @ObservedObject var hw: HardwareMonitor
    @Binding var confirmReset: Bool

    var gatekeeperOff: Bool { store.isOn("gatekeeper") }

    var progress: Double {
        let t = Double(store.total())
        return t == 0 ? 0 : Double(store.activeCount()) / t
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pannello di controllo").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.white)
                        Text("Stato del sistema e interruttori attivi")
                            .font(.system(size: 12)).foregroundStyle(Theme.textDim)
                    }
                    Spacer()
                }

                MonitorStrip(hw: hw)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 12)], spacing: 12) {
                    InfoTile(icon: "desktopcomputer", label: "Mac", value: store.info.name, color: Theme.amber)
                    InfoTile(icon: "apple.logo", label: "macOS",
                             value: "\(store.info.os) (\(store.info.build))" + (store.info.os.hasPrefix("26") ? " Tahoe" : ""),
                             color: Theme.amber)
                    InfoTile(icon: "cpu", label: "Processore", value: store.info.chip, color: Color.cyan)
                    InfoTile(icon: gatekeeperOff ? "lock.open.fill" : "lock.shield.fill", label: "Gatekeeper",
                             value: gatekeeperOff ? "DISATTIVATO" : (store.gatekeeperPending ? "DA CONFERMARE" : "ATTIVO"),
                             color: gatekeeperOff ? Theme.red : (store.gatekeeperPending ? Theme.amber : Theme.green))
                    InfoTile(icon: "shield.lefthalf.filled", label: "SIP (integrità di sistema)",
                             value: store.info.sip,
                             color: store.info.sip == "ATTIVA" ? Theme.green : Theme.red)
                    InfoTile(icon: "key.icloud", label: "FileVault",
                             value: store.info.fileVault,
                             color: store.info.fileVault == "ATTIVA" ? Theme.green : Theme.amber)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("INTERRUTTORI ATTIVI")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(Theme.textDim)
                        Spacer()
                        Text("\(store.activeCount()) / \(store.total())")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(Theme.amber)
                    }
                    ProgressView(value: progress).tint(Theme.amber)
                    if let d = store.lastRefresh {
                        Text("Ultimo controllo: \(d.formatted(date: .omitted, time: .standard))")
                            .font(.system(size: 10)).foregroundStyle(Theme.textDim)
                    }
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.panel))

                HStack(spacing: 10) {
                    Button { store.refresh() } label: {
                        Label("Controlla stato", systemImage: "arrow.clockwise")
                    }.buttonStyle(PanelButtonStyle())
                    Button { confirmReset = true } label: {
                        Label("Ripristina predefiniti", systemImage: "arrow.uturn.backward")
                    }.buttonStyle(PanelButtonStyle(tint: Color.white.opacity(0.85)))
                    Button {
                        store.runTool("open 'x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension'",
                                      label: "Apertura Privacy e sicurezza", admin: false)
                    } label: {
                        Label("Privacy e sicurezza", systemImage: "lock.shield")
                    }.buttonStyle(PanelButtonStyle(tint: Color.cyan))
                }
                .disabled(store.busy)

                PeripheralsPanel(hw: hw)
            }
            .padding(24)
        }
    }
}

struct CategoryView: View {
    @ObservedObject var store: Store
    let category: String

    var items: [Tweak] { store.tweaks.filter { $0.category == category } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: iconFor(category))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.amber)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category).font(.system(size: 26, weight: .bold)).foregroundStyle(Color.white)
                        Text("\(store.activeCount(in: category)) di \(items.count) interruttori attivi")
                            .font(.system(size: 12)).foregroundStyle(Theme.textDim)
                    }
                    Spacer()
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 380), spacing: 14)], spacing: 14) {
                    ForEach(items) { t in
                        TweakCard(store: store, tweak: t)
                    }
                }
            }
            .padding(24)
        }
    }
}

struct ToolsView: View {
    @ObservedObject var store: Store

    func pickApp() -> String? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.message = "Scegli l'app da sbloccare"
        return panel.runModal() == .OK ? panel.url?.path : nil
    }

    func toolCard(icon: String, title: String, text: String, button: String, tint: Color,
                  action: @escaping () -> Void) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 52, height: 52)
                .background(RoundedRectangle(cornerRadius: 12).fill(tint.opacity(0.15)))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.white)
                Text(text).font(.system(size: 11)).foregroundStyle(Theme.textDim)
            }
            Spacer()
            Button(action: action) { Text(button) }
                .buttonStyle(PanelButtonStyle(tint: tint))
                .disabled(store.busy)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Strumenti per app singole").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.white)
                    Text("Sblocca una sola app senza disattivare Gatekeeper per tutto il sistema")
                        .font(.system(size: 12)).foregroundStyle(Theme.textDim)
                }
                toolCard(icon: "xmark.shield",
                         title: "Rimuovi quarantena",
                         text: "Elimina l'attributo com.apple.quarantine dall'app scelta (richiede password).",
                         button: "Scegli app…", tint: Theme.amber) {
                    if let p = pickApp() {
                        store.lastApp = p
                        store.runTool("xattr -dr com.apple.quarantine \(shQuote(p))",
                                      label: "Quarantena rimossa: \(p)", admin: true)
                    }
                }
                toolCard(icon: "signature",
                         title: "Ri-firma ad-hoc",
                         text: "Utile per l'errore \"l'app è danneggiata\" su Apple Silicon (richiede password).",
                         button: "Scegli app…", tint: Color.cyan) {
                    if let p = pickApp() {
                        store.lastApp = p
                        store.runTool("xattr -cr \(shQuote(p)) && codesign --force --deep --sign - \(shQuote(p))",
                                      label: "Ri-firmata: \(p)", admin: true)
                    }
                }
                if !store.lastApp.isEmpty {
                    Label("Ultima app: \(store.lastApp)", systemImage: "app.badge.checkmark")
                        .font(.system(size: 11)).foregroundStyle(Theme.textDim)
                }
            }
            .padding(24)
        }
    }
}

struct LogView: View {
    @ObservedObject var store: Store
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Registro operazioni").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.white)
                    Text("Cronologia di comandi ed esiti").font(.system(size: 12)).foregroundStyle(Theme.textDim)
                }
                Spacer()
                Button { store.log = "" } label: { Label("Cancella", systemImage: "trash") }
                    .buttonStyle(PanelButtonStyle(tint: Color.white.opacity(0.85)))
            }
            ScrollView {
                Text(store.log.isEmpty ? "Nessuna operazione ancora." : store.log)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .textSelection(.enabled)
            }
            .background(RoundedRectangle(cornerRadius: 12).fill(Theme.panel))
        }
        .padding(24)
    }
}

// MARK: - Pagina Informazioni

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Theme.amber)
                .frame(width: 20)
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textDim)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
    }
}

struct InfoSection<Content: View>: View {
    let icon: String
    let title: String
    let content: Content
    init(icon: String, title: String, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon).foregroundStyle(Theme.amber)
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
            }
            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }
}

struct InfoView: View {
    @ObservedObject var store: Store

    var systemOS: String {
        store.info.os == "—" ? "—" : "macOS \(store.info.os) (\(store.info.build))"
    }

    var infoText: String {
        """
        \(AppInfo.name) \(AppInfo.version) (build \(AppInfo.build)) — \(AppInfo.released)
        Creato da: \(AppInfo.fullName) (\(AppInfo.creator)) — \(AppInfo.email)
        Bundle ID: \(AppInfo.bundleID)
        Interruttori: \(store.total()) in \(categoryIcons.count) categorie
        Mac: \(store.info.name)
        Sistema: \(systemOS)
        Processore: \(store.info.chip)
        SIP: \(store.info.sip) · FileVault: \(store.info.fileVault)
        """
    }

    func copyInfo() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(infoText, forType: .string)
        store.log += "📋 Informazioni copiate negli appunti\n"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 76, height: 76)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppInfo.name).font(.system(size: 28, weight: .heavy)).foregroundStyle(Color.white)
                        Text("Versione \(AppInfo.version) · build \(AppInfo.build)")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.amber)
                        Text(AppInfo.summary)
                            .font(.system(size: 12)).foregroundStyle(Theme.textDim)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }

                InfoSection(icon: "shippingbox", title: "Software") {
                    InfoRow(icon: "app.badge", label: "Nome", value: AppInfo.name)
                    InfoRow(icon: "number", label: "Versione", value: AppInfo.version)
                    InfoRow(icon: "hammer", label: "Build", value: AppInfo.build)
                    InfoRow(icon: "calendar", label: "Data di rilascio", value: AppInfo.released)
                    InfoRow(icon: "tag", label: "Bundle ID", value: AppInfo.bundleID)
                    InfoRow(icon: "switch.2", label: "Interruttori", value: "\(store.total()) in \(categoryIcons.count) categorie")
                    InfoRow(icon: "swift", label: "Tecnologia", value: "Swift · SwiftUI")
                    InfoRow(icon: "desktopcomputer", label: "Compatibilità", value: "macOS 13 o successivo · ottimizzata per macOS 26 Tahoe")
                }

                InfoSection(icon: "person.crop.circle", title: "Creatore") {
                    InfoRow(icon: "person.fill", label: "Autore", value: AppInfo.fullName)
                    InfoRow(icon: "signature", label: "Marchio", value: AppInfo.creator)
                    InfoRow(icon: "envelope", label: "Email", value: AppInfo.email)
                    InfoRow(icon: "c.circle", label: "Copyright", value: "© 2026 \(AppInfo.fullName) · tutti i diritti riservati")
                    HStack(spacing: 10) {
                        Button { Links.mail() } label: { Label("Scrivi all'autore", systemImage: "envelope.fill") }
                            .buttonStyle(PanelButtonStyle(tint: Color.cyan))
                        DonateButton()
                        Spacer()
                    }
                    .padding(.top, 4)
                }

                InfoSection(icon: "laptopcomputer", title: "Il tuo sistema") {
                    InfoRow(icon: "desktopcomputer", label: "Mac", value: store.info.name)
                    InfoRow(icon: "apple.logo", label: "Sistema", value: systemOS)
                    InfoRow(icon: "cpu", label: "Processore", value: store.info.chip)
                    InfoRow(icon: "lock.shield", label: "Gatekeeper",
                            value: store.isOn("gatekeeper") ? "Disattivato" : (store.gatekeeperPending ? "Da confermare" : "Attivo"))
                    InfoRow(icon: "shield.lefthalf.filled", label: "SIP", value: store.info.sip)
                    InfoRow(icon: "key.icloud", label: "FileVault", value: store.info.fileVault)
                }

                InfoSection(icon: "sparkles", title: "Funzioni principali") {
                    ForEach(AppInfo.features, id: \.self) { f in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.green)
                            Text(f).font(.system(size: 12)).foregroundStyle(Color.white.opacity(0.9))
                        }
                    }
                }

                InfoSection(icon: "exclamationmark.triangle", title: "Disclaimer e condizioni d'uso") {
                    ForEach(Array(AppInfo.disclaimers.enumerated()), id: \.offset) { i, item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(i + 1). \(item.title)")
                                .font(.system(size: 11, weight: .bold)).foregroundStyle(Color.white.opacity(0.9))
                            Text(item.text)
                                .font(.system(size: 11)).foregroundStyle(Theme.textDim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                HStack(spacing: 10) {
                    Button { copyInfo() } label: { Label("Copia informazioni", systemImage: "doc.on.doc") }
                        .buttonStyle(PanelButtonStyle())
                    Button { showAboutPanel() } label: { Label("Finestra Informazioni", systemImage: "info.circle") }
                        .buttonStyle(PanelButtonStyle(tint: Color.cyan))
                    Spacer()
                }

                SignatureView()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(24)
        }
    }
}

// MARK: - Finestra principale

struct ContentView: View {
    @StateObject var store = Store()
    @StateObject var hw = HardwareMonitor()
    @AppStorage("disclaimerAccepted") private var accepted = ""
    @State private var showDisclaimer = false
    @State private var page: Page = .dashboard
    @State private var confirmReset = false

    var sidebar: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: "airplane")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.amber)
                    .rotationEffect(.degrees(-45))
                Text("MacTweaks")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundStyle(Color.white)
            }
            .padding(.horizontal, 10).padding(.top, 6).padding(.bottom, 14)

            SidebarRow(icon: "gauge.with.dots.needle.67percent", title: "Pannello",
                       badge: nil, selected: page == .dashboard) { page = .dashboard }

            Text("SISTEMI")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(Theme.textDim)
                .padding(.horizontal, 10).padding(.top, 12).padding(.bottom, 2)

            ForEach(categoryIcons, id: \.name) { c in
                SidebarRow(icon: c.icon, title: c.name,
                           badge: "\(store.activeCount(in: c.name))/\(store.total(in: c.name))",
                           selected: page == .category(c.name)) { page = .category(c.name) }
            }

            Text("EXTRA")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(Theme.textDim)
                .padding(.horizontal, 10).padding(.top, 12).padding(.bottom, 2)

            SidebarRow(icon: "wrench.and.screwdriver", title: "Strumenti app",
                       badge: nil, selected: page == .tools) { page = .tools }
            SidebarRow(icon: "cable.connector", title: "Periferiche",
                       badge: hw.peripherals.isEmpty ? nil : "\(hw.peripherals.count)",
                       selected: page == .devices) { page = .devices }
            SidebarRow(icon: "list.bullet.rectangle", title: "Registro",
                       badge: nil, selected: page == .log) { page = .log }
            SidebarRow(icon: "info.circle", title: "Informazioni",
                       badge: "v\(AppInfo.version)", selected: page == .info) { page = .info }

            Spacer()

            DonateButton()
                .frame(maxWidth: .infinity)
                .padding(.bottom, 8)

            HStack(spacing: 8) {
                if store.busy { ProgressView().controlSize(.small) }
                Text(store.busy ? "Operazione in corso…" : "Pronto")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
            }
            .padding(.horizontal, 10).padding(.bottom, 4)
        }
        .padding(12)
        .frame(width: 220)
        .background(Theme.sidebar)
    }

    @ViewBuilder
    var content: some View {
        switch page {
        case .dashboard: DashboardView(store: store, hw: hw, confirmReset: $confirmReset)
        case .category(let c): CategoryView(store: store, category: c)
        case .tools: ToolsView(store: store)
        case .devices: DevicesView(hw: hw)
        case .log: LogView(store: store)
        case .info: InfoView(store: store)
        }
    }

    var footer: some View {
        HStack(spacing: 14) {
            Text("v\(AppInfo.version)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(Theme.textDim)
                .frame(width: 70, alignment: .leading)
            Spacer()
            SignatureView()
            Text("·").foregroundStyle(Theme.textDim)
            Text(AppInfo.fullName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.75))
            Button { Links.mail() } label: {
                Image(systemName: "envelope.fill").font(.system(size: 11)).foregroundStyle(Theme.textDim)
            }
            .buttonStyle(.plain)
            .help(AppInfo.email)
            Spacer()
            DonateButton(compact: true)
                .frame(width: 70, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Theme.sidebar)
        .overlay(Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1), alignment: .top)
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VStack(spacing: 0) {
                content
                footer
            }
            .background(Theme.bg)
        }
        .frame(minWidth: 1000, minHeight: 700)
        .preferredColorScheme(.dark)
        .onAppear {
            store.refresh()
            hw.start()
            showDisclaimer = accepted != AppInfo.disclaimerRevision
        }
        .sheet(isPresented: $showDisclaimer) {
            DisclaimerSheet {
                accepted = AppInfo.disclaimerRevision
                showDisclaimer = false
            }
            .interactiveDismissDisabled(true)
        }
        .alert("Ultimo passaggio: autorizza «Ovunque»", isPresented: $store.showGatekeeperGuide) {
            Button("OK") {
                store.runTool("open 'x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension'",
                              label: "Apertura Privacy e sicurezza", admin: false)
            }
            Button("Più tardi", role: .cancel) {}
        } message: {
            Text("Il comando è stato eseguito, ma su macOS recenti Gatekeeper si disattiva davvero solo dopo la tua conferma.\n\nPremi OK: si aprirà direttamente Privacy e sicurezza. Poi:\n\n1. Scorri fino a \"Consenti app scaricate da\"\n2. Scegli \"Ovunque\"\n3. Inserisci la password e conferma \"Consenti da ovunque\"\n4. Torna in MacTweaks e premi \"Controlla stato\"")
        }
        .alert("Ripristinare i valori predefiniti?", isPresented: $confirmReset) {
            Button("Ripristina", role: .destructive) { store.resetAll() }
            Button("Annulla", role: .cancel) {}
        } message: {
            Text("Tutti gli interruttori attivi (tranne quelli di sicurezza, che richiedono la password) tornano allo stato di default di macOS.")
        }
    }
}

@main
struct MacTweaksApp: App {
    init() { NSApplication.shared.setActivationPolicy(.regular) }
    var body: some Scene {
        WindowGroup("MacTweaks") {
            ContentView().onAppear { NSApp.activate(ignoringOtherApps: true) }
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("Informazioni su MacTweaks") { showAboutPanel() }
            }
            CommandGroup(after: .appInfo) {
                Button("Dona con PayPal…") { Links.donate() }
                Button("Scrivi all'autore…") { Links.mail() }
            }
        }
    }
}
