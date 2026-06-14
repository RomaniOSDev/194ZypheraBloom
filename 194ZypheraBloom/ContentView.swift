//
//  ContentView.swift
//  194ZypheraBloom
//
//  Created by Roman on 5/29/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = AppStorage.shared

    var body: some View {
        Group {
            if store.hasSeenOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environmentObject(store)
        .preferredColorScheme(.dark)
        .onAppear {
            AppScreenBackgroundConfigurator.applyIfNeeded()
        }
    }
}

#Preview {
    ContentView()
}
