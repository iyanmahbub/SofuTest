//
//  InstallationView.swift
//  RyukSign
//
//  Created by samara on 3.06.2025.
//

import SwiftUI
import NimbleViews

// MARK: - View
struct InstallationView: View {
	@AppStorage("Feather.installationMethod") private var _installationMethod: Int = 0
	@AppStorage("SofuTest.customManifestEndpoint") private var customManifest = ""
	@State private var _showMethodChangedAlert = false

	private let _installationMethods: [String] = [
		.localized("Server"),
		.localized("idevice")
	]
	
	// MARK: Body
    var body: some View {
		NBList(.localized("Installation")) {
            Section("Custom HTTPS Manifest Fallback") {
                TextField("https://your-host.example/genPlist", text: $customManifest)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                if !customManifest.isEmpty && ManifestService.validatedEndpoint(customManifest) == nil {
                    Text("Enter an HTTPS endpoint without credentials, query or fragment.").foregroundStyle(.secondary)
                }
                Text("Used after default manifest providers fail. Must implement the same genPlist query protocol. Receives app name, bundle ID, version and the temporary payload URL. Use only a trusted host. No IPA upload is performed; this cannot repair blocked local payload access.").font(.caption).foregroundStyle(.secondary)
            }
            Section("Packaging") {
                NavigationLink("Fast Packaging & Compression") { FilesCompressionView() }
            }
            Section("Library Search") {
                Toggle("Index Library in Spotlight", isOn: Binding(
                    get: { UserDefaults.standard.bool(forKey: "SofuTest.spotlightLibrary") },
                    set: { UserDefaults.standard.set($0, forKey: "SofuTest.spotlightLibrary") }))
                Text("Shares app names, identifiers and versions with the on-device system index. Off by default. Enabling app lock removes this index; Spotlight results open the Library, never install automatically.").font(.caption).foregroundStyle(.secondary)
            }
            Section("Import & Install Automation") {
                automationToggle("Open IPA Picker on Launch", key: "SofuTest.autoOpenPickerOnLaunch")
                automationToggle("Open IPA Picker on Reopen", key: "SofuTest.autoOpenPickerOnReopen")
                automationToggle("Open IPA Picker After Install", key: "SofuTest.autoOpenPickerAfterInstall")
                automationToggle("Auto-Close Installation Panel", key: "SofuTest.autoCloseInstallPanel")
                automationToggle("Minimize After Install Prompt", key: "SofuTest.minimizeAfterInstallPrompt")
            }
			Section {
				Picker(.localized("Installation Type"), systemImage: "arrow.down.app", selection: $_installationMethod) {
					ForEach(_installationMethods.indices, id: \.description) { index in
						Text(_installationMethods[index]).tag(index)
					}
				}
				.settingsAnchor(.localized("Installation Type"))
			} footer: {
				Text(.localized("Server (Recommended):\nUses a locally hosted server and itms-services:// to install applications.\n\nIDevice (advanced):\nUses a VPN and a pairing file. Writes to AFC and manually calls installd, while monitoring install progress by using a callback\nAdvantage: It is very reliable, does not need SSL certificates or a externally hosted server. Rather, works similarly to a computer."))
			}
			
			if _installationMethod == 0 {
				ServerView()
			} else if _installationMethod == 1 {
				TunnelView()
			}
		}
		.onChange(of: _installationMethod) { newValue in
			guard newValue == 1 else { return }
			_showMethodChangedAlert = true
		}
		.alert(.localized("Advanced Installation Method"), isPresented: $_showMethodChangedAlert) {
			Button(.localized("Switch Back"), role: .destructive) {
				_installationMethod = 0
			}
			Button(.localized("OK"), role: .cancel) {}
		} message: {
			Text(.localized("This installation method is intended for advanced users only!\n\nIt requires a VPN and a pairing file from a PC.\n\nIts recommended you go back to the server installation method."
			))
		}
		.animation(.default, value: _installationMethod)
    }
    private func automationToggle(_ title: String, key: String) -> some View {
        Toggle(title, isOn: Binding(
            get: { UserDefaults.standard.bool(forKey: key) },
            set: { UserDefaults.standard.set($0, forKey: key) }
        ))
    }

}
