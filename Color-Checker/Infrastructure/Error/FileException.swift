import Foundation

/// ファイル操作で起きるエラー
enum FileException: Error {
    /// 対象のファイルが存在しない（関連値は探したURL）
    case fileNotFound(URL)
    /// ファイルはあるが、読み込みや復元に失敗した
    case readFailed
    /// 保存に失敗した
    case writeFailed
}
