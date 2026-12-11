import Foundation
import Security

// Stocke le token JWT dans le Keychain (zone sécurisée de l'iPhone), jamais dans UserDefaults.
enum TokenStore {
    private static let service = "com.Hayat.ZakFit"
    private static let compte = "jwt"

    private static var criteres: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: compte
        ]
    }

    static func enregistrer(_ token: String) {
        supprimer()
        var requete = criteres
        requete[kSecValueData as String] = Data(token.utf8)
        requete[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(requete as CFDictionary, nil)
    }

    static func lire() -> String? {
        var requete = criteres
        requete[kSecReturnData as String] = true
        requete[kSecMatchLimit as String] = kSecMatchLimitOne

        var resultat: CFTypeRef?
        guard SecItemCopyMatching(requete as CFDictionary, &resultat) == errSecSuccess,
              let donnees = resultat as? Data else { return nil }
        return String(data: donnees, encoding: .utf8)
    }

    static func supprimer() {
        SecItemDelete(criteres as CFDictionary)
    }
}
