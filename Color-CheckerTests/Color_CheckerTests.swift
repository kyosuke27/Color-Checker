import Foundation
import XCTest
@testable import Color_Checker

/// 端末のファイルを使わず、メモリー上に保存するテスト用の部品
@MainActor
final class InMemoryFileManager: IOSFileManger {
    /// ファイル名ごとに保存したJSONデータ
    private var files: [String: Data] = [:]
    /// 読み込みを失敗させるか
    var isBroken = false

    /// メモリー上のデータを読み込んで復元する
    /// - Parameter fileName: 読み込むファイル名
    /// - Returns: 復元したデータ
    func getData<T: Codable>(fileName: String) throws -> T {
        if isBroken { throw FileException.readFailed }
        // 未保存のファイル名は、実機と同じ「ファイルなし」のエラーにする
        guard let data = files[fileName] else {
            throw FileException.fileNotFound(URL(fileURLWithPath: fileName))
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    /// データをJSONにしてメモリー上に保存する
    /// - Parameters:
    ///   - fileName: 保存するファイル名
    ///   - data: 保存するデータ
    func saveData<T: Codable>(fileName: String, data: T) {
        // 保存失敗は無視する（テストでは必ず成功する前提）
        files[fileName] = try? JSONEncoder().encode(data)
    }
}

/// 文字列変換とお気に入りの色リポジトリの単体テスト
@MainActor
final class Color_CheckerTests: XCTestCase {

    /// テスト用の色データを作る
    /// - Parameters:
    ///   - id: 色のID
    ///   - tagId: 紐づけるタグのID
    /// - Returns: RGBなどは固定値で、IDとタグだけ指定した色データ
    private func color(id: String, tagId: String) -> ColorData {
        ColorData(id: id, red: 10, green: 20, blue: 30, alpha: 1.0,
                  hexColor: "0A141E", memo: "", tagId: tagId)
    }

    /// 指定した色を保存済みのリポジトリを作る
    /// - Parameter colors: あらかじめ保存しておく色の配列
    /// - Returns: メモリー保存を使い、colorsを保存した状態のリポジトリ
    private func makeRepository(with colors: [ColorData]) throws -> FavoriteColorRepositoryImpl {
        // 実ファイルを汚さないよう、メモリー保存の部品を差し込む
        let repository = FavoriteColorRepositoryImpl(iosFileManager: InMemoryFileManager())
        try repository.saveColor(colors)
        return repository
    }

    /// 空文字や数字以外は0、数字の文字列は数値になる
    func testStringToIntReturnsZeroForEmptyOrNonNumber() {
        XCTAssertEqual("".stringToInt(), 0)
        XCTAssertEqual("abc".stringToInt(), 0)
        XCTAssertEqual("255".stringToInt(), 255)
    }

    /// 何も保存していないときは、空の配列を返す
    func testGetColorReturnsEmptyWhenNothingIsSaved() throws {
        let repository = FavoriteColorRepositoryImpl(iosFileManager: InMemoryFileManager())

        XCTAssertTrue(try repository.getColor().isEmpty)
    }

    /// 削除したIDの色だけが消え、ほかの色は残る
    func testDeleteColorRemovesOnlyTheSelectedColor() throws {
        let repository = try makeRepository(with: [color(id: "a", tagId: ""), color(id: "b", tagId: "")])

        try repository.deleteColor("a")

        XCTAssertEqual(try repository.getColor().map(\.id), ["b"])
    }

    /// タグIDで検索すると、一致する色だけが返る
    func testSearchByTagIdReturnsOnlyMatchingColors() throws {
        let repository = try makeRepository(with: [color(id: "a", tagId: "work"), color(id: "b", tagId: "hobby")])

        XCTAssertEqual(try repository.searchByTagId("hobby").map(\.id), ["b"])
    }
}
