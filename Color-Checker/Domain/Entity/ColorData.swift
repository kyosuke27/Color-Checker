import Foundation

struct ColorData: Codable, Identifiable {
    let id: String
    let red: Int
    let green: Int
    let blue: Int
    let alpha: Float
    /// 保存時の色コード（#なし）。過去の不具合でずれている場合があるため、表示とコピーには hexCode を使う
    let hexColor: String
    let memo: String
    let tagId: String
}

extension ColorData {
    /// ほかのアプリで使える、#付きの色コード（例：#0A141E）
    ///
    /// 以前の不具合で色コードだけがずれて保存された色があるため、RGBから作り直す
    var hexCode: String {
        "#" + ColorConverter.hex(red: red, green: green, blue: blue)
    }
}
