import XCTest
@testable import Color_Checker

/// 保存失敗とタグ削除の単体テスト
@MainActor
final class StorageTests: XCTestCase {
    /// テスト用の色データを作る
    /// - Parameters:
    ///   - id: 色のID
    ///   - tagId: 紐づけるタグのID
    /// - Returns: IDとタグだけ指定した色データ
    private func color(id: String, tagId: String) -> ColorData {
        ColorData(id: id, red: 10, green: 20, blue: 30, alpha: 1.0,
                  hexColor: "0A141E", memo: "", tagId: tagId)
    }

    /// 読み込めないときは空にせず、エラーを返すことを確認する
    func testBrokenFileThrowsInsteadOfReturningEmpty() throws {
        let files = InMemoryFileManager()
        let repository = FavoriteColorRepositoryImpl(iosFileManager: files)
        try repository.saveColor([color(id: "a", tagId: "")])

        files.isBroken = true

        XCTAssertThrowsError(try repository.getColor())
        XCTAssertThrowsError(try repository.deleteColor("a"))
        // 失敗した操作で元の色が消えていない
        files.isBroken = false
        XCTAssertEqual(try repository.getColor().map(\.id), ["a"])
    }

    /// タグを消すと、色は残りタグだけが外れることを確認する
    func testDeleteTagKeepsColorsWithoutTag() throws {
        let files = InMemoryFileManager()
        let colors = FavoriteColorRepositoryImpl(iosFileManager: files)
        let tags = TagRepositoryImpl(iosManager: files)
        let work = Tag(id: "work", tagName: "仕事")
        try tags.save([work, Tag(id: "hobby", tagName: "趣味")])
        try colors.saveColor([color(id: "a", tagId: "work"), color(id: "b", tagId: "hobby")])

        try DeleteTagUseCase(colorRepository: colors, tagRepository: tags).execute(work)

        XCTAssertEqual(try tags.readAll().map(\.id), ["hobby"])
        XCTAssertEqual(try colors.getColor().map(\.tagId), ["", "hobby"])
    }

    /// すでにないタグを消しても、ほかのタグが残ることを確認する
    func testDeleteMissingTagDoesNothing() throws {
        let tags = TagRepositoryImpl(iosManager: InMemoryFileManager())
        try tags.save([Tag(id: "work", tagName: "仕事")])

        try tags.delete(Tag(id: "none", tagName: ""))

        XCTAssertEqual(try tags.readAll().map(\.id), ["work"])
    }

    /// 範囲外のRGBと長すぎるメモだけがエラーになることを確認する
    func testInputValidation() {
        XCTAssertNil(ColorInputValidator.rgbError([0, 128, 255]))
        XCTAssertNotNil(ColorInputValidator.rgbError([256, 0, 0]))
        XCTAssertNotNil(ColorInputValidator.rgbError([0, -1, 0]))
        XCTAssertNil(ColorInputValidator.memoError(String(repeating: "あ", count: 20)))
        XCTAssertNotNil(ColorInputValidator.memoError(String(repeating: "あ", count: 21)))
    }
}
