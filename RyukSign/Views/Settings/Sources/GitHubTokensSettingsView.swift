//
//  GitHubTokensSettingsView.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import SwiftUI
import NimbleViews

struct GitHubTokensSettingsView: View {
    @ObservedObject private var _manager = GitHubTokenManager.shared
    @State private var _newLabel = ""
    @State private var _newToken = ""

    var body: some View {
        List {
            NBSection(.localized("Add Token")) {
                TextField(.localized("Label (e.g. Personal)"), text: $_newLabel)
                SecureField(.localized("ghp_..."), text: $_newToken)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button(.localized("Save Token")) {
                    _manager.addToken(label: _newLabel, secret: _newToken)
                    _newLabel = ""
                    _newToken = ""
                }
                .disabled(_newToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            NBSection(.localized("Saved Tokens")) {
                if _manager.tokens.isEmpty {
                    Text(.localized("No GitHub tokens saved."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(_manager.tokens) { entry in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.label)
                                    .font(.subheadline.weight(.medium))
                                Text(entry.createdAt, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if _manager.defaultTokenID == entry.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.tint)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            _manager.defaultTokenID = entry.id
                        }
                    }
                    .onDelete { indexSet in
                        for idx in indexSet {
                            _manager.removeToken(id: _manager.tokens[idx].id)
                        }
                    }
                }
            } footer: {
                Text(.localized("Tokens are stored securely in Keychain and used for GitHub Releases and Actions artifact downloads."))
            }
        }
        .navigationTitle(.localized("GitHub Tokens"))
    }
}
