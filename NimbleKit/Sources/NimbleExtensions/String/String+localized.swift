//
//  String+localized.swift
//  NimbleKit
//
//  Created by samara on 20.03.2025.
//

import Foundation
import SwiftUI

extension String {
	// from: https://github.com/NSAntoine/Antoine/blob/main/Antoine/Backend/Extensions/Foundation.swift#L43-L55
	// was given permission to use any code from antoine as I like - thank you Serena!~
	
	static public func localized(_ name: String) -> String {
        displayIdentity(NSLocalizedString(name, comment: ""))
	}
	
	static public func localized(_ name: String, arguments: CVarArg...) -> String {
		String(format: displayIdentity(NSLocalizedString(name, comment: "")), arguments: arguments)
	}
    private static func displayIdentity(_ text: String) -> String {
        guard let brand = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, brand == "SufoStore" else { return text }
        return text.replacingOccurrences(of: #"(?<![/.\w])(RyukSign|SofuTest|Odysseus|Feather)(?![/.\w])"#, with: brand, options: .regularExpression)
    }

	/// Localizes the current string using the main bundle.
	///
	/// - Returns: The localized string.
	public func localized() -> String {
		String.localized(self)
	}
}

extension LocalizedStringKey {
	static public func localized(_ key: String) -> LocalizedStringKey {
		LocalizedStringKey(String.localized(key))
	}
}
