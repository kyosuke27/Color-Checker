import Foundation

/// 色の値（RGB・不透明度）の変換を1か所にまとめた部品
///
/// 作成画面と編集画面で同じ値が保存されるよう、変換はここに集約する
enum ColorConverter {
    /// RGB1成分の下限
    static let minComponent = 0
    /// RGB1成分の上限
    static let maxComponent = 255

    /// RGBの値を0〜255に収める
    /// - Parameter value: 変換前の値
    /// - Returns: 0〜255に収めた値
    static func clamp(_ value: Int) -> Int {
        min(max(value, minComponent), maxComponent)
    }

    /// 入力欄の文字列を0〜255の値に変換する
    /// - Parameter text: 入力欄の文字列
    /// - Returns: 0〜255に収めた値（空文字は255、数字以外は0）
    static func clamp(text: String) -> Int {
        // 空欄は初期化直後の状態として255にそろえる（既存の編集画面の動作を維持）
        if text.isEmpty {
            return maxComponent
        }
        return clamp(Int(text) ?? 0)
    }

    /// RGBから16進数の色コードを作る
    /// - Parameters:
    ///   - red: 赤の値
    ///   - green: 緑の値
    ///   - blue: 青の値
    /// - Returns: 大文字6桁の16進数（例：0A141E）
    static func hex(red: Int, green: Int, blue: Int) -> String {
        // 範囲外の値が桁あふれしないよう、先に0〜255へ収める
        // %02X は2桁・0埋め・大文字の16進数表記
        String(format: "%02X%02X%02X", clamp(red), clamp(green), clamp(blue))
    }

    /// 不透明度を小数第2位に丸める
    /// - Parameter value: 丸める前の不透明度
    /// - Returns: 小数第2位に丸めた不透明度
    static func roundedAlpha(_ value: Double) -> Float {
        Float((value * 100).rounded() / 100)
    }

    /// 不透明度を小数第2位に丸める
    /// - Parameter value: 丸める前の不透明度
    /// - Returns: 小数第2位に丸めた不透明度
    static func roundedAlpha(_ value: Float) -> Float {
        (value * 100).rounded() / 100
    }
}
