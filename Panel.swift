import SwiftUI

struct Panel: View {
    @ObservedObject var light: Lighting
    let close: () -> Void
    private static let sunset = 0xE43E20
    @AppStorage("accentRGB") private var rgb = Panel.sunset
    private typealias LocalState<Value> = SwiftUI.State<Value>
    private enum Page { case curves, schedule, saved, manual }
    @LocalState private var page = Page.curves
    @LocalState private var manualLevel: Double?

    private var accent: Color {
        Color(.sRGB, red: Double(rgb >> 16) / 255, green: Double(rgb >> 8 & 255) / 255,
              blue: Double(rgb & 255) / 255)
    }

    private func setAccent(_ color: Color) {
        guard let c = NSColor(color).usingColorSpace(.sRGB) else { return }
        func byte(_ channel: CGFloat) -> Int { Int((channel * 255).rounded()) }
        rgb = (byte(c.redComponent) << 16) | (byte(c.greenComponent) << 8) | byte(c.blueComponent)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "sunset.fill").font(.title).foregroundStyle(accent.gradient)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sunset").font(.title3.bold())
                    Text(light.status).font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
                Toggle("Automatic lighting", isOn: $light.settings.enabled).labelsHidden().toggleStyle(.switch)
            }
            Divider()
            level("When active", $light.settings.typing)
            level("When idle", $light.settings.idle)
            Picker("Trackpad", selection: Binding(get: { light.settings.trigger ?? .off },
                                                  set: { light.settings.trigger = $0 })) {
                ForEach(PadTrigger.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            HStack {
                Text("Dim after")
                Spacer()
                Picker("Dim after", selection: $light.settings.delay) {
                    ForEach([1, 2, 3, 5, 10, 15, 30, 60, 120, 300], id: \.self) { seconds in
                        Text(seconds < 60 ? "\(seconds) sec" : "\(seconds / 60) min").tag(Double(seconds))
                    }
                }.labelsHidden().fixedSize()
            }
            HStack(spacing: 18) {
                acceleration("Fade in", $light.settings.riseAcceleration)
                acceleration("Fade out", $light.settings.fallAcceleration)
            }
            Picker("Settings", selection: $page) {
                Text("Curves").tag(Page.curves)
                Text("Schedule").tag(Page.schedule)
                Text("Saved").tag(Page.saved)
                Text("Manual").tag(Page.manual)
            }.pickerStyle(.segmented).labelsHidden()
            Group {
                switch page {
                case .curves:
                    VStack(spacing: 8) {
                        HStack(spacing: 18) {
                            curveEditor("Fade in", rising: true)
                            curveEditor("Fade out", rising: false)
                        }
                        Text("Click to add · Drag to preview · Option-click to remove")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                case .schedule: schedule
                case .saved: Configurations(light: light, accent: $rgb, defaultAccent: Self.sunset)
                case .manual: manual
                }
            }.frame(height: 162).transaction { $0.animation = nil }
            Divider()
            LoginToggle()
            HStack {
                ColorPicker("Accent", selection: Binding(get: { accent }, set: setAccent), supportsOpacity: false)
                    .fixedSize()
                if rgb != Self.sunset {
                    Button { rgb = Self.sunset } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }.buttonStyle(.plain).help("Reset accent").accessibilityLabel("Reset accent")
                }
                Spacer()
                Button("Quit Sunset") { NSApp.terminate(nil) }.keyboardShortcut("q")
                Button("Done", action: close).keyboardShortcut(.cancelAction).buttonStyle(.borderedProminent)
            }
        }
        .padding(18).frame(width: 358).fixedSize(horizontal: false, vertical: true).tint(accent)
    }

    private var manual: some View {
        VStack(spacing: 16) {
            TimelineView(.periodic(from: .now, by: 0.25)) { _ in
                if let brightness = manualLevel ?? light.keyboardBrightness() {
                    level("Keyboard brightness", Binding(get: { brightness }, set: { value in
                        manualLevel = value
                        light.setKeyboardBrightness(value)
                    }), editing: { if !$0 { manualLevel = nil } })
                } else {
                    Text("Keyboard control unavailable")
                }
            }
            Group {
                if light.settings.enabled {
                    Text("Moving the slider pauses automatic lighting.")
                        .font(.callout).foregroundStyle(.secondary)
                } else {
                    Button("Resume automatic lighting") { light.settings.enabled = true }
                }
            }.frame(height: 28)
        }
    }

    private var schedule: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Daily schedule").fontWeight(.medium)
                Spacer()
                Toggle("Daily schedule", isOn: $light.settings.scheduled).labelsHidden().toggleStyle(.switch)
            }
            HStack {
                clock("On", $light.settings.start)
                Spacer()
                clock("Off", $light.settings.end)
            }.disabled(!light.settings.scheduled)
            Text(!light.settings.scheduled || light.settings.start == light.settings.end
                 ? "Active all day" : "Backlight off outside these hours")
                .font(.callout).foregroundStyle(.secondary)
        }
        .onAppear { DispatchQueue.main.async { NSApp.keyWindow?.makeFirstResponder(nil) } }
    }

    private func level(_ title: String, _ value: Binding<Double>, editing: @escaping (Bool) -> Void = { _ in }) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(title).fontWeight(.medium)
                Spacer()
                Text("\(value.wrappedValue.formatted(.number.precision(.fractionLength(0...1))))%")
                    .monospacedDigit().foregroundStyle(.secondary)
            }
            Slider(value: Binding(get: {
                let level = value.wrappedValue
                return level < 1 ? level * 2 : level + 1
            }, set: { position in
                let step = position.rounded()
                value.wrappedValue = step < 2 ? step / 2 : step - 1
            }), in: 0...101, onEditingChanged: editing) { Text(title) }.labelsHidden()
                .accessibilityValue("\(value.wrappedValue.formatted())%")
        }
    }

    private func curveEditor(_ title: String, rising: Bool) -> some View {
        let curve = light.settings.curve(rising: rising)
        return VStack(spacing: 5) {
            HStack {
                Text(title).fontWeight(.medium)
                Spacer()
                Button { light.setPoints(nil, rising: rising) } label: {
                    Image(systemName: "arrow.counterclockwise")
                }.buttonStyle(.plain).disabled(curve.original == 0 && curve.points == nil)
                    .accessibilityLabel("Reset \(title) curve")
            }
            DraggableCurve(curve: curve, light: light, accent: accent)
                .accessibilityLabel("\(title) curve")
        }
    }

    private func acceleration(_ title: String, _ value: Binding<Double?>) -> some View {
        let range = Settings.accelerationRange
        let position = Binding<Double>(
            get: { log2(value.wrappedValue ?? Settings.defaultAcceleration) },
            set: { value.wrappedValue = exp2($0) }
        )
        return VStack(spacing: 4) {
            Text(title).fontWeight(.medium).frame(maxWidth: .infinity, alignment: .leading)
            Slider(value: position, in: log2(range.lowerBound)...log2(range.upperBound)) {
                Text("\(title) acceleration")
            }.labelsHidden()
            HStack {
                Text("Slower")
                Spacer()
                Text("Faster")
            }.font(.caption).foregroundStyle(.secondary)
        }
    }

    private func clock(_ title: String, _ minutes: Binding<Int>) -> some View {
        let time = Binding<Date>(get: {
            Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 15,
                hour: minutes.wrappedValue / 60, minute: minutes.wrappedValue % 60))!
        }, set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            minutes.wrappedValue = parts.hour! * 60 + parts.minute!
        })
        return DatePicker(title, selection: time, displayedComponents: .hourAndMinute).fixedSize()
    }
}

private struct DraggableCurve: View {
    let curve: BrightnessCurve
    let light: Lighting
    let accent: Color
    private typealias LocalState<Value> = SwiftUI.State<Value>
    @LocalState private var draft: [CGPoint]?
    @LocalState private var selected: Int?
    @GestureState private var dragging = false

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let graph = BrightnessCurve(rising: curve.rising, original: curve.original, points: draft ?? curve.points)
            Canvas { context, size in
                var line = Path()
                for i in 0...120 {
                    let t = Double(i) / 120
                    let point = CGPoint(x: t * size.width, y: (1 - graph.level(at: t)) * size.height)
                    if i == 0 { line.move(to: point) } else { line.addLine(to: point) }
                }
                context.stroke(line, with: .color(accent), lineWidth: 2.5)
                for (index, point) in graph.handles.enumerated() {
                    let x = point.x * size.width
                    let y = (1 - point.y) * size.height
                    let r: CGFloat = selected == index ? 6 : 4
                    let dot = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
                    context.fill(dot, with: .color(accent))
                    context.stroke(dot, with: .color(.white), lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($dragging) { _, state, _ in state = true }
                .onChanged { drag in move(drag.location, in: size) }
                .onEnded { _ in
                    if let draft { light.setPoints(draft.isEmpty ? nil : draft, rising: curve.rising) }
                    finish()
                })
        }
        .frame(height: 90).padding(9)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .onChange(of: dragging) { _, active in if !active { finish() } }
        .onDisappear { finish() }
        .accessibilityElement()
        .accessibilityValue("\(curve.handles.count) points")
        .accessibilityAdjustableAction { direction in
            var points = curve.handles
            let i = points.count / 2
            points[i].y = min(1, max(0, points[i].y + (direction == .increment ? 0.05 : -0.05)))
            light.setPoints(points, rising: curve.rising)
        }
    }

    private func move(_ location: CGPoint, in size: CGSize) {
        let x = location.x / size.width
        let y = min(1, max(0, 1 - location.y / size.height))
        var points = draft ?? curve.handles
        if draft == nil {
            let nearest = points.indices.min { abs(points[$0].x - x) < abs(points[$1].x - x) }
            let hit = nearest.flatMap { abs(points[$0].x - x) * size.width < 8 ? $0 : nil }
            if NSEvent.modifierFlags.contains(.option) {
                if let hit { points.remove(at: hit); draft = points }
                return
            }
            if let hit {
                selected = hit
            } else {
                let index = points.firstIndex { $0.x > x } ?? points.count
                points.insert(CGPoint(x: x, y: y), at: index)
                selected = index
            }
        }
        guard let i = selected else { return }
        let lower = i == 0 ? 0.04 : points[i - 1].x + 0.06
        let upper = i == points.count - 1 ? 0.96 : points[i + 1].x - 0.06
        guard lower <= upper else { selected = nil; return }
        points[i] = CGPoint(x: min(upper, max(lower, x)), y: y)
        draft = points
        light.preview(y)
    }

    private func finish() {
        selected = nil
        draft = nil
        light.endPreview()
    }
}
