import Foundation

/// 色の保存回数に応じて、保存後にすることを決める処理
struct AfterSaveUseCase {
    /// 保存後にすること
    enum Action: Equatable {
        /// 何もしない
        case none
        /// 広告を出してよい（実際に出すかは広告側の確率で決まる）
        case showAd
        /// アプリの評価をお願いする
        case requestReview
    }

    /// 使い始めの人に広告を出さない回数
    static let adFreeCount = 5
    /// 評価をお願いする回数
    static let reviewCount = 10
    /// 保存回数を覚えておくキー
    private static let countKey = "savedColorCount"

    /// 保存回数の保存先
    private let defaults: UserDefaults

    /// 保存先を受け取る（テストでは差し替える）
    /// - Parameter defaults: 保存回数の保存先
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// 保存回数を1つ増やし、することを返す
    /// - Returns: 保存後にすること
    func execute() -> Action {
        let count = defaults.integer(forKey: Self.countKey) + 1
        defaults.set(count, forKey: Self.countKey)
        // 評価のお願いと広告を同時に出さない
        if count == Self.reviewCount {
            return .requestReview
        }
        return count > Self.adFreeCount ? .showAd : .none
    }
}
