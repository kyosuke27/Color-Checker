import Foundation

/// 複数の色を1組にしたパレット
struct Palette: Codable, Identifiable {
    /// 1つのパレットに入れられる色の数
    static let colorCountRange = 2...5
    /// 名前を付けなかったときの名前
    static let defaultName = "無題のパレット"

    /// パレットの識別子
    let id: String
    /// パレットの名前
    let name: String
    /// パレットの色。選んだ順に並ぶ
    let colors: [RGBValue]

    /// 新しいパレットを作る
    /// - Parameters:
    ///   - id: 識別子（省略すると新しく採番する）
    ///   - name: 名前。空白だけの場合は「無題のパレット」とする
    ///   - colors: 色の配列
    init(id: String = UUID().uuidString, name: String, colors: [RGBValue]) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.id = id
        self.name = trimmed.isEmpty ? Self.defaultName : trimmed
        self.colors = colors
    }
}
