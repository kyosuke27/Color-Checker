import Foundation
import XCTest
@testable import Color_Checker

/// 端末のファイルを使わず、メモリー上に保存するテスト用の部品
@MainActor
private final class InMemoryFileManager: IOSFileManger {
    private var files: [String: Data] = [:]

    func getData<T: Codable>(fileName: String) throws -> T {
        guard let data = files[fileName] else {
            throw FileException.fileNotFound(URL(fileURLWithPath: fileName))
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    func saveData<T: Codable>(fileName: String, data: T) {
        files[fileName] = try? JSONEncoder().encode(data)
    }
}

@MainActor
final class Color_CheckerTests: XCTestCase {

    private func color(id: String, tagId: String) -> ColorData {
        ColorData(id: id, red: 10, green: 20, blue: 30, alpha: 1.0,
                  hexColor: "0A141E", memo: "", tagId: tagId)
    }

    private func makeRepository(with colors: [ColorData]) -> FavoriteColorRepositoryImpl {
        let repository = FavoriteColorRepositoryImpl(iosFileManager: InMemoryFileManager())
        repository.saveColor(colors)
        return repository
    }

    func testStringToIntReturnsZeroForEmptyOrNonNumber() {
        XCTAssertEqual("".stringToInt(), 0)
        XCTAssertEqual("abc".stringToInt(), 0)
        XCTAssertEqual("255".stringToInt(), 255)
    }

    func testGetColorReturnsEmptyWhenNothingIsSaved() {
        let repository = FavoriteColorRepositoryImpl(iosFileManager: InMemoryFileManager())

        XCTAssertTrue(repository.getColor().isEmpty)
    }

    func testDeleteColorRemovesOnlyTheSelectedColor() {
        let repository = makeRepository(with: [color(id: "a", tagId: ""), color(id: "b", tagId: "")])

        repository.deleteColor("a")

        XCTAssertEqual(repository.getColor().map(\.id), ["b"])
    }

    func testSearchByTagIdReturnsOnlyMatchingColors() {
        let repository = makeRepository(with: [color(id: "a", tagId: "work"), color(id: "b", tagId: "hobby")])

        XCTAssertEqual(repository.searchByTagId("hobby").map(\.id), ["b"])
    }
}
