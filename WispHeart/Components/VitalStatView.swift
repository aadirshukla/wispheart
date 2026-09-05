import SwiftUI

struct VitalStatView: View {
    var label: String
    var value: String
    var unit: String
    var valueColor: Color = .wsText
    var borders: Edge.Set = []

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.monoBody(11, weight: .semibold))
                .foregroundStyle(Color.wsMuted)
                .tracking(1)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.monoBody(26, weight: .semibold))
                    .foregroundStyle(valueColor)
                Text(unit)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.wsMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .overlay {
            Rectangle()
                .fill(Color.wsLine)
                .frame(maxWidth: .infinity, maxHeight: 1)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}

struct MonoLabel: View {
    var text: String
    var color: Color = .wsMuted

    var body: some View {
        Text(text)
            .font(.monoBody(11, weight: .semibold))
            .foregroundStyle(color)
            .tracking(1)
    }
}
