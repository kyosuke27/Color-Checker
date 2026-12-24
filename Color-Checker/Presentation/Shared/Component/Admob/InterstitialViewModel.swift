import Combine
import Foundation
import GoogleMobileAds

/// 全画面広告の読み込みと表示の管理クラス
class InterstitialViewModel: NSObject, FullScreenContentDelegate, ObservableObject {
    /// 広告を読み込み、表示する処理を返す処理
    typealias Loader = @MainActor (FullScreenContentDelegate) async throws -> (@MainActor () -> Void)

    /// 保存時に広告を表示する確率（%）
    private static let showPercentage = 20
    /// 読み込んだ広告を使える時間（1時間で期限が切れるため、少し短くする）
    private static let availableSeconds: TimeInterval = 55 * 60

    /// 読み込み済みの広告を表示する処理
    private var presentAd: (@MainActor () -> Void)?
    /// 広告を読み込んだ時刻
    private var loadedAt: Date?
    /// 追跡許可の確認が終わり、広告を読み込んでよい状態か
    private var isStarted = false
    /// 広告の読み込み中か
    private var isLoading = false
    /// 広告を読み込む処理
    private let loader: Loader
    /// 今回の保存で広告を表示するかを決める処理
    private let shouldShow: @MainActor () -> Bool
    /// 現在時刻を返す処理
    private let now: @MainActor () -> Date

    /// 読み込みと抽選の処理を受け取る（テストでは差し替える）
    /// - Parameters:
    ///   - loader: 広告を読み込み、表示する処理を返す処理
    ///   - shouldShow: 今回の保存で広告を表示するかを決める処理
    ///   - now: 現在時刻を返す処理
    init(
        loader: @escaping Loader = InterstitialViewModel.loadFromAdMob,
        shouldShow: @escaping @MainActor () -> Bool = InterstitialViewModel.drawLot,
        now: @escaping @MainActor () -> Date = { Date() }
    ) {
        self.loader = loader
        self.shouldShow = shouldShow
        self.now = now
        super.init()
    }

    /// 期限内の広告を持っているか
    private var hasAvailableAd: Bool {
        guard presentAd != nil, let loadedAt else { return false }
        return now().timeIntervalSince(loadedAt) < Self.availableSeconds
    }

    /// 広告の利用を開始し、最初の広告を読み込む
    func start() async {
        isStarted = true
        await loadAd()
    }

    /// 期限内の広告がなければ読み込む
    func loadAd() async {
        // 許可の回答前の読み込みと、二重の読み込みを防ぐ
        guard isStarted, !isLoading, !hasAvailableAd else { return }
        isLoading = true
        defer { isLoading = false }

        presentAd = nil
        do {
            presentAd = try await loader(self)
            loadedAt = now()
        } catch {
            // 保存の操作を止めないよう、次の保存時に読み込み直す
            print("全画面広告の読み込みに失敗: \(error.localizedDescription)")
        }
    }

    /// 決めた確率で広告を表示する。広告がなければ次回のために読み込む
    func showAd() {
        guard hasAvailableAd, let presentAd else {
            Task { await loadAd() }
            return
        }
        if shouldShow() {
            presentAd()
        }
    }

    /// 使い終わった広告を捨て、次の広告を読み込む
    func replaceAd() async {
        presentAd = nil
        loadedAt = nil
        await loadAd()
    }

    /// AdMobから全画面広告を読み込む
    /// - Parameter delegate: 広告の表示と終了の通知先
    /// - Returns: 広告を表示する処理
    private static func loadFromAdMob(delegate: FullScreenContentDelegate) async throws -> (@MainActor () -> Void) {
        let keys = Bundle.main.infoDictionary?["ApiKeys"] as? [String: Any]
        let key = keys?["InterstitialKey"] as? String ?? ""
        let interstitialAd = try await InterstitialAd.load(with: key, request: Request())
        interstitialAd.fullScreenContentDelegate = delegate
        return { interstitialAd.present(from: nil) }
    }

    /// 決めた確率で当たりを引く
    /// - Returns: 広告を表示するなら true
    private static func drawLot() -> Bool {
        Int.random(in: 1...100) <= showPercentage
    }

    // MARK: - FullScreenContentDelegate

    /// 広告を表示できなかったときに、次の広告へ入れ替える
    /// - Parameters:
    ///   - ad: 対象の広告
    ///   - error: 失敗の理由
    func ad(
        _ ad: FullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {
        print("全画面広告の表示に失敗: \(error.localizedDescription)")
        Task { await replaceAd() }
    }

    /// 広告が閉じられたときに、次の広告へ入れ替える
    /// - Parameter ad: 対象の広告
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        Task { await replaceAd() }
    }
}
