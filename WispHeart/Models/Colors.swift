import SwiftUI

extension Color {
    static let wsBG      = Color(red: 18/255,  green: 18/255,  blue: 18/255)
    static let wsCard    = Color(red: 13/255,  green: 13/255,  blue: 13/255)
    static let wsAccent  = Color(red: 255/255, green: 153/255, blue: 51/255)
    static let wsText    = Color(red: 242/255, green: 242/255, blue: 242/255)
    static let wsMuted   = Color(red: 138/255, green: 138/255, blue: 138/255)
    static let wsDim     = Color(red: 90/255,  green: 90/255,  blue: 90/255)
    static let wsLine    = Color.white.opacity(0.08)
    static let wsRed     = Color(red: 255/255, green: 77/255,  blue: 77/255)
    static let wsGreen   = Color(red: 52/255,  green: 211/255, blue: 153/255)
    static let wsBlue    = Color(red: 96/255,  green: 165/255, blue: 250/255)
}

extension Font {
    static func monoBody(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    static func label(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}
