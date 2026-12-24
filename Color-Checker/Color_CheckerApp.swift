import SwiftUI

@main
struct Color_CheckerApp: App {
    @StateObject private var appSettings: AppSettings
    @StateObject private var interstitialViewModel: InterstitialViewModel
    init() {
        let repository: AppSettingsRepository = AppSettingsRepositoryImpl()
        _appSettings = StateObject(wrappedValue: repository.read())
        _interstitialViewModel = StateObject(wrappedValue: InterstitialViewModel())
    }
    var body: some Scene {
        WindowGroup {
            AppScreen(
                colorCheckerViewModel: ColorCheckerViewModel(interStitialViewModel: interstitialViewModel)
            )
            .environmentObject(appSettings)
            .environmentObject(interstitialViewModel)
        }
    }
}
