import Foundation

/// お気に入りの色をローカルファイルへ保存・取得するリポジトリの実装
struct FavoriteColorRepositoryImpl: FavoriteColorRepository {
    /// ファイルの読み書きを行う部品
    let iosFileManager: IOSFileManger
    /// 色を保存するファイル名
    let fileName = "FavoriteColor.json"

    /// リポジトリを初期化する
    /// - Parameter iosFileManager: ファイルの読み書きを行う部品（テストでは差し替える）
    init(iosFileManager: IOSFileManger = IOSFileMangerImpl()) {
        self.iosFileManager = iosFileManager
    }

    /// 色の一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter colorData: 保存する色の配列
    /// - Throws: 保存に失敗した場合は `FileException`
    func saveColor(_ colorData: [ColorData]) throws {
        try iosFileManager.saveData(fileName: fileName, data: colorData)
    }

    /// 保存済みの色をすべて取得する
    /// - Returns: 保存済みの色の配列。未保存の場合は空
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func getColor() throws -> [ColorData] {
        do {
            return try iosFileManager.getData(fileName: fileName)
        } catch FileException.fileNotFound {
            // 未保存の場合だけ空として扱う。読み込み失敗まで空にすると、次の保存で元の色が消える
            return []
        }
    }

    /// 指定した色を削除する
    /// - Parameter id: 削除する色の識別子
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func deleteColor(_ id: String) throws {
        // 指定した識別子以外の色だけを残して保存し直す
        try saveColor(getColor().filter { $0.id != id })
    }

    /// タグで色を絞り込む
    /// - Parameter id: 絞り込むタグの識別子
    /// - Returns: タグが一致する色の配列
    /// - Throws: 読み込みに失敗した場合は `FileException`
    func searchByTagId(_ id: String) throws -> [ColorData] {
        try getColor().filter { $0.tagId == id }
    }
}
