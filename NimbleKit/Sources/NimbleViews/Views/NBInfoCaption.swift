import SwiftUI

public struct NBInfoCaption: View {
    private let summary: String
    private let detail: String
    @State private var showing = false

    public init(_ summary: String, detail: String) {
        self.summary = summary
        self.detail = detail
    }
    public var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(summary).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button { showing = true } label: { Image(systemName: "info.circle").padding(4) }
                .buttonStyle(.borderless)
                .accessibilityLabel("More information: " + summary)
                .popover(isPresented: $showing) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(summary).font(.headline)
                        ScrollView { Text(detail).font(.callout).textSelection(.enabled) }
                        Button("Done") { showing = false }.frame(maxWidth: .infinity, alignment: .trailing)
                    }.padding(24).frame(idealWidth: 340, idealHeight: 300)
                }
        }
    }
}
