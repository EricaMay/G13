// =============================================================
//  MenuBarView.swift
//  Drop-down menu in the macOS menu bar
// =============================================================

import SwiftUI

struct MenuBarView: View {
    let controller: G13Controller
    @ObservedObject var device: G13Device
    @ObservedObject var keyMapper: KeyMapper
    @ObservedObject var profileManager: ProfileManager

    init(controller: G13Controller) {
        self.controller = controller
        self.device = controller.device
        self.keyMapper = controller.keyMapper
        self.profileManager = controller.profileManager
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Connection status
            HStack {
                Circle()
                    .fill(device.isConnected ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(device.isConnected ? "G13 connected" : "G13 disconnected")
            }

            HStack {
                Circle()
                    .fill(keyMapper.hasAccessibility ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(keyMapper.hasAccessibility ? "Key remapping active" : "Accessibility required")
            }

            Divider()

            // Profile selector
            Text("Profile").font(.caption).foregroundColor(.secondary)
            ForEach(Array(profileManager.profiles.enumerated()), id: \.element.id) { index, profile in
                Button(action: {
                    switchProfile(index)
                }) {
                    HStack {
                        if index == profileManager.activeProfileIndex {
                            Image(systemName: "checkmark")
                        }
                        Text(profile.name)
                        if index < 3 {
                            Spacer()
                            Text("M\(index + 1)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Divider()

            // Backlight presets
            Text("Backlight").font(.caption).foregroundColor(.secondary)
            Button("Red")    { setColor(255, 0, 0) }
            Button("Green")  { setColor(0, 255, 0) }
            Button("Blue")   { setColor(0, 80, 255) }
            Button("White")  { setColor(255, 255, 255) }
            Button("Purple") { setColor(128, 0, 255) }

            Divider()

            Button("Settings...") {
                showSettingsWindow()
            }
            .keyboardShortcut(",", modifiers: .command)

            Divider()

            Button("Quit G13") {
                controller.stop()
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
        .padding(8)
    }

    private func switchProfile(_ index: Int) {
        controller.switchProfile(index)
    }

    private func setColor(_ r: UInt8, _ g: UInt8, _ b: UInt8) {
        controller.setBacklightColor(red: r, green: g, blue: b)
    }

    private func showSettingsWindow() {
        SettingsWindowController.shared.show(
            device: device,
            keyMapper: keyMapper,
            profileManager: profileManager
        )
    }
}
