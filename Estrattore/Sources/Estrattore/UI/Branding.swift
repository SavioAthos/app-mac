// Estrattore™ — © 2026 Savio Patruno. Tutti i diritti riservati.
// Software proprietario: vietata la copia, la modifica e la ridistribuzione senza autorizzazione scritta dell'autore.
import SwiftUI
import AppKit

enum Branding {
    static let author = "Created by Savio™"
    static let copyright = "© 2026 Savio Patruno. Tutti i diritti riservati."
    static let paypalEmail = "saviopatruno@gmail.com"
    static let donateURL = URL(string: "https://www.paypal.me/saviopatruno")!

    /// true dopo che l'utente ha confermato di aver donato: i pulsanti "Dona" spariscono.
    static let donatedKey = "hasDonated"
    /// true mentre la pagina PayPal è aperta e non abbiamo ancora chiesto se la donazione è andata a buon fine.
    static let pendingKey = "donationPending"

    static func openDonation() {
        UserDefaults.standard.set(true, forKey: pendingKey)
        NSWorkspace.shared.open(donateURL)
    }
}

/// Pulsante "Dona con PayPal". Dopo la donazione mostra un ringraziamento al suo posto.
struct DonateButton: View {
    var prominent = false
    @AppStorage(Branding.donatedKey) private var hasDonated = false

    var body: some View {
        if hasDonated {
            Label("Grazie per la donazione!", systemImage: "heart.fill")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.pink)
        } else {
            Button { Branding.openDonation() } label: {
                Label("Dona con PayPal", systemImage: "heart.fill")
            }
            .buttonStyle(GlassButtonStyle(prominent: prominent))
            .help("Sostieni Estrattore con una donazione PayPal")
        }
    }
}

/// Quando l'utente torna nell'app dalla pagina PayPal, chiede se la donazione è stata fatta.
struct DonationConfirmation: ViewModifier {
    @AppStorage(Branding.donatedKey) private var hasDonated = false
    @AppStorage(Branding.pendingKey) private var pending = false
    @State private var asking = false

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                if pending && !hasDonated { asking = true }
            }
            .alert("Hai completato la donazione?", isPresented: $asking) {
                Button("Sì, ho donato") {
                    hasDonated = true
                    pending = false
                }
                Button("Non ancora", role: .cancel) { pending = false }
            } message: {
                Text("Se la donazione è andata a buon fine, il pulsante \"Dona con PayPal\" verrà tolto dall'app. Grazie per il tuo sostegno!")
            }
    }
}

extension View {
    func donationConfirmation() -> some View { modifier(DonationConfirmation()) }
}

/// Barra in fondo alla finestra: firma dell'autore e donazione.
struct FooterBar: View {
    @AppStorage(Branding.donatedKey) private var hasDonated = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles").foregroundStyle(.tint)
            Text(Branding.author).font(.system(size: 12, weight: .semibold, design: .rounded))
            Text(Branding.copyright).font(.caption2).foregroundStyle(.secondary)
            Spacer()
            if !hasDonated {
                Text("Ti piace Estrattore?").font(.caption).foregroundStyle(.secondary)
            }
            DonateButton()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassPanel(cornerRadius: 18)
    }
}
