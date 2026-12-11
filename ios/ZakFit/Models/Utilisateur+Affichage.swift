import Foundation

extension Utilisateur {
    var initiales: String {
        (prenom.prefix(1) + nom.prefix(1)).uppercased()
    }
}
