import SwiftUI

struct MovementBarsView: View {
    var bars: [CGFloat]
    var barColor: Color = .wsGreen

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(Array(bars.enumerated()), id: \.offset) { _, h in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(barColor.opacity(Double(h) * 0.8 + 0.2))
                        .frame(maxWidth: .infinity)
                        .frame(height: geo.size.height * h)
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}

#Preview {
    MovementBarsView(bars: (0..<44).map { _ in CGFloat.random(in: 0.1...1.0) })
        .frame(height: 48)
        .padding()
        .background(Color.wsBG)
}
