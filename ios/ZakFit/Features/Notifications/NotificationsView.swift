import SwiftUI

extension TypeNotification {
    var accent: AppAccent {
        switch self {
        case .rappelEntrainement:   return .brand
        case .rappelPoids:          return .indigo
        case .messageMotivant:      return .teal
        case .messageEncouragement: return .indigo
        }
    }
}

struct NotificationsView: View {
    @Environment(NotificationStore.self) private var notifications

    private var groupes: [(jour: Date, notifications: [AppNotification])] {
        let triees = notifications.notifications.sorted { $0.dateEnvoi > $1.dateEnvoi }
        let parJour = Dictionary(grouping: triees) { Calendar.current.startOfDay(for: $0.dateEnvoi) }
        return parJour.keys.sorted(by: >).map { (jour: $0, notifications: parJour[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                if notifications.notifications.isEmpty {
                    EmptyStateView(icone: "bell",
                                   titre: "Aucune notification",
                                   message: "Vos rappels et messages d’encouragement apparaîtront ici.")
                } else {
                    ForEach(groupes, id: \.jour) { groupe in
                        Text(groupe.jour.titreRelatif)
                            .font(AppFont.subheadSemibold)
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.top, AppSpacing.s4)
                        ForEach(groupe.notifications) { ligne($0) }
                    }
                }
            }
            .padding(.horizontal, AppSpacing.s20)
            .padding(.top, AppSpacing.s8)
            .padding(.bottom, AppSpacing.s24)
        }
        .background(AppColor.bgApp)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink {
                    ReglagesNotificationsView()
                } label: {
                    Text("Réglages ›")
                        .font(AppFont.footnoteSemibold)
                        .foregroundStyle(AppColor.textBrand)
                }
            }
            if notifications.nombreNonLues > 0 {
                ToolbarItem(placement: .secondaryAction) {
                    Button("Tout marquer comme lu") {
                        Task { await notifications.toutMarquerCommeLu() }
                    }
                }
            }
        }
    }

    private func ligne(_ notification: AppNotification) -> some View {
        Button {
            Task { await notifications.marquerCommeLue(notification) }
        } label: {
            HStack(alignment: .top, spacing: AppSpacing.s12) {
                Image(systemName: notification.type.icone)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(notification.type.accent.icone)
                    .frame(width: 40, height: 40)
                    .background(notification.type.accent.fond, in: RoundedRectangle(cornerRadius: AppRadius.md))
                VStack(alignment: .leading, spacing: AppSpacing.s4) {
                    HStack(spacing: AppSpacing.s8) {
                        Text(notification.titre)
                            .font(AppFont.subheadSemibold)
                            .foregroundStyle(AppColor.textPrimary)
                        if !notification.estLue {
                            Circle().fill(AppColor.bgBrand).frame(width: 8, height: 8)
                        }
                    }
                    Text(notification.message)
                        .font(AppFont.footnote)
                        .foregroundStyle(AppColor.textSecondary)
                        .multilineTextAlignment(.leading)
                    Text(horodatage(notification.dateEnvoi))
                        .font(AppFont.captionSmall)
                        .foregroundStyle(AppColor.textTertiary)
                }
                Spacer(minLength: 0)
            }
            .padding(AppSpacing.s12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(.plain)
    }

    private func horodatage(_ date: Date) -> String {
        let francais = Locale(identifier: "fr_FR")
        if Calendar.current.isDateInToday(date) {
            let minutes = Int(Date.now.timeIntervalSince(date) / 60)
            if minutes < 1 { return "À l’instant" }
            if minutes < 60 { return "Il y a \(minutes) min" }
            return date.formatted(.dateTime.hour().minute().locale(francais))
        }
        return date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated).locale(francais))
            .premiereLettreEnMajuscule
    }
}
