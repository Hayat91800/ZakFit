import SwiftUI

struct MainTabView: View {

    enum Onglet: Hashable {
        case accueil, repas, activite, profil
    }

    @Environment(ObjectifStore.self) private var objectifStore
    @Environment(JournalStore.self) private var journal
    @Environment(NotificationStore.self) private var notifications
    @Environment(ToastCenter.self) private var toast

    @State private var onglet: Onglet = .accueil

    var body: some View {
        TabView(selection: $onglet) {
            DashboardView(onAfficherProfil: { onglet = .profil })
                .tabItem { Label("Accueil", systemImage: "house.fill") }
                .tag(Onglet.accueil)

            RepasView()
                .tabItem { Label("Repas", systemImage: "fork.knife") }
                .tag(Onglet.repas)

            ActivitesView()
                .tabItem { Label("Activité", systemImage: "figure.run") }
                .tag(Onglet.activite)

            ProfilView()
                .tabItem { Label("Profil", systemImage: "person.fill") }
                .tag(Onglet.profil)
        }
        .tint(AppColor.bgBrand)
        .overlay(alignment: .top) {
            if let message = toast.message {
                ToastView(message: message)
                    .padding(.top, AppSpacing.s8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.4), value: toast.message)
        .task {
            await objectifStore.charger()
            await journal.charger()
            await notifications.charger()
        }
    }
}

#Preview {
    let session = SessionStore()
    session.ouvrirSession(.camille)
    return MainTabView()
        .environment(session)
        .environment(ObjectifStore())
        .environment(JournalStore())
        .environment(NotificationStore())
        .environment(ToastCenter())
}
