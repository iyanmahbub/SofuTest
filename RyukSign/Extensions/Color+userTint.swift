//
//  Color+userTint.swift
//  RyukSign
//
//  Created by Ryuk on 24.08.2026.
//

import SwiftUI
import AltSourceKit

extension Color {
	static let defaultUserTintHex = "#B496DC"

    func userTintHex() -> String {
        let resolved = UIColor(self).resolvedColor(with: UITraitCollection.current)
        let converted = CGColorSpace(name: CGColorSpace.sRGB).flatMap {
            resolved.cgColor.converted(to: $0, intent: .relativeColorimetric, options: nil)
        }.map { UIColor(cgColor: $0) } ?? resolved
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard converted.getRed(&r, green: &g, blue: &b, alpha: &a) else { return Self.defaultUserTintHex }
        func byte(_ value: CGFloat) -> Int { Int((min(1, max(0, value)) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", byte(r), byte(g), byte(b))
    }

	static var userTint: Color {
		Color(hex: UserDefaults.standard.string(forKey: "Feather.userTintColor") ?? defaultUserTintHex)
	}

	/// Darker sibling of the user's tint for secondary states.
	static var userTintDeep: Color {
		Color(uiColor: UIColor(userTint).darkened())
	}
}

private extension UIColor {
	func darkened() -> UIColor {
		var hue: CGFloat = 0
		var saturation: CGFloat = 0
		var brightness: CGFloat = 0
		var alpha: CGFloat = 0

		guard getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) else { return self }

		return UIColor(
			hue: hue,
			saturation: min(saturation * 1.1, 1),
			// Floor keeps a near-black tint from vanishing into a dark background.
			brightness: min(max(brightness * 0.62, 0.32), 0.78),
			alpha: alpha
		)
	}
}
