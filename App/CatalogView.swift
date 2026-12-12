import SwiftUI
import CatalogFeature

struct CatalogView: View {
    @State private var model: CatalogModel
    init(repository: any CatalogRepository) {
        _model = State(initialValue: CatalogModel(repository: repository))
    }
    var body: some View {
        Group {
            switch model.state {
            case .idle, .loading: ProgressView("Loading")
            case .failed:
                VStack(spacing: 16) {
                    ContentUnavailableView("Unable to load", systemImage: "wifi.exclamationmark", description: Text("Please try again."))
                    Button("Retry") { Task { await model.load() } }.buttonStyle(.borderedProminent)
                }
            case .loaded(let items):
                if items.isEmpty {
                    ContentUnavailableView("No items", systemImage: "tray")
                } else {
                    List(items) { item in
                        NavigationLink(value: item) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title).font(.headline)
                                Text(item.summary).font(.subheadline).foregroundStyle(.secondary)
                            }.padding(.vertical, 4)
                        }
                    }.refreshable { await model.load() }
                }
            }
        }
        .navigationTitle("Catalog")
        .navigationDestination(for: CatalogItem.self) { item in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "shippingbox").font(.largeTitle).accessibilityHidden(true)
                    Text(item.summary)
                }.frame(maxWidth: .infinity, alignment: .leading).padding()
            }.navigationTitle(item.title)
        }
        .task { if case .idle = model.state { await model.load() } }
    }
}

#Preview { RootView(repository: DemoCatalogRepository()) }
