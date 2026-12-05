// SPDX-License-Identifier: GPL-3.0-or-later
// The unified CertificatesHubView already lives in Modular/HomeDashboardView.swift.
// Keep that implementation and its pair-membership review intact: this is an additive entry point.
import SwiftUI

extension CertificatesHubView {
    static func unifiedRoot() -> some View { CertificatesHubView() }
}
