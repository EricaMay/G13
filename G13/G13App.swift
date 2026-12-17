// =============================================================
//  G13App.swift
//  App entry point -- menu bar application
// =============================================================

import SwiftUI

@main
struct G13App: App {
    @StateObject private var controller = G13Controller()

    var body: some Scene {
        MenuBarExtra("G13", systemImage: "gamecontroller.fill") {
            MenuBarView(controller: controller)
        }
    }
}
