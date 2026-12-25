import Foundation

/// 設定をファイルへ保存するための変換用データ
struct AppSettingsDto: Codable, Identifiable {
    /// 設定の識別子
    let id: String
    /// 選択中のテーマカラーの種類
    let themeColor: SettingImageType
}
