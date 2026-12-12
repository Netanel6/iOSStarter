import XCTest
@testable import CatalogFeature

private struct StubRepository: CatalogRepository {
    let result: Result<[CatalogItem], Error>
    func items() async throws -> [CatalogItem] { try result.get() }
}

/// Never returns on its own: waits until the calling task is cancelled.
private struct HangingRepository: CatalogRepository {
    func items() async throws -> [CatalogItem] {
        try await Task.sleep(nanoseconds: 60_000_000_000)
        return []
    }
}

private let sampleItems = [CatalogItem(id: "a", title: "A", summary: "first")]

@MainActor
final class CatalogModelTests: XCTestCase {
    func testSuccessfulLoadEndsLoaded() async {
        let model = CatalogModel(repository: StubRepository(result: .success(sampleItems)))

        await model.load()

        XCTAssertEqual(loadedItems(model.state), sampleItems)
    }

    func testEmptyResultIsLoadedNotFailed() async {
        let model = CatalogModel(repository: StubRepository(result: .success([])))

        await model.load()

        XCTAssertEqual(loadedItems(model.state), [])
    }

    func testRepositoryErrorEndsFailedWithSameError() async {
        let model = CatalogModel(repository: StubRepository(result: .failure(CatalogError.server)))

        await model.load()

        XCTAssertEqual(failure(model.state), .server)
    }

    func testUnexpectedErrorMapsToUnknownFailure() async {
        let model = CatalogModel(repository: StubRepository(result: .failure(URLError(.badURL))))

        await model.load()

        XCTAssertEqual(failure(model.state), .unknown)
    }

    func testCancelledLoadReturnsToIdleNotFailed() async {
        let model = CatalogModel(repository: HangingRepository())

        let task = Task { await model.load() }
        task.cancel()
        await task.value

        guard case .idle = model.state else {
            return XCTFail("Expected .idle after cancellation, got \(model.state)")
        }
    }

    func testDemoRepositoryLoadsSampleItems() async throws {
        let model = CatalogModel(repository: DemoCatalogRepository())

        await model.load()

        let items = try XCTUnwrap(loadedItems(model.state))
        XCTAssertFalse(items.isEmpty)
    }

    private func failure(_ state: CatalogModel.State) -> CatalogError? {
        if case .failed(let error) = state { return error }
        return nil
    }

    private func loadedItems(_ state: CatalogModel.State) -> [CatalogItem]? {
        if case .loaded(let items) = state { return items }
        return nil
    }
}
