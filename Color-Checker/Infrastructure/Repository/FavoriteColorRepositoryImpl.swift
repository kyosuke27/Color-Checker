import Foundation
import SwiftUI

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
    func saveColor(_ colorData: [ColorData]) {
        iosFileManager.saveData(fileName: fileName, data: colorData)
    }

    /// 保存済みの色をすべて取得する
    /// - Returns: 保存済みの色の配列。未保存の場合は空
    func getColor() -> [ColorData] {
        do {
            let colors: [ColorData] = try iosFileManager.getData(fileName: fileName)
            return colors
        } catch FileException.fileNotFound(let url) {
            print("file not found : \(url)")
            // 未保存の場合は空として扱う
            return []
        } catch {
            // 読み込みや復元に失敗した場合は処理を続けず停止する
            fatalError()
        }
    }

    /// 指定した色を削除する
    /// - Parameter id: 削除する色の識別子
    func deleteColor(_ id: String) {
        // 指定した識別子以外の色だけを残して保存し直す
        let colorsData = getColor().filter { $0.id != id }
        saveColor(colorsData)
    }

    /// タグで色を絞り込む
    /// - Parameter id: 絞り込むタグの識別子
    /// - Returns: タグが一致する色の配列
    func searchByTagId(_ id: String) -> [ColorData] {
        let colorsData = getColor().filter { $0.tagId == id }
        return colorsData
    }

}
