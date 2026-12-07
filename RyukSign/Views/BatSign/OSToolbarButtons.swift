//
//  OSToolbarButtons.swift
//  RyukSign
//
//  Unified Top-Right App Store Account & Updates Toolbar
//

import SwiftUI

struct OSTopRightToolbar: ToolbarContent {
    @Binding var showUpdatesSheet: Bool
    @Binding var showAccountSheet: Bool

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                showUpdatesSheet = true
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath.circle")
                    .font(.system(size: 18, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
            }
            .accessibilityLabel(.localized("Updates & Queue"))

            Button {
                showAccountSheet = true
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 20, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
            }
            .accessibilityLabel(.localized("Account & Settings"))
        }
    }
}

struct ODAccountSheetView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            SettingsView()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(.localized("Done")) {
                            dismiss()
                        }
                    }
                }
        }
    }
}
