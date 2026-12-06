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
                .modifier(NBFloatingGlass(circle: true))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Search"))
    }
}

public struct NBFloatingGlass: ViewModifier {
    public var circle: Bool
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    public init(circle: Bool = false) { self.circle = circle }
    @ViewBuilder public func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(Color(uiColor: .secondarySystemBackground), in: Capsule())
        } else if #available(iOS 26.0, *) {
            if circle { content.glassEffect(.regular.interactive(), in: .circle) }
            else { content.glassEffect(.regular.interactive(), in: .capsule) }
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(0.2), lineWidth: 0.5) }
        }
    }
}
