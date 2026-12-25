import Foundation
import SwiftUI

struct ColorCheckerState {
    var red: Int
    var green: Int
    var blue: Int
    var opacity: Double
    var memoText: String
    var toastType: ToastType?
    var colorCheckerType: ColorCheckerType
    var isTagModal: Bool
    var tagName: String
    var tagsData: [Tag]
    var isSelectedTagId: String
    /// アプリの評価をお願いするか
    var isReviewRequested = false
    
    var color: Color {
        get {
            return Color.rgba(r: red.intToDouble(), g: green.intToDouble(), b: blue.intToDouble(), a: opacity)
        }
    }
}
