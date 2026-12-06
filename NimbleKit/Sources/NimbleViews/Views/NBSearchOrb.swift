import SwiftUI

public struct NBSearchOrb: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    private let action: () -> Void

    public init(action: @escaping () -> Void) { self.action = action }

    public var body: some View {
        Button(action: action) {
            Image(systemName: "magnifyingglass")
                .font(.title3)
                .frame(width: 50, height: 50)
                .background {
                    if reduceTransparency { Color(uiColor: .secondarySystemBackground) }
                    else { NBVariableBlurView() }
                }
                .clipShape(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Search"))
    }
}
