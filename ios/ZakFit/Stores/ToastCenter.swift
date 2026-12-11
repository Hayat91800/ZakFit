import SwiftUI

// Messages de confirmation éphémères.
@Observable
final class ToastCenter {
    var message: String?

    @ObservationIgnored private var tache: Task<Void, Never>?

    func afficher(_ texte: String) {
        tache?.cancel()
        message = texte
        tache = Task {
            try? await Task.sleep(for: .seconds(2.5))
            if !Task.isCancelled { message = nil }
        }
    }
}
