import CoreGraphics

struct BrightnessCurve {
    let rising: Bool
    let original: Double
    var points: [CGPoint]?

    var handles: [CGPoint] {
        points ?? [CGPoint(x: 0.5, y: level(at: 0.5))]
    }

    func level(at time: Double) -> Double {
        let start = CGPoint(x: 0, y: rising ? 0 : 1)
        let end = CGPoint(x: 1, y: rising ? 1 : 0)
        guard let points, !points.isEmpty else {
            return sunset_fade(time, rising ? 1 : 0, original)
        }
        let index = points.firstIndex { $0.x >= time } ?? points.count
        let a = index == 0 ? start : points[index - 1]
        let b = index == points.count ? end : points[index]
        let width = b.x - a.x
        let t = (time - a.x) / width
        let slope = (b.y - a.y) / width
        let left = index == 0 ? slope : tangent(index > 1 ? points[index - 2] : start, a, b)
        let right = index == points.count ? slope : tangent(a, b, index + 1 < points.count ? points[index + 1] : end)
        let u = 1 - t
        return a.y + (b.y - a.y) * t * t * (3 - 2 * t) + width * t * u * (u * left - t * right)
    }

    private func tangent(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Double {
        let p = (b.y - a.y) / (b.x - a.x)
        let q = (c.y - b.y) / (c.x - b.x)
        return p * q > 0 ? 2 * p * q / (p + q) : 0
    }
}
