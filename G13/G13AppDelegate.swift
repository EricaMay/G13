// =============================================================
//  G13AppDelegate.swift
//  Dock activation and application lifecycle hooks.
// =============================================================

import AppKit

extension Notification.Name {
    static let g13ShowSettingsRequested = Notification.Name("g13ShowSettingsRequested")
}

@MainActor
final class G13AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Match normal macOS app behavior: launching from the Dock or Finder
        // presents the app's primary window.
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .g13ShowSettingsRequested, object: nil)
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        NotificationCenter.default.post(name: .g13ShowSettingsRequested, object: nil)
        return true
    }
}
