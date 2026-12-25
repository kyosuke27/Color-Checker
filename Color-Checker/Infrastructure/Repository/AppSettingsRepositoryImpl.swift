import Foundation

/// アプリ設定をローカルファイルへ保存・取得するリポジトリの実装
struct AppSettingsRepositoryImpl: AppSettingsRepository {
    /// ファイルの読み書きを行う部品
    let iosManager: IOSFileManger
    /// 設定を保存するファイル名
    let fileName = "AppSettings"
    /// リポジトリを初期化する
    /// - Parameter iosManager: ファイルの読み書きを行う部品（テストでは差し替える）
    init(iosManager: IOSFileManger = IOSFileMangerImpl()) {
        self.iosManager = iosManager
    }
    /// 保存済みの設定を読み込む
    /// - Returns: 保存済みの設定。未保存や読み込めない場合は初期設定
    func read() -> AppSettings {
        do {
            let appSettings: AppSettingsDto = try iosManager.getData(fileName: fileName)
            return mapToEntity(appSettings)
        } catch FileException.fileNotFound(let url) {
            // 未保存の場合は初期設定を新規作成する
            print("file not founc \(url)")
            // UUIDはここだけで採番する
            return AppSettings(id: UUID().uuidString, themeColor: SettingImageType.defaultImage)
        } catch {
            // 見た目の設定だけなので、起動できなくなるより初期設定で続ける
            return AppSettings(id: UUID().uuidString, themeColor: SettingImageType.defaultImage)
        }
    }

    /// 設定を保存する
    /// - Parameter appSettins: 保存する設定
    /// - Throws: 保存に失敗した場合は `FileException`
    func save(_ appSettins: AppSettings) throws {
        try iosManager.saveData(fileName: fileName, data: mapToDto(appSettins))
    }
    /// 保存用データを、アプリで使う設定へ変換する
    /// - Parameter appSettingDto: 保存用データ
    /// - Returns: アプリで使う設定
    func mapToEntity(_ appSettingDto: AppSettingsDto) -> AppSettings {
        return AppSettings(id: appSettingDto.id, themeColor: appSettingDto.themeColor)
    }
    
    /// アプリで使う設定を、保存用データへ変換する
    /// - Parameter appSetting: アプリで使う設定
    /// - Returns: 保存用データ
    func mapToDto(_ appSetting: AppSettings) -> AppSettingsDto {
        return AppSettingsDto(id: appSetting.id, themeColor: appSetting.themeColor)
    }

}
