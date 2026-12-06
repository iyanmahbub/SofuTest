//
//  CertificateCellView.swift
//  RyukSign
//
//  Created by samara on 16.04.2025.
//

import SwiftUI
import NimbleViews

// MARK: - View
struct CertificatesCellView: View {
	@State var data: Certificate?
	
	@ObservedObject var cert: CertificatePair
	
	// MARK: Body
	var body: some View {
		VStack(spacing: 6) {
            let title = cert.nickname ?? data?.Name ?? .localized("Unknown")

			NBTitleWithSubtitleView(
				title: title,
				subtitle: data?.AppIDName ?? .localized("Unknown")
			)
			
			_certInfoPill(data: cert)
		}
		.frame(height: 80)
		.contentTransition(.opacity)
		.frame(maxWidth: .infinity, alignment: .leading)
		.onAppear {
			withAnimation {
				data = Storage.shared.getProvisionFileDecoded(for: cert)
			}
		}
	}
}

// MARK: - Extension: View
extension CertificatesCellView {
	@ViewBuilder
	private func _certInfoPill(data: CertificatePair) -> some View {
		let pillItems = _buildPills(from: data)
		HStack(spacing: 6) {
			ForEach(pillItems.indices, id: \.hashValue) { index in
				let pill = pillItems[index]
				NBPillView(
					title: pill.title,
					icon: pill.icon,
					color: pill.color,
					index: index,
					count: pillItems.count
				)
			}
			if let expiration = cert.expiration {
				let remainingDays = max(0, Calendar.current.dateComponents([.day], from: Date(), to: expiration).day ?? 0)
				let totalDays: Double = remainingDays > 30 ? 365.0 : 30.0
				let progress = min(1.0, max(0.0, Double(remainingDays) / totalDays))
				let barColor: Color = remainingDays > 30 ? .green : (remainingDays >= 7 ? .orange : .red)
				ProgressView(value: progress)
					.tint(barColor)
					.scaleEffect(x: 1, y: 0.7, anchor: .center)
			}
		}
	}
	
	private func _buildPills(from cert: CertificatePair) -> [NBPillItem] {
		var pills: [NBPillItem] = []
        if self.data?.Entitlements?["get-task-allow"]?.value as? Bool == true {
            pills.append(NBPillItem(title: .localized("Development"), icon: "ladybug", color: .purple))
        }
		
		if cert.ppQCheck == true {
			pills.append(NBPillItem(title: .localized("PPQCheck"), icon: "checkmark.shield", color: .red))
		}
		
		if cert.revoked == true {
			pills.append(NBPillItem(title: .localized("Revoked"), icon: "xmark.octagon", color: .red))
		}
		
		if let info = cert.expiration?.expirationInfo() {
			pills.append(NBPillItem(
				title: info.formatted,
				icon: info.icon,
				color: info.color
			))
		}
		
		return pills
	}
}
