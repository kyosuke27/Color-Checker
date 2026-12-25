import Foundation

/// アプリ設定の読み書きを抽象化するリポジトリ
protocol AppSettingsRepository {
    /// 保存済みの設定を読み込む
    /// - Returns: 保存済みの設定。未保存の場合は初期設定
    func read() -> AppSettings
    /// 設定を保存する
    /// - Parameter appSettins: 保存する設定
    func save(_ appSettins: AppSettings)
}
