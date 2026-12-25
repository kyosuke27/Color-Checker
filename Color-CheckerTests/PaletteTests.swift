import XCTest
@testable import Color_Checker

/// パレットの保存の単体テスト
@MainActor
final class PaletteTests: XCTestCase {
    /// テスト用の2色
    private var colors: [RGBValue] {
        [RGBValue(red: 10, green: 20, blue: 30), RGBValue(red: 255, green: 0, blue: 0)]
    }

    /// 追加したパレットが新しい順に並び、色の順番も残ることを確認する
    func testAddsPalettesInNewestOrder() throws {
        let repository = PaletteRepositoryImpl(iosFileManager: InMemoryFileManager())

        try repository.add(Palette(id: "old", name: "海", colors: colors))
        try repository.add(Palette(id: "new", name: "空", colors: colors.reversed()))

        let palettes = try repository.getAll()
        XCTAssertEqual(palettes.map(\.id), ["new", "old"])
        XCTAssertEqual(palettes.last?.colors, colors)
    }

    /// 指定したパレットだけが消えることを確認する
    func testDeletesOnlySelectedPalette() throws {
        let repository = PaletteRepositoryImpl(iosFileManager: InMemoryFileManager())
        try repository.add(Palette(id: "a", name: "海", colors: colors))
        try repository.add(Palette(id: "b", name: "空", colors: colors))

        try repository.delete("a")

        XCTAssertEqual(try repository.getAll().map(\.id), ["b"])
    }

    /// 名前が空白だけなら、決まった名前になることを確認する
    func testUsesDefaultNameWhenBlank() {
        XCTAssertEqual(Palette(name: "  ", colors: colors).name, Palette.defaultName)
        XCTAssertEqual(Palette(name: " 海 ", colors: colors).name, "海")
    }
}
