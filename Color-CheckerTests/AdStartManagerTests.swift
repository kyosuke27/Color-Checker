import AppTrackingTransparency
import XCTest
@testable import Color_Checker

/// 追跡許可の確認と広告開始の順番（AdStartManager）の単体テスト
@MainActor
final class AdStartManagerTests: XCTestCase {

    /// 許可の回答を受け取ってから広告を開始することを確認する
    func testStartsAdsAfterTrackingAnswer() async {
        var events: [String] = []
        var manager: AdStartManager!
        manager = AdStartManager(
            requestTracking: {
                events.append("request")
                await Task.yield()
                // 回答待ちの間は、バナーを読み込める状態にしない
                XCTAssertFalse(manager.isAdReady)
                events.append("answer")
                return .authorized
            },
            startAds: { events.append("start") }
        )

        await manager.handleDidBecomeActive()

        XCTAssertEqual(events, ["request", "answer", "start"])
        XCTAssertTrue(manager.isAdReady)
    }

    /// 許可されなくても広告を開始することを確認する
    func testStartsAdsWhenTrackingIsDenied() async {
        var startCount = 0
        let manager = AdStartManager(requestTracking: { .denied }, startAds: { startCount += 1 })

        await manager.handleDidBecomeActive()

        XCTAssertEqual(startCount, 1)
        XCTAssertTrue(manager.isAdReady)
    }

    /// 回答済みなら、再び前面に来ても依頼と開始を繰り返さないことを確認する
    func testDoesNotRepeatAfterAnswer() async {
        var requestCount = 0
        var startCount = 0
        let manager = AdStartManager(
            requestTracking: {
                requestCount += 1
                return .denied
            },
            startAds: { startCount += 1 }
        )

        await manager.handleDidBecomeActive()
        await manager.handleDidBecomeActive()

        XCTAssertEqual(requestCount, 1)
        XCTAssertEqual(startCount, 1)
    }

    /// 未回答で戻ったら広告を始めず、次の依頼で回答を得てから開始することを確認する
    func testWaitsForAnswerOnNextActivation() async {
        var answers: [ATTrackingManager.AuthorizationStatus] = [.notDetermined, .authorized]
        var startCount = 0
        let manager = AdStartManager(
            requestTracking: { answers.removeFirst() },
            startAds: { startCount += 1 }
        )

        await manager.handleDidBecomeActive()
        XCTAssertEqual(startCount, 0)
        XCTAssertFalse(manager.isAdReady)

        await manager.handleDidBecomeActive()
        XCTAssertEqual(startCount, 1)
        XCTAssertTrue(manager.isAdReady)
    }

    /// 未回答が続いても、二度目で広告を一度だけ開始することを確認する
    func testStartsAdsOnceWhenAnswerIsNeverGiven() async {
        var requestCount = 0
        var startCount = 0
        let manager = AdStartManager(
            requestTracking: {
                requestCount += 1
                return .notDetermined
            },
            startAds: { startCount += 1 }
        )

        await manager.handleDidBecomeActive()
        XCTAssertEqual(startCount, 0)

        await manager.handleDidBecomeActive()
        await manager.handleDidBecomeActive()
        XCTAssertEqual(requestCount, 3)
        XCTAssertEqual(startCount, 1)
    }

    /// 許可の確認中に前面復帰の通知が来ても、二重に依頼しないことを確認する
    func testIgnoresActivationWhileRequesting() async {
        var requestCount = 0
        var manager: AdStartManager?
        manager = AdStartManager(
            requestTracking: {
                requestCount += 1
                // 回答前に、もう一度前面へ来た状況を再現する
                if requestCount == 1 {
                    await manager?.handleDidBecomeActive()
                }
                return .authorized
            },
            startAds: {}
        )

        await manager?.handleDidBecomeActive()

        XCTAssertEqual(requestCount, 1)
        // 循環参照を残さない
        manager = nil
    }
}
