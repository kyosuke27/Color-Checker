import Foundation

/// パレットをローカルファイルへ保存・取得するリポジトリの実装
struct PaletteRepositoryImpl: PaletteRepository {
    /// ファイルの読み書きを行う部品
    let iosFileManager: IOSFileManger
    /// パレットを保存するファイル名
    let fileName = "Palettes.json"

    /// リポジトリを初期化する
    /// - Parameter iosFileManager: ファイルの読み書きを行う部品（テストでは差し替える）
    init(iosFileManager: IOSFileManger = IOSFileMangerImpl()) {
        self.iosFileManager = iosFileManager
    }

    /// 保存済みのパレットをすべて取得する
    /// - Returns: 新しい順のパレットの配列。未保存の場合は空
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func getAll() throws -> [Palette] {
        do {
            return try iosFileManager.getData(fileName: fileName)
        } catch FileException.fileNotFound {
            // 未保存の場合だけ空として扱う
            return []
        }
    }

    /// パレットを先頭に追加する
    /// - Parameter palette: 追加するパレット
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func add(_ palette: Palette) throws {
        try iosFileManager.saveData(fileName: fileName, data: [palette] + getAll())
    }

    /// パレットを削除する
    /// - Parameter id: 削除するパレットの識別子
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func delete(_ id: String) throws {
        try iosFileManager.saveData(fileName: fileName, data: getAll().filter { $0.id != id })
    }
}
