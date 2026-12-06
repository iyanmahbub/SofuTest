//
//  RyukSignWidgetExtensionBundle.swift
//  RyukSignWidgetExtension
//
//  Created by Ryuk Dev on 10/8/25.
//

import WidgetKit
import SwiftUI

@main
struct RyukSignWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        DownloadLiveActivity()
        PairingCodeLiveActivity()
        ExpiryStatusWidget()
        if #available(iOSApplicationExtension 18.0, *) {
            SofuWorkspaceControl()
        }
    }
}
