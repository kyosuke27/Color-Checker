import AppTrackingTransparency
import Combine
import Foundation
import GoogleMobileAds

/// 追跡許可の確認と広告SDKの開始を、決まった順番で行う管理クラス
final class AdStartManager: ObservableObject {
    /// 広告を読み込んでよい状態か
    @Published private(set) var isAdReady = false

    /// 追跡許可の回答を取得済みか
    private var isTrackingAnswered = false
    /// 未回答のまま戻った経験があるか
    private var hasUnansweredAttempt = false
    /// 許可の確認中か
    private var isProcessing = false
    /// 追跡許可を依頼し、回答を受け取る処理
    private let requestTracking: @MainActor () async -> ATTrackingManager.AuthorizationStatus
    /// 広告SDKを開始する処理
    private let startAds: @MainActor () -> Void

    /// 許可の依頼と広告の開始処理を受け取る（テストでは差し替える）
    /// - Parameters:
    ///   - requestTracking: 追跡許可を依頼し、回答を返す処理
    ///   - startAds: 広告SDKを開始する処理
    init(
        requestTracking: @escaping @MainActor () async -> ATTrackingManager.AuthorizationStatus = {
            await ATTrackingManager.requestTrackingAuthorization()
        },
        startAds: @escaping @MainActor () -> Void = {
            MobileAds.shared.start()
        }
    ) {
        self.requestTracking = requestTracking
        self.startAds = startAds
    }

    /// アプリが前面に来たときに、追跡許可の確認と広告の開始を行う
    func handleDidBecomeActive() async {
        // 許可ダイアログを閉じたときも前面復帰の通知が来るため、確認中の再依頼を防ぐ
        guard !isTrackingAnswered, !isProcessing else { return }
        isProcessing = true
        defer { isProcessing = false }

        let status = await requestTracking()
        isTrackingAnswered = status != .notDetermined

        // ダイアログを出せず未回答で戻った場合は、広告を始めずに次の前面復帰で依頼し直す
        // 二度続けて未回答なら、広告がずっと出なくなるのを防ぐために開始する
        guard isTrackingAnswered || hasUnansweredAttempt else {
            hasUnansweredAttempt = true
            return
        }
        // 許可されなくても広告は表示できるため、回答の内容は問わない
        guard !isAdReady else { return }
        startAds()
        isAdReady = true
    }
}
