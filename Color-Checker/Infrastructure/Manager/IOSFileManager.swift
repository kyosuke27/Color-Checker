import Foundation

/// 端末のローカルファイルとの読み書きを抽象化する（テストでは差し替える）
protocol IOSFileManger {
    /// ローカルファイルのJSONを読み込み、指定した型へ復元する
    /// - Parameter fileName: 読み込むファイル名
    /// - Returns: 復元したデータ
    /// - Throws: ファイルが存在しない場合は `FileException.fileNotFound`
    func getData<T: Codable>(fileName: String) throws -> T
    /// データをJSONにしてローカルファイルへ保存する
    /// - Parameters:
    ///   - fileName: 保存するファイル名
    ///   - data: 保存するデータ
    func saveData<T: Codable>(fileName: String, data: T)

}

/// ドキュメントディレクトリ内のJSONファイルを読み書きする実装
struct IOSFileMangerImpl: IOSFileManger {
    /// ドキュメントディレクトリのJSONファイルを読み込み、指定した型へ復元する
    /// - Parameter fileName: 読み込むファイル名
    /// - Returns: 復元したデータ
    /// - Throws: ファイルが存在しない場合は `FileException.fileNotFound`
    func getData<T: Codable>(fileName: String) throws -> T {
        let fileManager = FileManager.default
        // userDomainMask : ユーザーのホームディレクトリ
        // documentDirectory : アプリ固有のドキュメントディレクトリ
        guard let userDocumentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            // 保存先のディレクトリが取れない場合は処理を続けられないため停止する
            fatalError()
        }

        let url = userDocumentDirectory.appending(components: fileName)
        print("url : \(url)")

        // 未保存の状態を呼び出し側が判別できるよう、専用のエラーで知らせる
        guard fileManager.fileExists(atPath: url.path) else {
            throw FileException.fileNotFound(url)
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            // 読み込みや復元に失敗した場合は処理を続けず停止する
            fatalError()
        }
    }

    /// データをJSONにしてドキュメントディレクトリへ保存する
    /// - Parameters:
    ///   - fileName: 保存するファイル名
    ///   - data: 保存するデータ
    func saveData<T: Codable>(fileName: String, data: T) {
        let fileManager = FileManager.default
        guard let userDocumentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            // 保存先のディレクトリが取れない場合は処理を続けられないため停止する
            fatalError()
        }
        let url = userDocumentDirectory.appending(components: fileName)
        do {
            let encodedData = try JSONEncoder().encode(data)
            // 書き込み途中のファイル破損を防ぐため、アトミックに書き込む
            try encodedData.write(to: url, options: [.atomic])
            print("complete color data saving")
        } catch {
            // 保存に失敗した場合は処理を続けず停止する
            fatalError()
        }
    }

}
