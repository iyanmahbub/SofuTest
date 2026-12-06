//
//  CertificatesInfoView.swift
//  RyukSign
//
//  Created by samara on 20.04.2025.
//

import SwiftUI
import NimbleViews
import Zsign
import CoreData

// MARK: - View
struct CertificatesInfoView: View {
	@Environment(\.dismiss) var dismiss
	@State var data: Certificate?
    @State private var leafExpiry: Date?
    @State private var leafOrganization = "Unknown"
    @State private var leafName = "Unknown"
    @State private var resign: AnyApp?
    @AppStorage(Storage.selectedCertificateKey) private var selected = ""
    @FetchRequest(entity: Signed.entity(), sortDescriptors: [NSSortDescriptor(keyPath: \Signed.date, ascending: false)]) private var signed: FetchedResults<Signed>
	
	var cert: CertificatePair
	
	// MARK: Body
    var body: some View {
		NBNavigationView(cert.nickname ?? "", displayMode: .inline) {
			Form {
                CertificateOCSPSection(certificate: cert)
                Section("Default Identity") {
                    if selected == cert.uuid { Label("Default certificate", systemImage: "checkmark.seal.fill").foregroundStyle(Color.accentColor) }
                    else { Button("Use as Default") { selected = cert.uuid ?? "" } }
                    Text("Existing per-app certificate continuity takes precedence during automatic updates when enabled. Changing the default does not migrate app pins.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Recovery") {
                    NavigationLink("Self-Heal & Certificate Continuity") { List { BatSignPolicySection() }.navigationTitle("Recovery") }
                }
                Section("Bound Library Apps") {
                    let bound = signed.filter { $0.certificate?.objectID == cert.objectID }
                    if bound.isEmpty { Text("No signed Library apps reference this certificate.").foregroundStyle(.secondary) }
                    ForEach(bound, id: \.objectID) { app in
                        VStack(alignment: .leading) {
                            Text(app.name ?? "App")
                            Text(app.identifier ?? "Unknown identifier").font(.caption).foregroundStyle(.secondary)
                            Button("Review & Re-sign", systemImage: "signature") { resign = AnyApp(base: app) }
                        }
                    }
                    Text("Re-sign opens the normal identity and compatibility review. For revoked/expiring identities choose a valid compatible replacement. This does not silently renew or install, and cannot guarantee app data or keychain continuity.").font(.caption).foregroundStyle(.secondary)
                }
				Section {} header: {
					Image("Cert")
						.resizable()
						.scaledToFit()
						.frame(width: 107, height: 107)
						.frame(maxWidth: .infinity, alignment: .center)
				}
				
				if let data {
					_infoSection(data: data)
					_entitlementsSection(data: data)
					_miscSection(data: data)
				}
				
				Section {
					Button(.localized("Open in Files"), systemImage: "folder") {
						UIApplication.open(Storage.shared.getUuidDirectory(for: cert)!.toSharedDocumentsURL()!)
					}
				}
			}
			.toolbar {
				NBToolbarButton(role: .close)
			}
		}
        .sheet(item: $resign) { SigningView(app: $0.base) }
        .task(id: cert.uuid) {
            guard let key = Storage.shared.getFile(.certificate, from: cert) else { return }
            let password = cert.password ?? ""
            let facts = await Task.detached(priority: .utility) { () -> (Date?, String, String) in
                guard let der = ODCertificateLoader.leafCertificate(p12: key, password: password), let leaf = try? ODX509(der: der) else { return (nil, "Unknown", "Unknown") }
                var organization = "Unknown"
                if let name = try? ODDER.root(leaf.subjectNameDER) {
                    for set in name.children {
                        for attribute in set.children where attribute.children.count >= 2 {
                            if ODDER.oidString(attribute.children[0]) == "2.5.4.10" {
                                organization = String(data: attribute.children[1].value, encoding: .utf8) ?? "Unknown"
                            }
                        }
                    }
                }
                return (leaf.notAfter, organization, leaf.commonName ?? "Unknown")
            }.value
            leafExpiry = facts.0; leafOrganization = facts.1; leafName = facts.2
        }
		.onAppear {
			data = Storage.shared.getProvisionFileDecoded(for: cert)
		}
    }
}

// MARK: - Extension: View
extension CertificatesInfoView {
	@ViewBuilder
	private func _infoSection(data: Certificate) -> some View {
		NBSection(.localized("Info")) {
			_info(.localized("Name"), description: data.Name)
			_info(.localized("AppID Name"), description: data.AppIDName)
			_info(.localized("Team Name"), description: data.TeamName)
            _info("Team ID", description: data.TeamIdentifier.joined(separator: ", "))
            _info("Certificate Subject", description: leafName)
            _info("Certificate Organization", description: leafOrganization)
            let development = data.Entitlements?["get-task-allow"]?.value as? Bool == true
            _info("Profile Type", description: development ? "Development" : data.ProvisionsAllDevices == true ? "Enterprise" : "Distribution")
            Text("Type above is inferred from profile grants, not a verified certificate policy classification.").font(.caption).foregroundStyle(.secondary)
            TimelineView(.periodic(from: .now, by: 60)) { _ in
                VStack(alignment: .leading, spacing: 4) {
                    Text("Profile expiry: " + data.ExpirationDate.formatted())
                    Text(data.ExpirationDate, style: .relative)
                    if let leafExpiry {
                        Text("Certificate expiry: " + leafExpiry.formatted())
                        Text(leafExpiry, style: .relative)
                    } else { Text("Certificate expiry unknown") }
                }.font(.caption)
            }
		}
		
		Section {
			_info(.localized("Expires"), description: data.ExpirationDate.expirationInfo().formatted)
				.foregroundStyle(data.ExpirationDate.expirationInfo().color)
			
			_info(.localized("Saved Revoked Flag"), description: cert.revoked ? .localized("Yes") : .localized("No"))
			
			if let ppq = data.PPQCheck {
				_info(.localized("PPQCheck"), description: ppq ? "✓" : "✗")
			}
		}
	}
	
	@ViewBuilder
	private func _entitlementsSection(data: Certificate) -> some View {
		if let entitlements = data.Entitlements {
            if let groups = entitlements["com.apple.security.application-groups"]?.value as? [String] {
                Section("Authorized App Groups") {
                    ForEach(groups, id: \.self) { Text($0).font(.caption).textSelection(.enabled) }
                    if groups.isEmpty { Text("None listed") }
                }
            }
			Section {
				NavigationLink(.localized("View Entitlements")) {
					CertificatesInfoEntitlementView(entitlements: entitlements)
				}
			}
		}
	}
	
	@ViewBuilder
	private func _miscSection(data: Certificate) -> some View {
		NBSection(.localized("Misc")) {
			_disclosure(.localized("Platform"), keys: data.Platform)
			
			if let all = data.ProvisionsAllDevices {
				_info(.localized("Provision All Devices"), description: all.description)
			}
			
			if let devices = data.ProvisionedDevices {
				_disclosure(.localized("Provisioned Devices"), keys: devices)
			}
			
			_disclosure(.localized("Team Identifiers"), keys: data.TeamIdentifier)
			
			if let prefix = data.ApplicationIdentifierPrefix{
				_disclosure(.localized("Identifier Prefix"), keys: prefix)
			}
		}
	}
	
	@ViewBuilder
	private func _info(_ title: String, description: String) -> some View {
		LabeledContent(title) {
			Text(description)
		}
		.copyableText(description)
	}
	
	@ViewBuilder
	private func _disclosure(_ title: String, keys: [String]) -> some View {
		DisclosureGroup(title) {
			ForEach(keys, id: \.self) { key in
				Text(key)
					.foregroundStyle(.secondary)
					.copyableText(key)
			}
		}
	}
}
