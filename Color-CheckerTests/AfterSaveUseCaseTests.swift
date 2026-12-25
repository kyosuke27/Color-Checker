import XCTest
@testable import Color_Checker

/// 保存後にすること（AfterSaveUseCase）の単体テスト
@MainActor
final class AfterSaveUseCaseTests: XCTestCase {

    /// 5回目までは何もせず、10回目だけ評価をお願いし、ほかは広告を許可することを確認する
    func testActionDependsOnSaveCount() throws {
        let name = "AfterSaveUseCaseTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }

        // 毎回作り直し、アプリを閉じても回数が残ることも確認する
        let actions = (1...11).map { _ in AfterSaveUseCase(defaults: defaults).execute() }

        XCTAssertEqual(Array(actions[0..<5]), Array(repeating: .none, count: 5))
        XCTAssertEqual(Array(actions[5..<9]), Array(repeating: .showAd, count: 4))
        XCTAssertEqual(actions[9], .requestReview)
        XCTAssertEqual(actions[10], .showAd)
    }
}
