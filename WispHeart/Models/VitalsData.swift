import Foundation
import CoreGraphics

struct VitalsData {
    var hr: Int = 70
    var resp: Int = 14
    var spo2: Int = 98
    var snr: Int = 94
    var bField: Int = 46
    var movement: [CGFloat] = (0..<44).map { _ in CGFloat.random(in: 0.1...1.0) }

    var hrStatus: String {
        if hr < 50 { return "CRITICAL" }
        if hr < 60 { return "LOW" }
        if hr > 100 { return "HIGH" }
        return "NORMAL"
    }

    var hrColor: SwiftUI.Color {
        switch hrStatus {
        case "CRITICAL": return .wsRed
        case "LOW": return .wsBlue
        case "HIGH": return .wsAccent
        default: return .wsAccent
        }
    }

    var spo2Status: String { spo2 < 92 ? "LOW" : "OK" }

    mutating func tick() {
        hr   = Int.random(in: 67...73)
        resp = Int.random(in: 13...17)
        spo2 = Int.random(in: 96...99)
        snr  = Int.random(in: 88...96)
        bField = Int.random(in: 42...52)
        movement = (0..<44).map { _ in CGFloat.random(in: 0.06...1.0) }
    }

    mutating func simulateCardiac() {
        hr = 38; resp = 6; spo2 = 84; snr = 72
    }

    mutating func simulateOverdose() {
        hr = 112; resp = 4; spo2 = 88; snr = 68
    }

    mutating func reset() {
        hr = 70; resp = 14; spo2 = 98; snr = 94
        movement = (0..<44).map { _ in CGFloat.random(in: 0.1...1.0) }
    }
}

import SwiftUI
