import Observation

/// Presentation state for a catalog. Lives in CatalogFeature so its state and cancellation
/// rules can be unit-tested without a UI host. Views read `state` and call `load()`.
@MainActor @Observable
public final class CatalogModel {
    public enum State: Sendable {
        case idle
        case loading
        case loaded([CatalogItem])
        case failed(CatalogError)
    }

    public private(set) var state: State = .idle
    private let repository: any CatalogRepository

    public init(repository: any CatalogRepository) { self.repository = repository }

    public func load() async {
        if case .loading = state { return }
        state = .loading
        do {
            let items = try await repository.items()
            try Task.checkCancellation()
            state = .loaded(items)
        } catch is CancellationError {
            state = .idle
        } catch let error as CatalogError {
            state = Task.isCancelled ? .idle : .failed(error)
        } catch {
            state = Task.isCancelled ? .idle : .failed(.unknown)
        }
    }
}
