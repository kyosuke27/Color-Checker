import Foundation
import Combine

/// アプリ全体の設定を保持するエンティティ
final class AppSettings: ObservableObject {
    /// 設定の識別子
    let id: String
    /// 選択中のテーマカラーの種類（変更を画面へ通知する）
    @Published var themeColor: SettingImageType

    /// 設定を初期化する
    /// - Parameters:
    ///   - id: 設定の識別子
    ///   - themeColor: 選択中のテーマカラーの種類
    init(id: String, themeColor: SettingImageType) {
        self.id = id
        self.themeColor = themeColor
    }
}
