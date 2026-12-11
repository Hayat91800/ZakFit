import Foundation

extension Utilisateur {
    /// « Camille Durand » → « CD » (avatar).
    var initiales: String {
        (prenom.prefix(1) + nom.prefix(1)).uppercased()
    }
}
