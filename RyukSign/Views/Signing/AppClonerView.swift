//
//  AppClonerView.swift
//  RyukSign
//
//  Built-in App Cloner inspired by BatSign (8yy/BatSign).
//

import SwiftUI

struct AppClonerView: View {
	@Environment(\.dismiss) private var dismiss

	let originalName: String
	let originalBundleID: String
	let onClone: (_ clonedName: String, _ clonedBundleID: String, _ applyBadge: Bool) -> Void

	@State private var clonedName: String
	@State private var bundleSuffix: String
	@State private var applyCloneBadge = true

	init(
		originalName: String,
		originalBundleID: String,
		cloneIndex: Int = 1,
		onClone: @escaping (_ clonedName: String, _ clonedBundleID: String, _ applyBadge: Bool) -> Void
	) {
		self.originalName = originalName
		self.originalBundleID = originalBundleID
		self.onClone = onClone
		_clonedName = State(initialValue: "\(originalName) Clone")
		_bundleSuffix = State(initialValue: "clone\(cloneIndex)")
	}

	private var resultingBundleID: String {
		let cleanSuffix = bundleSuffix
			.trimmingCharacters(in: .whitespacesAndNewlines)
			.replacingOccurrences(of: " ", with: "")
		return cleanSuffix.isEmpty ? originalBundleID : "\(originalBundleID).\(cleanSuffix)"
	}

	var body: some View {
		NavigationStack {
			Form {
				Section(.localized("Original App")) {
					LabeledContent(.localized("Name"), value: originalName)
					LabeledContent(.localized("Bundle ID"), value: originalBundleID)
				}

				Section(.localized("Clone Configuration")) {
					TextField(.localized("Cloned Display Name"), text: $clonedName)
					TextField(.localized("Bundle ID Suffix"), text: $bundleSuffix)
						.textInputAutocapitalization(.never)
						.autocorrectionDisabled()
					LabeledContent(.localized("Resulting Bundle ID"), value: resultingBundleID)
						.font(.footnote)
					Toggle(.localized("Add Clone Badge to Icon"), isOn: $applyCloneBadge)
				}
			}
			.navigationTitle(.localized("Clone App"))
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button(.localized("Cancel")) { dismiss() }
				}
				ToolbarItem(placement: .confirmationAction) {
					Button(.localized("Clone")) {
						let finalName = clonedName.trimmingCharacters(in: .whitespacesAndNewlines)
						onClone(finalName.isEmpty ? "\(originalName) Clone" : finalName, resultingBundleID, applyCloneBadge)
						dismiss()
					}
					.disabled(resultingBundleID == originalBundleID)
				}
			}
		}
	}
}
