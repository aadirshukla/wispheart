import SwiftUI

struct ECGView: View {
    var color: Color = .wsAccent
    var lineWidth: CGFloat = 1.5
    var amplitude: CGFloat = 0.38
    var alertMode: Bool = false

    @State private var phase: CGFloat = 0

    var body: some View {
        TimelineView(.animation) { tl in
            Canvas { ctx, size in
                let t = tl.date.timeIntervalSinceReferenceDate
                let path = ecgPath(in: size, time: t)
                ctx.stroke(path,
                           with: .color(alertMode ? .wsRed : color),
                           style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
        }
    }

    private func ecgPath(in size: CGSize, time: Double) -> Path {
        var path = Path()
        let w = size.width
        let h = size.height
        let mid = h * 0.5
        let amp = h * amplitude
        let speed: Double = 0.6
        let count = 200

        for i in 0...count {
            let x = CGFloat(i) / CGFloat(count) * w
            let t = Double(i) / Double(count) + time * speed
            let y = mid - CGFloat(ecgSample(t)) * amp
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        return path
    }

    private func ecgSample(_ t: Double) -> Double {
        let cycle = t.truncatingRemainder(dividingBy: 1.0)
        if alertMode {
            // Irregular / fibrillation-like
            return sin(cycle * .pi * 12) * 0.3 + sin(cycle * .pi * 7) * 0.5
        }
        // Normal sinus: flat → P → flat → QRS spike → T
        switch cycle {
        case 0..<0.10: return sin(cycle / 0.10 * .pi) * 0.15      // P wave
        case 0.10..<0.32: return 0
        case 0.32..<0.34: return -0.3                               // Q
        case 0.34..<0.38: return 1.0                                // R peak
        case 0.38..<0.42: return -0.2                               // S
        case 0.42..<0.60: return 0
        case 0.60..<0.80: return sin((cycle - 0.60) / 0.20 * .pi) * 0.28 // T
        default: return 0
        }
    }
}

#Preview {
    ECGView()
        .frame(height: 64)
        .background(Color.wsBG)
}
