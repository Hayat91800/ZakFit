//
//  ZakFitApp.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

@main
struct ZakFitApp: App {
    @State private var session = SessionStore()
    @State private var objectifStore = ObjectifStore()
    @State private var journal = JournalStore()
    @State private var notifications = NotificationStore()
    @State private var toast = ToastCenter()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .environment(objectifStore)
                .environment(journal)
                .environment(notifications)
                .environment(toast)
        }
    }
}
