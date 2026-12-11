import SwiftUI

struct ProfilView: View {
    @Environment(SessionStore.self) private var session
    @Environment(JournalStore.self) private var journal
    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(NotificationStore.self) private var notifications

    @State private var champ: ChampProfil?
    @State private var confirmerDeconnexion = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if let u = session.utilisateur {
                    VStack(alignment: .leading, spacing: AppSpacing.s16) {
                        entete
                        identite(u)
                        groupe("Mes informations") {
                            ligne("person", "Sexe", u.sexe?.libelle ?? "Non renseigné") { champ = .sexe }
                            separateur
                            ligne("calendar", "Âge", u.age.map { "\($0) ans" } ?? "Non renseigné") { champ = .age }
                            separateur
                            ligne("arrow.up.and.down", "Taille", u.taille.map { "\($0.enDecimale) cm" } ?? "Non renseignée") { champ = .taille }
                            separateur
                            ligne("scalemass", "Poids", u.poids.map { "\($0.enDecimale) kg" } ?? "Non renseigné") { champ = .poids }
                            separateur
                            ligne("waveform.path.ecg", "Niveau d’activité", u.niveauActivite?.libelle ?? "Non renseigné") { champ = .niveau }
                            separateur
                            ligne("target", "Objectif", u.objectifSante?.libelle ?? "Non renseigné") { champ = .objectif }
                            separateur
                            ligne("leaf", "Préférences",
                                  u.preferences.isEmpty ? "Aucune" : u.preferences.map(\.libelle).joined(separator: ", ")) {
                                champ = .preferences
                            }
                        }
                        groupe("Compte") {
                            NavigationLink { ModifierEmailView() } label: {
                                AppListRow(icone: "envelope", libelle: "Adresse e-mail")
                            }
                            .buttonStyle(.plain)
                            separateur
                            NavigationLink { ModifierMotDePasseView() } label: {
                                AppListRow(icone: "lock", libelle: "Mot de passe", valeur: "••••••••")
                            }
                            .buttonStyle(.plain)
                            separateur
                            NavigationLink { ReglagesNotificationsView() } label: {
                                AppListRow(icone: "bell", libelle: "Notifications")
                            }
                            .buttonStyle(.plain)
                            separateur
                            ligne("rectangle.portrait.and.arrow.right", "Se déconnecter", nil, destructif: true) {
                                confirmerDeconnexion = true
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.s20)
                    .padding(.top, AppSpacing.s8)
                    .padding(.bottom, AppSpacing.s24)
                }
            }
            .background(AppColor.bgApp)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $champ) { champ in
                ModifierChampProfilSheet(champ: champ)
            }
            .confirmationDialog("Se déconnecter ?", isPresented: $confirmerDeconnexion, titleVisibility: .visible) {
                Button("Se déconnecter", role: .destructive) { deconnecter() }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Vous devrez vous reconnecter pour retrouver vos données.")
            }
        }
    }

    private func deconnecter() {
        journal.reinitialiser()
        objectifStore.reinitialiser()
        notifications.reinitialiser()
        session.fermerSession()
    }

    private var entete: some View {
        HStack {
            Text("Profil")
                .font(AppFont.titleLarge)
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            NavigationLink {
                ModifierProfilView()
            } label: {
                Text("Modifier")
                    .font(AppFont.subheadSemibold)
                    .foregroundStyle(AppColor.textPrimary)
                    .padding(.horizontal, AppSpacing.s16)
                    .frame(height: 40)
                    .background(AppColor.bgSurface, in: Capsule())
                    .overlay(Capsule().stroke(AppColor.borderStrong, lineWidth: 1))
            }
        }
    }

    private func identite(_ u: Utilisateur) -> some View {
        HStack(spacing: AppSpacing.s12) {
            AppAvatar(initiales: u.initiales, taille: 52)
            VStack(alignment: .leading, spacing: AppSpacing.s2) {
                Text(u.nomComplet)
                    .font(AppFont.title3)
                    .foregroundStyle(AppColor.textPrimary)
                Text(u.email)
                    .font(AppFont.subhead)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
    }

    private func groupe<Contenu: View>(_ titre: String, @ViewBuilder contenu: () -> Contenu) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            Text(titre)
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)
                .padding(.leading, AppSpacing.s4)
            VStack(spacing: 0) {
                contenu()
            }
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }

    private var separateur: some View {
        Divider().padding(.leading, 60)
    }

    private func ligne(_ icone: String, _ libelle: String, _ valeur: String?,
                       destructif: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            AppListRow(icone: icone, libelle: libelle, valeur: valeur,
                       estDestructif: destructif, afficheChevron: !destructif)
        }
        .buttonStyle(.plain)
    }
}
