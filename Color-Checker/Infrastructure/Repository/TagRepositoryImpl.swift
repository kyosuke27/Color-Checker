import Foundation

/// タグをローカルファイルへ保存・取得するリポジトリの実装
struct TagRepositoryImpl: TagRepository {
    /// ファイルの読み書きを行う部品
    let iosManager: IOSFileManger
    /// タグを保存するファイル名
    let fileName = "Tags"
    /// ログとエラーメッセージに付ける識別名
    let tag = "TagRepositoryImpl"
    /// リポジトリを初期化する
    /// - Parameter iosManager: ファイルの読み書きを行う部品（テストでは差し替える）
    init(iosManager: IOSFileManger = IOSFileMangerImpl()) {
        self.iosManager = iosManager
    }

    /// 保存済みのタグをすべて取得する
    /// - Returns: 保存済みのタグの配列。未保存の場合は空
    func readAll() -> [Tag] {
        do {
            let data: [Tag] = try iosManager.getData(fileName: fileName)
            return data
        } catch FileException.fileNotFound(let url) {
            print("\(tag) file not found : \(url)")
            // 未保存の場合は空として扱う
            return []
        } catch {
            fatalError("\(tag) readAll error")
        }    }

    /// 識別子でタグを絞り込む
    /// - Parameter id: 取得するタグの識別子
    /// - Returns: 識別子が一致するタグの配列。未保存の場合は空
    func readById(id: String) -> [Tag] {
        do {
            let data: [Tag] = try iosManager.getData(fileName: fileName)
            let filteredData = data.filter {
                $0.id == id
            }
            return filteredData
        } catch FileException.fileNotFound(let url) {
            print("\(tag) file not found : \(url)")
            // 未保存の場合は空として扱う
            return []
        } catch {
            fatalError("\(tag) readById error")
        }
    }

    /// タグの一覧を保存する（保存済みの内容は置き換わる）
    /// - Parameter tags: 保存するタグの配列
    func save(_ tags: [Tag]) {
        iosManager.saveData(fileName: fileName, data: tags)
    }

    /// 識別子が一致するタグを差し替える
    /// - Parameter tag: 差し替え後のタグ
    func update(_ tag: Tag) {
        do {
            var data: [Tag] = try iosManager.getData(fileName: fileName)
            // 識別子が同じタグを探して差し替える
            if let index = data.firstIndex(where: { $0.id == tag.id }) {
                data[index] = tag
                iosManager.saveData(fileName: fileName, data: data)
            } else {
              // 該当するタグがない場合は呼び出しの誤りとして停止する
              fatalError("\(tag) tag not found")
            }
        } catch FileException.fileNotFound(let url) {
            fatalError("\(tag) readById error \(url)")
        } catch {
            fatalError("\(tag) readById error")
        }
    }
    /// 識別子が一致するタグを削除する
    /// - Parameter tag: 削除するタグ
    func delete(_ tag: Tag) {
        do {
            var data: [Tag] = try iosManager.getData(fileName: self.fileName)
            if let index = data.firstIndex(where: { $0.id == tag.id }) {
                // 識別子が同じタグを取り除いて保存し直す
                data.remove(at: index)
                iosManager.saveData(fileName: fileName, data: data)
            } else {
              // 該当するタグがない場合は呼び出しの誤りとして停止する
              fatalError("\(tag) tag not found")
            }
        } catch FileException.fileNotFound(let url) {
            fatalError("\(tag) delete fileNotFound error \(url)")
        } catch {
            fatalError("\(tag) readById error")
        }
    }
}
