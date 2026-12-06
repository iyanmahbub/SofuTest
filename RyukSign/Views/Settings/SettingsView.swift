//
//  SettingsView.swift
//  RyukSign
//
//  Created by samara on 10.04.2025.
//

import SwiftUI
import CoreData
import NimbleViews
import UIKit
import Darwin
import IDeviceSwift

// MARK: - View
struct SettingsView: View {
    @AppStorage(Storage.selectedCertificateKey) private var _storedSelectedCert: String = ""
    @ObservedObject private var appleID = ODAppleIDManager.shared
    @ObservedObject private var _selfUpdate = SelfUpdateManager.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var _sizeClass

    // MARK: Fetch
    @FetchRequest(
        entity: CertificatePair.entity(),
        sortDescriptors: CertificatePair.sortDescriptors,
        animation: .snappy
    ) private var _certificates: FetchedResults<CertificatePair>

    private var selectedCertificate: CertificatePair? {
        _certificates.selected(_storedSelectedCert)
    }

    private let _donationsUrl = "https://buymeacoffee.com/axryuk"
    private let _githubUrl = "https://github.com/iyanmahbub/SofuTest"

    @State private var _search = ""
    @State private var _route: SettingsRoute? = SettingsRoute(page: .about)

    private var _pageMatches: [SettingsPage] {
        SettingsPage.allCases.filter { page in ([page.title] + page.searchKeywords).contains { $0.localizedCaseInsensitiveContains(_search) } }
    }

    private var _settingMatches: [(page: SettingsPage, title: String)] {
        SettingsPage.allCases.flatMap { page in
            page.settings
                .filter { $0.localizedCaseInsensitiveContains(_search) }
                .map { (page, $0) }
        }
    }
    
    // MARK: Body
    var body: some View {
        if _sizeClass == .regular {
            NavigationSplitView {
                _list
                    .navigationTitle(.localized("Settings"))
                    .navigationSplitViewColumnWidth(min: 300, ideal: 360, max: 420)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            } detail: {
                NavigationStack {
                    if let route = _route { _destination(route) }
                }
                .id(_route)
            }
            .onChange(of: _route) { _ in UIApplication.shared.endEditing() }
        } else {
            NBNavigationView(.localized("Settings")) {
                _list
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
                    .navigationDestination(for: SettingsRoute.self, destination: _destination)
            }
        }
    }

    private var _list: some View {
        List(selection: _sizeClass == .regular ? $_route : nil) {
            if _search.isEmpty {
                _sections()
            } else {
                _results()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 16) }
        .listStyle(.insetGrouped)
        .searchable(text: $_search, placement: _sizeClass == .regular ? .navigationBarDrawer(displayMode: .always) : .automatic)
        .overlay {
            if !_search.isEmpty && _pageMatches.isEmpty && _settingMatches.isEmpty {
                NBContentUnavailable(
                    .localized("No Results"),
                    systemImage: "magnifyingglass",
                    description: .localized("No settings match your search.")
                )
            }
        }
    }
}

// MARK: - View extension
extension SettingsView {
    @ViewBuilder
    private func _sections() -> some View {
        Section("Account") { NavigationLink { ODAppleIDView() } label: { HStack { SofuAccountAvatar(); VStack(alignment: .leading) { Text("Apple ID & Accounts").font(.headline); Text(appleID.account?.displayName ?? "Sign in to SufoStore").font(.caption) } } } }
        #if !NIGHTLY && !DEBUG
        SettingsDonationCellView(site: _donationsUrl)
        #endif

        _feedback()

        NBSection(.localized("General")) {
            _link(.appearance)
            _link(.appIcon)
            _link(.tabBar)
            _link(.notifications)
            _link(.haptics)
            _link(.networkTrust)
            Toggle(isOn: Binding(
                get: { UserDefaults.standard.bool(forKey: "SofuTest.useNovaDNSDynamic") },
                set: { UserDefaults.standard.set($0, forKey: "SofuTest.useNovaDNSDynamic") }
            )) { Label("Dynamic DNS", systemImage: "network") }
            DNSProtectionBannerView()
            _link(.githubTokens)
            _link(.security)
            NavigationLink {
                ActivityTimelineView()
            } label: {
                Label(.localized("Activity Timeline"), systemImage: "clock.arrow.circlepath")
            }
            NavigationLink { PeerWiFiInstallView() } label: { Label("Set Up a Friend", systemImage: "person.2") }
            NavigationLink { DeviceUDIDSheet() } label: { Label("Device UDID", systemImage: "iphone") }
            NavigationLink {
                LocationSpooferView()
            } label: {
                Label(.localized("Location Spoofer"), systemImage: "location.fill")
            }
            TextField(
                .localized("Custom HTTPS Server (My Server)"),
                text: Binding(
                    get: { S3BucketInstallService.customHTTPSServerURL },
                    set: { S3BucketInstallService.customHTTPSServerURL = $0 }
                )
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            TextField(
                .localized("Custom Plist Server URL"),
                text: Binding(
                    get: { UserDefaults.standard.string(forKey: "SofuTest.customPlistServerURL") ?? "https://api.palera.in" },
                    set: { UserDefaults.standard.set($0, forKey: "SofuTest.customPlistServerURL") }
                )
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            Toggle(isOn: Binding(
                get: { AppLockManager.shared.isAppLockEnabled },
                set: { AppLockManager.shared.isAppLockEnabled = $0 }
            )) { Label("App Lock", systemImage: "lock.shield") }
            Toggle(.localized("Auto-Open IPA Picker on Launch"), isOn: Binding(
                get: { UserDefaults.standard.bool(forKey: "SofuTest.autoOpenPickerOnLaunch") },
                set: { UserDefaults.standard.set($0, forKey: "SofuTest.autoOpenPickerOnLaunch") }
            ))
            Toggle(.localized("Auto-Close Installation Panel"), isOn: Binding(
                get: { UserDefaults.standard.bool(forKey: "SofuTest.autoCloseInstallPanel") },
                set: { UserDefaults.standard.set($0, forKey: "SofuTest.autoCloseInstallPanel") }
            ))
        }

        SofuAutomationSettingsSection()

        NBSection(.localized("Certificates")) {
            if let cert = selectedCertificate {
                CertificatesCellView(cert: cert)
            } else {
                Text(.localized("No Certificate"))
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            _link(.certificates)
        } footer: {
            Text(.localized("Add and manage certificates used for signing applications."))
        }

        NBSection(.localized("Signing & Runtime")) {
            SigningEngineControls()
            _link(.signingOptions)
            _link(.tweaks)
            _link(.installation)
            NavigationLink { SelfBootstrapView() } label: { Label("On-Device Pairing & Loopback Tunnel", systemImage: "network.badge.shield.half.filled") }
            NavigationLink { List { LiveContainerSectionView() }.navigationTitle("Container") } label: { Label("Container Settings", systemImage: "shippingbox") }
            NavigationLink { SelfBootstrapView() } label: { Label("JIT Enabler", systemImage: "bolt") }
            NavigationLink { SofuSlimmerSettingsView() } label: { Label("IPA Slimmer", systemImage: "archivebox") }
        }

        NBSection(.localized("Sources & Updates")) {
            _link(.sources)
            _link(.appUpdates)
            _link(.downloads)
            _link(.selfUpdates)
        }

        _files()

        NBSection(.localized("Data")) {
            _link(.storage)
            _link(.originals)
            _link(.automation)
            _link(.backup)
            NavigationLink { SofuDocumentsBackupView() } label: { Label("Documents Snapshots", systemImage: "doc.on.doc") }
            _link(.logs)
            _link(.reset)
        }
    }

    @ViewBuilder
    private func _results() -> some View {
        if !_pageMatches.isEmpty {
            Section {
                ForEach(_pageMatches, id: \.self) { _link($0) }
            }
        }
        if !_settingMatches.isEmpty {
            Section {
                ForEach(Array(_settingMatches.enumerated()), id: \.offset) { _, match in
                    NavigationLink(value: SettingsRoute(page: match.page, focus: match.title)) {
                        Label {
                            NBTitleWithSubtitleView(title: match.title, subtitle: match.page.title)
                        } icon: {
                            Image(systemName: match.page.systemImage)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func _destination(_ route: SettingsRoute) -> some View {
        Group {
            if let focus = route.focus {
                SettingsFocusedPage(page: route.page, focus: focus)
            } else {
                route.page.destination
            }
        }
        .frame(maxWidth: _sizeClass == .regular ? 960 : .infinity)
        .frame(maxWidth: .infinity)
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func _link(_ page: SettingsPage) -> some View {
        NavigationLink(value: SettingsRoute(page: page)) {
            HStack {
                Label {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(page.title)
                        if let subtitle = _statusSubtitle(page) { Text(subtitle).font(.caption).foregroundStyle(.secondary) }
                    }
                } icon: { NBIconBadge(page.systemImage) }
                if page == .selfUpdates && _selfUpdate.available != nil {
                    Spacer()
                    Circle().fill(Color.accentColor).frame(width: 8, height: 8)
                }
            }
        }
    }

    private func _statusSubtitle(_ page: SettingsPage) -> String? {
        switch page {
        case .certificates: return "\(_certificates.count) imported · \(selectedCertificate == nil ? "no selected certificate" : "certificate selected")"
        case .selfUpdates: return _selfUpdate.available == nil ? "Check releases · " + SelfUpdateManager.installedReleaseVersion : "Update available"
        case .originals: return "Retained IPA budget & recovery"
        case .networkTrust: return "NovaDNS · local OCSP · Anisette diagnostics"
        default: return nil
        }
    }

    @ViewBuilder
    private func _feedback() -> some View {
        Section("About") {
            NavigationLink { SofuIntegrationNotesView() } label: { Label("Licenses & Capabilities", systemImage: "doc.text") }
            NavigationLink(value: SettingsRoute(page: .about)) {
                Label {
                    Text(verbatim: .localized("About %@", arguments: Bundle.main.name))
                } icon: {
					FRAppIconView(size: 23)
                }
            }
            
            Button(.localized("Submit Feedback"), systemImage: "safari") {
				let bugAction: UIAlertAction = .init(title: .localized("Bug Report"), style: .default) { _ in
					UIApplication.open(_makeGitHubIssueURL(url: _githubUrl))
				}
				
				let chooseAction: UIAlertAction = .init(title: .localized("Other"), style: .default) { _ in
					UIApplication.open(URL(string: "\(_githubUrl)/issues/new/choose")!)
				}
				
				UIAlertController.showAlertWithCancel(
					title: .localized("Submit Feedback"),
					message: nil,
					actions: [bugAction, chooseAction]
				)
            }
            Button(.localized("GitHub Repository"), systemImage: "safari") {
                UIApplication.open(_githubUrl)
            }
        }
    }
    
    @ViewBuilder
    private func _files() -> some View {
        NBSection(.localized("Files")) {
            _link(.filesCompression)
            _link(.webManager)
            NavigationLink { InAppFileManagerView() } label: { Label("In-App File Browser", systemImage: "folder") }
            Menu {
                Button(.localized("Open Documents"), systemImage: "folder") {
                    UIApplication.open(URL.documentsDirectory.toSharedDocumentsURL()!)
                }
                Button(.localized("Open Archives"), systemImage: "archivebox") {
                    UIApplication.open(FileManager.default.archives.toSharedDocumentsURL()!)
                }
                Button(.localized("Open Certificates"), systemImage: "checkmark.seal") {
                    UIApplication.open(FileManager.default.certificates.toSharedDocumentsURL()!)
                }
            } label: {
                Label(.localized("Open in Files"), systemImage: "folder")
            }
        }
    }
    
    private func _makeGitHubIssueURL(url: String) -> String {
        var configurationSection = "### App Configuration:\n"
		
        switch UserDefaults.standard.integer(forKey: "Feather.installationMethod") {
        case 0: // Server
            let serverMethod = UserDefaults.standard.integer(forKey: "Feather.serverMethod")
            let ipFix = UserDefaults.standard.bool(forKey: "Feather.ipFix")
            let serverType = (serverMethod == 0) ? "Fully Local" : "Semi Local"
            configurationSection += "- Install method: `Server`\n"
            configurationSection += "  - Server type: `\(serverType)`\n"
            configurationSection += "  - IP Fix: `\(ipFix)`\n"
        case 1: // idevice
            let pairingPath = HeartbeatManager.pairingFile()
            let pairingExists = FileManager.default.fileExists(atPath: pairingPath)
            let pairingStatus = pairingExists ? "`Present`" : "`Not Present`"
            configurationSection += "- Install method: `idevice`\n"
            configurationSection += "  - Pairing file: \(pairingStatus)\n"
        default:
            configurationSection += "- Install method: `Unknown`\n"
        }
        
        let body = """
		### Device Information
		- Device: `\(MobileGestalt().getStringForName("PhysicalHardwareNameString") ?? "Unknown")`
		- iOS Version: `\(UIDevice.current.systemVersion)`
		- App Version: `\(Bundle.main.version)`
		- Build / Release Revision: `\(SelfUpdateManager.installedReleaseVersion)`
		- Build Number: `\(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown")`
		
		\(configurationSection)
		
		### Issue Description
		<!-- Describe your issue here -->
		
		### Steps to Reproduce
		1. 
		2. 
		3. 
		
		### Expected Behavior
		
		### Actual Behavior
		"""
        var components = URLComponents(string: url + "/issues/new")!
        components.queryItems = [URLQueryItem(name: "title", value: "[Bug] Describe the problem"), URLQueryItem(name: "body", value: body)]
        return components.url!.absoluteString
    }
}
