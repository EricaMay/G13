// =============================================================
//  G13Controller.swift
//  Application lifecycle and coordination for the G13.
// =============================================================

import Foundation
import Combine

@MainActor
final class G13Controller: ObservableObject {
    let device: G13Device
    let keyMapper: KeyMapper
    let profileManager: ProfileManager
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.device = G13Device()
        self.keyMapper = KeyMapper()
        self.profileManager = ProfileManager()

        setupCallbacks()
        setupApplicationEvents()
        keyMapper.checkAccessibility()
        device.startMonitoring()
    }

    func stop() {
        keyMapper.releaseAllInputs()
        device.stopMonitoring()
    }

    func switchProfile(_ index: Int) {
        // A mapping can change while a physical key is still held. Release the
        // old mapping first so the corresponding macOS key cannot get stuck.
        keyMapper.releaseAllInputs()
        profileManager.switchToProfile(at: index)
        applyActiveProfile()
        updateLCDStatus()
    }

    func setBacklightColor(red: UInt8, green: UInt8, blue: UInt8) {
        device.setBacklightColor(red: red, green: green, blue: blue)
        profileManager.backlightR = red
        profileManager.backlightG = green
        profileManager.backlightB = blue
    }

    private func setupApplicationEvents() {
        NotificationCenter.default.publisher(for: .g13ShowSettingsRequested)
            .sink { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    SettingsWindowController.shared.show(
                        device: self.device,
                        keyMapper: self.keyMapper,
                        profileManager: self.profileManager
                    )
                }
            }
            .store(in: &cancellables)
    }

    private func setupCallbacks() {
        device.onDeviceConnected = { [weak self] in
            guard let self else { return }
            applyActiveProfile()
            updateLCDStatus()
        }

        device.onDeviceDisconnected = { [weak self] in
            self?.keyMapper.releaseAllInputs()
            print("[G13Controller] G13 disconnected, waiting for reconnection...")
        }

        device.onKeyChanged = { [weak self] name, isPressed in
            guard let self else { return }

            if !keyMapper.hasAccessibility {
                keyMapper.checkAccessibility()
            }
            keyMapper.handleKey(
                name: name,
                isPressed: isPressed,
                mapping: profileManager.keyMapping
            )

            guard isPressed else { return }
            switch name {
            case "M1":
                if !profileManager.profiles.isEmpty { switchProfile(0) }
            case "M2":
                if profileManager.profiles.count > 1 { switchProfile(1) }
            case "M3":
                if profileManager.profiles.count > 2 { switchProfile(2) }
            default:
                break
            }
        }

        device.onJoystickChanged = { [weak self] x, y in
            guard let self else { return }
            keyMapper.handleJoystickArrows(
                x: x,
                y: y,
                deadzone: profileManager.joystickDeadzone,
                mapping: profileManager.joystickMapping
            )
        }
    }

    private func applyActiveProfile() {
        device.setBacklightColor(
            red: profileManager.backlightR,
            green: profileManager.backlightG,
            blue: profileManager.backlightB
        )

        let mLED: UInt8
        switch profileManager.activeProfileIndex {
        case 0: mLED = 0x01
        case 1: mLED = 0x02
        case 2: mLED = 0x04
        default: mLED = 0x00
        }
        device.setMLEDs(mLED)
    }

    private func updateLCDStatus() {
        device.lcd.clear()
        device.lcd.drawRect(x: 0, y: 0, width: G13LCD.width, height: G13LCD.height)
        device.lcd.drawText("G13", x: 2, y: 2)
        device.lcd.drawHLine(y: 10)
        device.lcd.drawText(String(profileManager.activeProfileName.prefix(24)), x: 2, y: 14)

        let number = "[\(profileManager.activeProfileIndex + 1)/\(profileManager.profiles.count)]"
        device.lcd.drawText(number, x: 2, y: 26)
        device.updateLCD()
    }
}
