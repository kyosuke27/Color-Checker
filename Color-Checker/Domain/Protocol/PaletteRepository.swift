import Foundation

/// パレットの保存・取得・削除を抽象化するリポジトリ
protocol PaletteRepository {
    /// 保存済みのパレットをすべて取得する
    /// - Returns: 新しい順のパレットの配列。未保存の場合は空
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func getAll() throws -> [Palette]
    /// パレットを追加する
    /// - Parameter palette: 追加するパレット
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func add(_ palette: Palette) throws
    /// パレットを削除する
    /// - Parameter id: 削除するパレットの識別子
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func delete(_ id: String) throws
}
