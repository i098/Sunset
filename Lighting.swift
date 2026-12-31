import Cocoa

enum PadTrigger: String, Codable, CaseIterable {
    case off = "Off"
    case touch = "Touch"
    case click = "Click"
    case both = "Both"

    var usesTouch: Bool { self == .touch || self == .both }
    var usesClicks: Bool { self == .click || self == .both }
}

struct Settings: Codable {
    var enabled = true
    var typing = 100.0
    var idle = 0.0
    var delay = 1.0
    var trigger: PadTrigger? = .click
    var riseAcceleration: Double? = 171.98469372939414
    var fallAcceleration: Double? = 312.446309335487
    var riseCurve: Double?
    var fallCurve: Double?
    var risePoints: [CGPoint]?
    var fallPoints: [CGPoint]?
    var scheduled = true
    var start = 18 * 60
    var end = 7 * 60

    static let accelerationRange = 0.25...4096.0
    static let defaultAcceleration = 64.0

    static func load(_ data: Data?) -> Settings {
        struct Durations: Decodable { let rise, fall: Double }
        let decoder = JSONDecoder()
        guard let data, var saved = try? decoder.decode(Settings.self, from: data) else { return Settings() }
        if saved.typing > 0 && saved.typing < 1 { saved.typing = 0.5 }
        if saved.idle > 0 && saved.idle < 1 { saved.idle = 0.5 }
        if let old = try? decoder.decode(Durations.self, from: data) {
            func acceleration(_ seconds: Double) -> Double {
                if seconds == 0 { return accelerationRange.upperBound }
                let distance = abs(saved.typing - saved.idle)
                guard distance > 0 else { return defaultAcceleration }
                return min(accelerationRange.upperBound, max(accelerationRange.lowerBound, 2 * distance / (seconds * seconds)))
            }
            saved.riseAcceleration = acceleration(old.rise)
            saved.fallAcceleration = acceleration(old.fall)
        }
        return saved
    }

    func curve(rising: Bool) -> BrightnessCurve {
        BrightnessCurve(rising: rising, original: (rising ? riseCurve : fallCurve) ?? 0,
                        points: rising ? risePoints : fallPoints)
    }
}

final class Lighting: ObservableObject {
    @Published var settings: Settings {
        didSet {
            UserDefaults.standard.set(try? JSONEncoder().encode(settings), forKey: "lighting")
            update()
        }
    }
    @Published private(set) var status = "Paused"
    private let client = openKeyboard()
    private var session: (key: UInt64, level: Float, automatic: Bool, suspended: Bool)?
    private var timer: Timer?
    private var source = 0.0
    private var current = 0.0
    private var target = -1.0
    private var lastFrame = 0.0
    private var travel = 0.0
    private var velocity = 0.0
    private var transition: BrightnessCurve?
    private var previewing = false
    private var audit = 0.0
    private var padReady = false
    private var retryPad = 0.0
    private var keyCount = Lighting.keyboardActivity()
    private var lastKey = -Double.infinity
    private var clickMonitor: Any?
    private var lastClick = -Double.infinity
    private var lastActivity = -Double.infinity
    private var pressedButtons = 0

    init() {
        settings = Settings.load(UserDefaults.standard.data(forKey: "lighting"))
    }

    func update() {
        guard settings.enabled else {
            stop()
            status = "Paused"
            return
        }
        if previewing { return }
        guard let client else { status = "Keyboard control unavailable"; return }
        if session == nil {
            guard let key = builtInKeyboard(client) else {
                status = "No built-in backlight found"
                poll(every: 5)
                return
            }
            let level = client.level(key)
            guard (0...1).contains(level) else { status = "Cannot read backlight"; poll(every: 5); return }
            session = (key, level, client.automatic(key), client.suspended(key))
            current = Double(level)
            if client.automatic(key) { _ = client.autoMode(false, key: key) }
            if !client.suspended(key) { _ = client.suspend(true, key: key) }
        }
        guard let key = session?.key else { return }
        let s = settings
        let parts = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let minute = Int32(parts.hour! * 60 + parts.minute!)
        let now = ProcessInfo.processInfo.systemUptime
        let (keys, pad) = inputAges(at: now)
        let quiet = min(keys, pad)
        let start = Int32(s.scheduled ? s.start : 0)
        let end = Int32(s.scheduled ? s.end : 0)
        let outside = s.scheduled && sunset_target(minute, start, end, quiet, s.delay, 1, 1) == 0
        if outside {
            lastActivity = -.infinity
        } else {
            lastActivity = max(lastActivity, now - quiet)
        }
        let idleTime = now - lastActivity
        let isActive = !outside && idleTime < s.delay
        let next = sunset_target(minute, start, end, idleTime, s.delay, s.typing / 100, s.idle / 100)
        if transition == nil && target == current && now >= audit {
            audit = now + 2
            let actual = Double(client.level(key))
            if abs(actual - current) > 0.0001 && (0...1).contains(actual) {
                current = actual
                target = -1
            }
        }
        if next != target {
            source = current
            target = next
            transition = target == source ? nil : s.curve(rising: target > source)
            travel = 0
            velocity = 0
            lastFrame = now
        }
        if let curve = transition {
            if isActive { lastActivity = now }
            advance(curve, at: now)
            guard writeLevel(current, client: client, key: key) else { return }
        }
        let label = phase(outside: outside, active: isActive, keys: keys, pad: pad)
        if status != label { status = label }
        poll(every: transition != nil ? 1.0 / 60 : (outside ? 1 : 0.1))
    }

    private func advance(_ curve: BrightnessCurve, at now: Double) {
        let dt = min(now - lastFrame, 0.05)
        lastFrame = now
        let acceleration = (curve.rising ? settings.riseAcceleration : settings.fallAcceleration)
            ?? Settings.defaultAcceleration
        let distance = abs(target - source)
        travel = sunset_travel(travel, velocity, acceleration / 100, dt, distance)
        velocity += acceleration / 100 * dt
        if travel == distance {
            current = target
            transition = nil
        } else {
            current = min(source, target) + distance * curve.level(at: travel / distance)
        }
    }

    private func builtInKeyboard(_ client: SunsetKeyboard) -> UInt64? {
        session?.key ?? client.identifiers()?.lazy.map(\.uint64Value).first(where: client.isKeyboardBuiltIn)
    }

    func keyboardBrightness() -> Double? {
        guard let client, let key = builtInKeyboard(client) else { return nil }
        let level = client.level(key)
        return (0...1).contains(level) ? Double(level) * 100 : nil
    }

    func setKeyboardBrightness(_ percent: Double) {
        guard let client, let key = builtInKeyboard(client) else {
            status = "Keyboard control unavailable"
            return
        }
        let level = Float(percent / 100)
        guard client.write(level, speed: 0, commit: true, key: key) else {
            status = "Cannot set keyboard brightness"
            return
        }
        if settings.enabled {
            session?.level = level
            settings.enabled = false
        }
        status = "Manual"
    }

    func setPoints(_ points: [CGPoint]?, rising: Bool) {
        var updated = settings
        if rising {
            updated.risePoints = points
            if points == nil { updated.riseCurve = nil }
        } else {
            updated.fallPoints = points
            if points == nil { updated.fallCurve = nil }
        }
        settings = updated
    }

    func preview(_ level: Double) {
        guard settings.enabled, let client, let key = session?.key else { return }
        let low = min(settings.idle, settings.typing)
        let percent = low + abs(settings.typing - settings.idle) * level
        guard writeLevel(percent / 100, client: client, key: key) else { return }
        previewing = true
        current = percent / 100
        status = "Preview · \(percent.formatted(.number.precision(.fractionLength(0...1))))%"
    }

    func endPreview() {
        guard previewing else { return }
        previewing = false
        target = -1
        update()
    }

    private func writeLevel(_ level: Double, client: SunsetKeyboard, key: UInt64) -> Bool {
        if client.write(Float(level), speed: 0, commit: false, key: key) { return true }
        stop()
        status = "Cannot set keyboard brightness"
        poll(every: 5)
        return false
    }

    private static func keyboardActivity() -> UInt32 {
        CGEventSource.counterForEventType(.combinedSessionState, eventType: .keyDown)
            &+ CGEventSource.counterForEventType(.combinedSessionState, eventType: .keyUp)
            &+ CGEventSource.counterForEventType(.combinedSessionState, eventType: .flagsChanged)
    }

    private func inputAges(at now: Double) -> (Double, Double) {
        let trigger = settings.trigger ?? .off
        if !trigger.usesTouch {
            if padReady { stopPad(); padReady = false }
            retryPad = 0
        } else if !padReady && now >= retryPad {
            padReady = startPad()
            retryPad = now + 5
        }
        let count = Self.keyboardActivity()
        if count != keyCount {
            keyCount = count
            lastKey = now
        }
        if trigger.usesClicks && clickMonitor == nil {
            let events: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown,
                                                 .leftMouseUp, .rightMouseUp, .otherMouseUp]
            clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: events) { [weak self] event in
                guard let self else { return }
                let button = 1 << event.buttonNumber
                if [.leftMouseDown, .rightMouseDown, .otherMouseDown].contains(event.type) {
                    self.pressedButtons |= button
                } else {
                    guard self.pressedButtons & button != 0 else { return }
                    self.pressedButtons &= ~button
                }
                self.lastClick = ProcessInfo.processInfo.systemUptime
                self.update()
            }
        } else if !trigger.usesClicks {
            stopClicks()
        }
        if pressedButtons != 0 {
            pressedButtons &= NSEvent.pressedMouseButtons
            lastClick = now
        }
        let touch = padReady ? touchIdle() : .infinity
        return (now - lastKey, min(touch, now - lastClick))
    }

    private func phase(outside: Bool, active: Bool, keys: Double, pad: Double) -> String {
        if settings.trigger?.usesTouch == true && !padReady { return "Touch unavailable" }
        if outside { return "Outside schedule" }
        if current > target { return "Dimming" }
        if current < target { return "Brightening" }
        if !active { return "Idle" }
        if min(keys, pad) >= settings.delay { return "Active" }
        return pad < keys ? "Pointer active" : "Typing"
    }

    private func poll(every interval: Double) {
        guard timer?.timeInterval != interval else { return }
        timer?.invalidate()
        let next = Timer(timeInterval: interval, repeats: true) { [weak self] _ in self?.update() }
        next.tolerance = interval / 10
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }

    private func stopClicks() {
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
        pressedButtons = 0
        lastClick = -.infinity
    }

    func stop() {
        previewing = false
        transition = nil
        stopClicks()
        lastKey = -.infinity
        lastActivity = -.infinity
        keyCount = Self.keyboardActivity()
        stopPad()
        padReady = false
        retryPad = 0
        timer?.invalidate()
        timer = nil
        guard let client, let saved = session else { return }
        _ = client.write(saved.level, speed: 0, commit: false, key: saved.key)
        if !saved.suspended { _ = client.suspend(false, key: saved.key) }
        if saved.automatic { _ = client.autoMode(true, key: saved.key) }
        session = nil
        target = -1
    }
}
