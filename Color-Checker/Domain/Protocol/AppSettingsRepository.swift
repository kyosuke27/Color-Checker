import Foundation

/// アプリ設定の読み書きを抽象化するリポジトリ
protocol AppSettingsRepository {
    /// 保存済みの設定を読み込む
    /// - Returns: 保存済みの設定。未保存や読み込めない場合は初期設定
    func read() -> AppSettings
    /// 設定を保存する
    /// - Parameter appSettins: 保存する設定
    /// - Throws: 保存に失敗した場合は `FileException`
    func save(_ appSettins: AppSettings) throws
}
