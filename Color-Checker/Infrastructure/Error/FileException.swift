import Foundation

/// ファイル操作で起きるエラー
enum FileException: Error {
    /// 対象のファイルが存在しない（関連値は探したURL）
    case fileNotFound(URL)
}
