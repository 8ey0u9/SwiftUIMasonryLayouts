import SwiftUI

struct ExamplesHomeView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(ExampleRoute.allCases) { example in
                        NavigationLink {
                            example.destination
                        } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(example.title)
                                        .font(.headline)
                                    Text(example.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: example.systemImage)
                                    .frame(width: 28)
                                    .foregroundStyle(.tint)
                            }
                            .padding(.vertical, 5)
                        }
                    }
                } header: {
                    Text("Explore the layout system")
                } footer: {
                    Text("Each example is a focused, runnable reference for the public API.")
                }
            }
            .navigationTitle("Examples")
            .listStyle(.insetGrouped)
        }
    }
}

private enum ExampleRoute: String, CaseIterable, Identifiable {
    case basic
    case horizontal
    case adaptiveColumns
    case adaptiveRows
    case placement
    case direct
    case edgeCases

    var id: String { rawValue }

    var title: String {
        switch self {
        case .basic: "Basic Masonry"
        case .horizontal: "Horizontal Rows"
        case .adaptiveColumns: "Adaptive Columns"
        case .adaptiveRows: "Adaptive Rows"
        case .placement: "Placement Comparison"
        case .direct: "Direct Layout"
        case .edgeCases: "Edge Cases"
        }
    }

    var subtitle: String {
        switch self {
        case .basic: "Fixed columns with balanced placement"
        case .horizontal: "Horizontal masonry with fixed rows"
        case .adaptiveColumns: "Columns that respond to available width"
        case .adaptiveRows: "Rows that respond to available height"
        case .placement: "Compare balanced and sequential placement"
        case .direct: "Use MasonryLayout without the view wrapper"
        case .edgeCases: "Empty, single-item, and extreme-height content"
        }
    }

    var systemImage: String {
        switch self {
        case .basic: "square.grid.2x2"
        case .horizontal: "rectangle.split.3x1"
        case .adaptiveColumns: "rectangle.grid.2x2"
        case .adaptiveRows: "rectangle.grid.1x2"
        case .placement: "arrow.left.and.right"
        case .direct: "square.3.layers.3d"
        case .edgeCases: "exclamationmark.triangle"
        }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .basic: BasicMasonryExampleView()
        case .horizontal: HorizontalRowsExampleView()
        case .adaptiveColumns: AdaptiveColumnsExampleView()
        case .adaptiveRows: AdaptiveRowsExampleView()
        case .placement: PlacementComparisonExampleView()
        case .direct: DirectLayoutExampleView()
        case .edgeCases: EdgeCasesExampleView()
        }
    }
}

#Preview {
    ExamplesHomeView()
}
