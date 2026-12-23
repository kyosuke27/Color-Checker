import SwiftUI
import GoogleMobileAds

/// タブ・バナー広告・下部メニューを並べる、アプリ全体の画面
struct AppScreen: View {
    @State var activeTab: TabData = .home
    @EnvironmentObject var appSettings: AppSettings
    @EnvironmentObject var interstitialViewModel: InterstitialViewModel
    @StateObject var colorCheckerViewModel: ColorCheckerViewModel
    /// 追跡許可の確認と広告開始の管理
    @StateObject private var adStartManager = AdStartManager()
    init(colorCheckerViewModel: ColorCheckerViewModel) {
        self._colorCheckerViewModel = StateObject(wrappedValue: colorCheckerViewModel)
    }
    var body: some View {
        VStack {
            TabView(selection: $activeTab) {
                ColorCheckerScreen(onEvent: { colorCheckerViewModel.onEvent(event: $0) }, state: colorCheckerViewModel.state)
                    .tag(TabData.home)
                // デフォルトのtabBarは非表示にする
                    .toolbar(.hidden, for: .tabBar)
                FavoriteColorScreen()
                    .tag(TabData.favorite)
                    .toolbar(.hidden, for: .tabBar)
                SettingScreen()
                    .tag(TabData.setting)
                    .toolbar(.hidden, for: .tabBar)
            }
            VStack {
                // 許可の回答前に広告を読み込まないよう、準備ができるまで高さだけ確保する
                if adStartManager.isAdReady {
                    // AdSizeBanner:320*50サイズ
                    AdmobBannerView(AdSizeBanner)
                        .frame(height: 50)
                } else {
                    Color.clear
                        .frame(height: 50)
                }
            }
            CustomTabBar(
                tint: Color.extendedColors.component.selectedTabColor,
                activeColor: Color.extendedColors.component.defaultTabColor
            )
        }
        .background {
            Image(appSettings.themeColor.stringValue.id)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        .onAppear {
            // 表示より先に前面になっていた場合は通知が届かないため、ここでも確認する
            if UIApplication.shared.applicationState == .active {
                startAdsAfterTrackingAnswer()
            }
        }
        // 許可ダイアログはアプリが前面にあるときしか表示されない
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            startAdsAfterTrackingAnswer()
        }
    }

    /// 追跡許可の回答を待ってから広告を開始する
    private func startAdsAfterTrackingAnswer() {
        Task {
            await adStartManager.handleDidBecomeActive()
        }
    }
    
    @ViewBuilder
    func CustomTabBar(tint: Color = Color.extendedColors.component.selectedTabColor, activeColor: Color = Color.pink) -> some View {
        HStack(alignment: .bottom, spacing: 16) {
            ForEach(TabData.allCases, id: \.rawValue) {
                TabItem(tint: tint, inactiveColor: activeColor, tab: $0, activeTab: $activeTab)
            }
        }
        .padding(.top, 10)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.extendedColors.component.buttonBorder)
                .frame(height: 0.2)
                .ignoresSafeArea(edges: .horizontal)
        }
    }
}

struct TabItem: View {
    let tint: Color
    let inactiveColor: Color
    // このコンポーネント内で表示するタブ
    let tab: TabData
    // 現在選択されているタブ
    @Binding var activeTab: TabData
    
    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: tab.systemImage)
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(activeTab == tab ? tint : inactiveColor)
                .frame(width: 40, height: 40)
                .shadow(color: (activeTab == tab ? tint.opacity(0.6) : .clear), radius: 8, x: 0, y: 0)
                .shadow(color: (activeTab == tab ? tint.opacity(0.4) : .clear), radius: 28, x: 0, y: 0)
                .shadow(color: (activeTab == tab ? tint.opacity(0.2) : .clear), radius: 36, x: 0, y: 0)
            Text(tab.rawValue)
                .foregroundStyle(activeTab == tab ? tint : .gray)
        }
        .frame(maxWidth: .infinity)
        .onTapGesture {
            // activetabタブの入れ替え
            activeTab = tab
        }
    }
}

#Preview {
    let interStitialViewModel: InterstitialViewModel = InterstitialViewModel()
    let colorCheckerViewModel: ColorCheckerViewModel = ColorCheckerViewModel(interStitialViewModel: interStitialViewModel)
    AppScreen(colorCheckerViewModel: colorCheckerViewModel)
}
