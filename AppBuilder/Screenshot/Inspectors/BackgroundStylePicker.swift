import SwiftUI
import SwiftData

struct BackgroundStylePicker: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var styleType: String
    @Binding var solidColorHex: String?
    @Binding var stops: [GradientStop]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Style", selection: $styleType) {
                ForEach(BackgroundStyleType.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type.rawValue)
                }
            }
            .pickerStyle(.segmented)
            
            if styleType == BackgroundStyleType.solid.rawValue {
                HStack {
                    Text("Color")
                    Spacer()
                    ColorPicker("", selection: Binding(
                        get: { Color(hex: solidColorHex ?? "#FFFFFF") },
                        set: { solidColorHex = $0.toHex() }
                    ))
                    .labelsHidden()
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gradient Stops")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ForEach(stops.sorted(by: { $0.offset < $1.offset }), id: \.internalId) { stop in
                        HStack(spacing: 8) {
                            ColorPicker("", selection: Binding(
                                get: { Color(hex: stop.colorHex) },
                                set: { stop.colorHex = $0.toHex() }
                            ))
                            .labelsHidden()
                            .frame(width: 30)
                            
                            Slider(value: Binding(
                                get: { stop.offset },
                                set: { stop.offset = $0 }
                            ), in: 0...1)
                            
                            Text("\(Int(stop.offset * 100))%")
                                .font(.caption.monospacedDigit())
                                .frame(width: 40)
                            
                            Button(action: { removeStop(stop) }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                            .disabled(stops.count <= 2)
                        }
                    }
                    
                    Button(action: addStop) {
                        Label("Add Stop", systemImage: "plus.circle")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }
        }
    }
    
    private func addStop() {
        let newOffset = (stops.map { $0.offset }.max() ?? 0.5) + 0.1
        let lastColor = stops.last?.colorHex ?? "#000000"
        let newStop = GradientStop(colorHex: lastColor, offset: min(newOffset, 1.0))
        stops.append(newStop)
    }
    
    private func removeStop(_ stop: GradientStop) {
        stops.removeAll { $0.internalId == stop.internalId }
        modelContext.delete(stop)
    }
}
