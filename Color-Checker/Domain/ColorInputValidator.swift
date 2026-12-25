import Foundation

/// 作成画面と編集画面で共通の入力チェック
enum ColorInputValidator {
    /// メモの上限の文字数
    static let memoLimit = 20

    /// RGBの範囲を確認する
    /// - Parameter values: 確認するRGBの値
    /// - Returns: エラーメッセージ。問題なければnil
    static func rgbError(_ values: [Int]) -> String? {
        if values.contains(where: { $0 > ColorConverter.maxComponent }) {
            return "入力値は255以下にしてください。"
        }
        if values.contains(where: { $0 < ColorConverter.minComponent }) {
            return "入力値は0以上にしてください。"
        }
        return nil
    }

    /// メモの長さを確認する
    /// - Parameter memo: 確認するメモ
    /// - Returns: エラーメッセージ。問題なければnil
    static func memoError(_ memo: String) -> String? {
        memo.count > memoLimit ? "入力値は\(memoLimit)文字以下にしてください。" : nil
    }
}
