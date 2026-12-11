//
//  ContentView.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct RootView: View {
    @Environment(SessionStore.self) private var session
    @State private var restaurationEnCours = true

    var body: some View {
        Group {
            if restaurationEnCours {
                ProgressView() 
            } else if !session.estConnecte {
                ConnexionView()
            } else if !session.onboardingTermine {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .task {
            await session.restaurer()
            restaurationEnCours = false
        }
    }
}

#Preview {
    RootView()
        .environment(SessionStore())
        .environment(ObjectifStore())
        .environment(JournalStore())
        .environment(NotificationStore())
        .environment(ToastCenter())
}
