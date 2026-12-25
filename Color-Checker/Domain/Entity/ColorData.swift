import Foundation

/// お気に入りに保存する色1件分のデータ
struct ColorData: Codable, Identifiable {
    /// 色の識別子
    let id: String
    /// 赤の値（0〜255）
    let red: Int
    /// 緑の値（0〜255）
    let green: Int
    /// 青の値（0〜255）
    let blue: Int
    /// 不透明度（0.0〜1.0）
    let alpha: Float
    /// 保存時の色コード（#なし）。過去の不具合でずれている場合があるため、表示とコピーには hexCode を使う
    let hexColor: String
    /// 色に付けたメモ
    let memo: String
    /// 紐づけたタグの識別子（未設定は空文字）
    let tagId: String
}

extension ColorData {
    /// ほかのアプリで使える、#付きの色コード（例：#0A141E）
    ///
    /// 以前の不具合で色コードだけがずれて保存された色があるため、RGBから作り直す
    var hexCode: String {
        "#" + ColorConverter.hex(red: red, green: green, blue: blue)
    }

    /// タグだけを外した色を作る
    /// - Returns: タグなしの同じ色
    func removingTag() -> ColorData {
        ColorData(id: id, red: red, green: green, blue: blue, alpha: alpha, hexColor: hexColor, memo: memo, tagId: "")
    }
}
