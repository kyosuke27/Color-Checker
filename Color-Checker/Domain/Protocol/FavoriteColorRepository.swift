import Foundation
import SwiftUI

/// お気に入りの色の保存・取得・削除・検索を抽象化するリポジトリ
protocol FavoriteColorRepository {
    /// 色の一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter color: 保存する色の配列
    func saveColor(_ color: [ColorData])
    /// 保存済みの色をすべて取得する
    /// - Returns: 保存済みの色の配列。未保存の場合は空
    func getColor() -> [ColorData]
    /// 指定した色を削除する
    /// - Parameter id: 削除する色の識別子
    func deleteColor(_ id: String)
    /// タグで色を絞り込む
    /// - Parameter id: 絞り込むタグの識別子
    /// - Returns: タグが一致する色の配列
    func searchByTagId(_ id: String) -> [ColorData]
}
