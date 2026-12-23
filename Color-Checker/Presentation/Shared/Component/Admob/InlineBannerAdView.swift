import GoogleMobileAds
import SwiftUI

/// 画面の中身の間に、上下の余白を付けて置くバナー広告
struct InlineBannerAdView: View {
    /// 追跡許可の確認と広告開始の管理
    @EnvironmentObject private var adStartManager: AdStartManager
    /// 誤タップを防ぐために、上下の部品から離す幅
    private let verticalMargin: CGFloat = 24

    /// 広告の表示内容
    var body: some View {
        // 読み込みの前後で画面がずれないよう、準備ができるまでも同じ広さを確保する
        Group {
            if adStartManager.isAdReady {
                AdmobBannerView(AdSizeBanner)
            } else {
                Color.clear
            }
        }
        // AdSizeBannerの大きさ（320×50）に固定し、周りの部品に重ねない
        .frame(width: AdSizeBanner.size.width, height: AdSizeBanner.size.height)
        .frame(maxWidth: .infinity)
        .padding(.vertical, verticalMargin)
    }
}
