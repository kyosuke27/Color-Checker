import XCTest
@testable import Color_Checker

/// 全画面広告の読み込みと表示（InterstitialViewModel）の単体テスト
@MainActor
final class InterstitialViewModelTests: XCTestCase {
    /// テスト用の読み込みエラー
    private struct LoadError: Error {}

    /// 広告を読み込んだ回数
    private var loadCount = 0
    /// 広告を表示した回数
    private var showCount = 0

    /// 許可の確認が終わるまで、広告を読み込まないことを確認する
    func testDoesNotLoadBeforeStart() async {
        let viewModel = InterstitialViewModel(loader: { _ in
            self.loadCount += 1
            return {}
        })

        await viewModel.loadAd()
        XCTAssertEqual(loadCount, 0)

        await viewModel.start()
        XCTAssertEqual(loadCount, 1)
    }

    /// 抽選に当たったときだけ、広告を表示することを確認する
    func testShowsOnlyWhenSelected() async {
        var isSelected = false
        let viewModel = InterstitialViewModel(
            loader: { _ in { self.showCount += 1 } },
            shouldShow: { isSelected }
        )
        await viewModel.start()

        viewModel.showAd()
        XCTAssertEqual(showCount, 0)

        isSelected = true
        viewModel.showAd()
        XCTAssertEqual(showCount, 1)
    }

    /// 広告を閉じたあとに、次の広告を読み込むことを確認する
    func testLoadsNextAdAfterClose() async {
        let viewModel = InterstitialViewModel(loader: { _ in
            self.loadCount += 1
            return {}
        })
        await viewModel.start()

        await viewModel.replaceAd()

        XCTAssertEqual(loadCount, 2)
    }

    /// 読み込みに失敗しても、次の機会に読み込み直せることを確認する
    func testCanLoadAgainAfterFailure() async {
        let viewModel = InterstitialViewModel(
            loader: { _ in
                self.loadCount += 1
                if self.loadCount == 1 { throw LoadError() }
                return { self.showCount += 1 }
            },
            shouldShow: { true }
        )
        await viewModel.start()
        await viewModel.loadAd()

        viewModel.showAd()

        XCTAssertEqual(loadCount, 2)
        XCTAssertEqual(showCount, 1)
    }

    /// 期限が切れた広告は、表示せずに読み込み直すことを確認する
    func testReplacesExpiredAd() async {
        var current = Date()
        let viewModel = InterstitialViewModel(
            loader: { _ in
                self.loadCount += 1
                return { self.showCount += 1 }
            },
            shouldShow: { true },
            now: { current }
        )
        await viewModel.start()

        current = current.addingTimeInterval(60 * 60)
        viewModel.showAd()
        XCTAssertEqual(showCount, 0)

        await viewModel.loadAd()
        XCTAssertEqual(loadCount, 2)
    }
}
