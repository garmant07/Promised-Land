import SwiftUI

enum SpriteMotion {
    enum Shape {
        case face(points: [CGPoint], color: Color, opacity: CGFloat)
        case glow(center: CGPoint, edge: CGPoint, opacity: CGFloat)
    }

    struct Entry {
        let b: SpriteBlock
        let s: Int
        var zn: CGFloat = 0
        var h: CGFloat = 0
        var d: CGFloat = 0
        var gold = false
        var low = false
        var pole = false
    }

    struct Plan {
        let list: [Entry]
        let box: CGRect
        let changed: Int
        let gone: Bool
    }

    private struct PlanID: Hashable {
        let kind: SpriteMove
        let sprite: CodeSprite
        let old: CodeSprite?
    }

    private struct BlockKey: Hashable {
        let dimensions: [String]
        let colors: [Color]
        let pitch: CGFloat
    }

    private struct Recorded {
        let block: SpriteBlock
        let key: BlockKey
    }

    private static var blockCache: [CodeSprite: [Recorded]] = [:]
    private static var planCache: [PlanID: Plan] = [:]
    private static let blockwise: Set<SpriteMove> = [
        .build, .grow, .flow, .lay, .rise, .swarm, .scatter, .unfurl, .write, .spin, .part
    ]
    private static let woody: Set<Color> = [Earthy.wood, Earthy.woodDark, Earthy.woodDeep]

    static func clearCache() {
        blockCache.removeAll()
        planCache.removeAll()
    }

    private static func blocks(_ sprite: CodeSprite) -> [Recorded] {
        if let cached = blockCache[sprite] { return cached }
        let recorded = sprite.blocks().map { b in
            let dimensions = [b.u, b.v, b.z, b.a, b.b, b.h].map { x in
                // The only exact binary ties at one decimal place end in .25 or .75.
                if abs(x).truncatingRemainder(dividingBy: 0.5) == 0.25 {
                    return String(format: "%.1f", Double((x * 10).rounded() / 10))
                }
                return String(format: "%.1f", Double(x == 0 ? 0 : x))
            }
            return Recorded(block: b, key: BlockKey(
                dimensions: dimensions, colors: [b.colors.0, b.colors.1, b.colors.2], pitch: b.pitch
            ))
        }
        blockCache[sprite] = recorded
        return recorded
    }

    private static func clamp(_ x: CGFloat) -> CGFloat { max(0, min(1, x)) }
    private static func out(_ t: CGFloat) -> CGFloat { 1 - pow(1 - t, 3) }
    private static func back(_ t: CGFloat) -> CGFloat { 1 + 2.1 * pow(t - 1, 3) + 1.1 * pow(t - 1, 2) }
    private static func smooth(_ t: CGFloat) -> CGFloat { t * t * (3 - 2 * t) }

    private static func rnd(_ n: CGFloat) -> CGFloat {
        let x = sin(n * 127.1 + 311.7) * 43758.5453
        return x - floor(x)
    }

    static func plan(_ kind: SpriteMove, _ sprite: CodeSprite, replacing old: CodeSprite?) -> Plan {
        let id = PlanID(kind: kind, sprite: sprite, old: old)
        if let cached = planCache[id] { return cached }
        let new = blocks(sprite)
        var list: [Entry] = []
        if let old, old != sprite {
            let previous = blocks(old)
            var have: [BlockKey: Int] = [:]
            var left: [BlockKey: Int] = [:]
            for b in previous { have[b.key, default: 0] += 1 }
            let isNew = new.map { b in
                guard have[b.key, default: 0] > 0 else { return true }
                have[b.key, default: 0] -= 1
                left[b.key, default: 0] += 1
                return false
            }
            var after: [BlockKey?: [SpriteBlock]] = [:]
            var anchor: BlockKey?
            for b in previous {
                if left[b.key, default: 0] > 0 {
                    left[b.key, default: 0] -= 1
                    anchor = b.key
                } else {
                    after[anchor, default: []].append(b.block)
                }
            }
            list = after[nil, default: []].map { Entry(b: $0, s: -1) }
            for (b, arrives) in zip(new, isNew) {
                list.append(Entry(b: b.block, s: arrives ? 1 : 0))
                if !arrives, let leaving = after.removeValue(forKey: b.key) {
                    list.append(contentsOf: leaving.map { Entry(b: $0, s: -1) })
                }
            }
        } else {
            list = new.map { Entry(b: $0.block, s: old == sprite ? 0 : 1) }
        }

        let arrivals = list.indices.filter { list[$0].s == 1 }
        if let first = arrivals.first {
            let b = list[first].b
            var z0 = b.z, z1 = b.z, u0 = b.u, u1 = b.u, v0 = b.v, v1 = b.v
            for i in arrivals {
                let b = list[i].b
                z0 = min(z0, b.z)
                z1 = max(z1, b.z)
                u0 = min(u0, b.u)
                u1 = max(u1, b.u)
                v0 = min(v0, b.v)
                v1 = max(v1, b.v)
            }
            let du = u1 - u0, dv = v1 - v0, dz = z1 - z0
            let wide = du >= dv
            for i in arrivals {
                let b = list[i].b
                let zn = (b.z - z0) / (dz == 0 ? 1 : dz)
                let al = wide ? (b.u - u0) / (du == 0 ? 1 : du) : (b.v - v0) / (dv == 0 ? 1 : dv)
                let h = rnd(
                    (b.u / 22 + 0.5).rounded(.down) * 7
                        + (b.v / 22 + 0.5).rounded(.down) * 13
                        + (b.z / 40 + 0.5).rounded(.down) * 3
                )
                list[i].zn = zn
                list[i].h = h
                list[i].low = zn < 0.25 && (kind == .swarm || b.z < 14 || kind == .scatter)
                switch kind {
                case .build: list[i].d = zn * 0.85 + al * 0.15
                case .rise: list[i].d = zn * 0.5 + al * 0.2
                case .grow: list[i].d = zn * 0.6 + al * 0.4
                case .flow: list[i].d = al * 0.9 + zn * 0.1
                case .lay: list[i].d = al * 0.85 + zn * 0.15
                case .part: list[i].d = abs(al - 0.5) * 2
                case .swarm, .scatter: list[i].d = list[i].low ? 0 : h
                case .spin: list[i].d = zn * 0.6
                case .write: list[i].gold = b.colors.0 == Earthy.goldDome
                case .unfurl:
                    list[i].pole = woody.contains(b.colors.0)
                    list[i].d = 1 - zn
                default: break
                }
            }
            if kind == .write {
                let gold = arrivals.filter { list[$0].gold }.sorted { i, j in
                    let a = list[i].b, b = list[j].b
                    let delta = (a.u - a.v) - (b.u - b.v)
                    if delta != 0 { return delta < 0 }
                    if a.z != b.z { return a.z > b.z }
                    return i < j
                }
                for (i, index) in gold.enumerated() {
                    list[index].d = CGFloat(i) / CGFloat(gold.count)
                }
            }
        }

        var x0 = CGFloat.infinity, x1 = -CGFloat.infinity
        var y0 = CGFloat.infinity, y1 = -CGFloat.infinity
        for record in new {
            let b = record.block
            x0 = min(x0, b.u - b.v - b.a - b.b)
            x1 = max(x1, b.u - b.v + b.a + b.b)
            y0 = min(y0, (b.u + b.v) / 2 - b.z - b.h - (b.a + b.b) / 2 - b.pitch)
            y1 = max(y1, (b.u + b.v + b.a + b.b) / 2 - b.z)
        }
        let box = new.isEmpty ? .zero : CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
        let result = Plan(list: list, box: box, changed: arrivals.count, gone: list.contains { $0.s < 0 })
        planCache[id] = result
        return result
    }

    static func shapes(_ sprite: CodeSprite, replacing old: CodeSprite?, t: CGFloat) -> [Shape] {
        shapes(sprite, replacing: old, t: t, kind: SpriteMoves.shared?.move(for: sprite.rawValue) ?? .drop)
    }

    private static func blockMove(_ kind: SpriteMove, replacing old: CodeSprite?) -> SpriteMove? {
        if kind == .fall { return .build }
        if blockwise.contains(kind) { return kind }
        return old == nil ? nil : .build
    }

    static func prepare(_ kind: SpriteMove, _ sprite: CodeSprite, replacing old: CodeSprite?) {
        _ = plan(blockMove(kind, replacing: old) ?? .drop, sprite, replacing: old)
    }

    static func shapes(_ sprite: CodeSprite, replacing old: CodeSprite?, t: CGFloat, kind: SpriteMove) -> [Shape] {
        let up = old != nil, falls = kind == .fall
        let bk = blockMove(kind, replacing: old)
        let P = plan(bk ?? .drop, sprite, replacing: old)
        let B = P.box, cx = B.midX, wd = B.width, ht = B.height
        var transform = CGAffineTransform.identity
        func move(_ x: CGFloat, _ y: CGFloat) {
            transform = transform.translatedBy(x: x, y: y)
        }
        func turn(_ r: CGFloat, _ py: CGFloat = 0) {
            move(cx, py)
            transform = transform.rotated(by: r)
            move(-cx, -py)
        }
        func size(_ x: CGFloat, _ y: CGFloat) {
            move(cx, B.maxY)
            transform = transform.scaledBy(x: x, y: y)
            move(-cx, -B.maxY)
        }

        let e = out(t)
        var fade: CGFloat = 1
        if !up {
            switch kind {
            case .drop:
                let q = clamp(t / 0.55), n = clamp((t - 0.55) / 0.45)
                let s = sin(n * .pi) * (1 - n)
                move(0, -(1 - q * q) * 46)
                size(1 + s * 0.12, 1 - s * 0.16)
                fade = clamp(t * 6)
            case .step:
                let x = -(1 - e) * wd * 0.8, j = 1 - t
                move(x, x / 2 - abs(sin(t * .pi * 3.5)) * ht * 0.16 * j)
                turn(sin(t * .pi * 7) * 0.05 * j, B.maxY)
                fade = clamp(t * 5)
            case .fly:
                let j = 1 - smooth(t)
                move(-j * wd * 1.3, -pow(j, 1.6) * ht * 1.5 + sin(t * .pi) * 12)
                turn(j * 0.35 - sin(t * 16) * 0.05 * j)
                size(1, 1 + sin(t * 34) * 0.12 * j)
                fade = clamp(t * 4)
            case .drift:
                move(-(1 - e) * wd * 0.7, sin(t * 7) * 5 * (1 - t))
                fade = smooth(clamp(t * 1.6))
            case .sail:
                let x = -(1 - e) * wd * 0.75
                move(x, x / 2 + sin(t * 12) * 3 * (1 - t))
                turn(sin(t * 13) * 0.07 * (1 - t), B.maxY)
                fade = clamp(t * 3)
            case .roll:
                let x = -(1 - e) * wd * 0.85
                move(x, x / 2 - abs(sin(t * 22)) * 6 * (1 - t))
                turn(sin(t * 22) * 0.035 * (1 - t), B.maxY)
                fade = clamp(t * 4)
            case .raise:
                let q = back(clamp(t / 0.85))
                size(1 + 0.22 * (1 - e), max(0.02, q))
                fade = clamp(t * 5)
            case .glow:
                let q = clamp(t / 0.3)
                move(0, -(1 - q * q) * 34)
                fade = clamp(t * 7)
            case .shine:
                move(0, -(1 - e) * ht * 0.4)
                fade = smooth(clamp(t * 2.2))
            case .ring:
                let q = clamp(t / 0.32), n = clamp((t - 0.32) / 0.68)
                move(0, -(1 - q * q) * 40)
                turn(sin(n * .pi * 8) * 0.09 * (1 - n), B.maxY)
                fade = clamp(t * 7)
            case .leap:
                let q = clamp(t / 0.8)
                move(-(1 - q) * wd * 0.45, (1 - q) * ht * 0.25 - sin(q * .pi) * ht * 0.75)
                turn(-(1 - q) * 0.7 + sin(q * .pi) * 0.15)
                fade = clamp(t * 6)
            default: break
            }
        }
        if kind == .grow {
            let s = sin(t * .pi * 3) * 0.07 * t * (1 - t) * 2.4
            transform = CGAffineTransform(a: 1, b: 0, c: -s, d: 1, tx: 0, ty: 0).concatenating(transform)
        }
        if falls && t < 0.4 { move(sin(t * 90) * 2.4, 0) }
        if kind == .spin { move((1 - e) * -50, 0) }

        let T0: CGFloat = falls ? 0.5 : P.gone ? 0.12 : 0
        let T = clamp((t - T0) / (1 - T0))
        let W: CGFloat
        switch bk {
        case .build, .lay: W = 0.34
        case .rise: W = 0.55
        case .flow: W = 0.4
        case .part: W = 0.45
        case .spin, .unfurl: W = 0.6
        default: W = 0.5
        }

        var result: [Shape] = []
        result.reserveCapacity(P.list.count * 4)
        for q in P.list {
            var (u, v, z, a, b, h) = (q.b.u, q.b.v, q.b.z, q.b.a, q.b.b, q.b.h)
            var A = fade
            if kind == .leap && !up && z < 2 && h < 7 {
                A *= clamp((t - 0.74) * 8)
                if A <= 0 { continue }
            }
            if q.s < 0 {
                if falls {
                    let n = clamp((t - 0.12 - 0.12 * rnd(u + v * 3 + z)) / 0.42)
                    A *= 1 - smooth(clamp((n - 0.55) / 0.45))
                    z = max(0, z * (1 - n * n))
                    u += (rnd(z + u) - 0.4) * 26 * n
                    v += (rnd(z + v + 9) - 0.4) * 26 * n
                } else {
                    let n = clamp(t / 0.4)
                    A *= 1 - smooth(n)
                    z -= n * 4
                }
                if A <= 0 { continue }
            } else if q.s > 0, let bk {
                let r: CGFloat
                switch bk {
                case .unfurl: r = q.pole ? clamp(T / 0.4) : clamp((T - 0.3 - q.d * 0.2) / 0.5)
                case .write: r = q.gold ? clamp((T - 0.45 - q.d * 0.45) / 0.1) : clamp((T - q.zn * 0.25) / 0.2)
                default: r = clamp((T - q.d * (1 - W)) / W)
                }
                if r <= 0 { continue }
                let n = out(r)
                switch bk {
                case .unfurl:
                    if q.pole {
                        z *= n
                        h *= n
                    } else {
                        let n = back(r)
                        z += h * (1 - n)
                        h *= n
                    }
                    A *= clamp(r * 5)
                case .write:
                    A *= r
                    if !q.gold { z += (1 - out(r)) * 20 }
                case .build:
                    z += (1 - back(r)) * 30
                    A *= clamp(r * 5)
                case .lay:
                    z += (1 - back(r)) * 15
                    A *= clamp(r * 3)
                case .flow:
                    let m = 0.35 + 0.65 * n
                    a *= m
                    b *= m
                    A *= clamp(r * 2)
                    z += sin((T - q.d * 0.6) * 16) * 2.2 * (1 - T) * r
                case .rise, .part:
                    z *= n
                    h *= n
                    A *= clamp(r * 4)
                case .grow:
                    let m = max(0, back(r))
                    a *= m
                    b *= m
                    h *= m
                    z *= out(clamp(T / 0.75))
                    A *= clamp(r * 5)
                case .swarm where q.low, .scatter where q.low:
                    z *= n
                    h *= n
                    A *= clamp(r * 4)
                case .swarm:
                    let j = 1 - n
                    u -= j * 110
                    v += j * (q.h - 0.5) * 90
                    z += j * 70 + sin(T * 24 + q.h * 20) * 9 * j
                    A *= clamp(r * 4)
                case .scatter:
                    z += (1 - n) * 130
                    A *= clamp(r * 3)
                case .spin:
                    let w = (1 - n) * 7
                    let s = sin(w), o = cos(w), x = u * o - v * s
                    v = u * s + v * o
                    u = x
                    A *= clamp(r * 3)
                default: break
                }
            }
            paint(u, v, z, a, b, h, q.b.colors, q.b.pitch, clamp(A), transform, into: &result)
        }
        extras(kind, t, B, up, falls, P, into: &result)
        return result
    }

    private static func paint(
        _ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat,
        _ c: (Color, Color, Color), _ pitch: CGFloat, _ opacity: CGFloat,
        _ transform: CGAffineTransform, into result: inout [Shape]
    ) {
        let x = u - v, y = (u + v) / 2 - z, s = (a + b) / 2, d = (a - b) / 2
        let t = y - h
        func face(_ color: Color, _ p: (CGFloat, CGFloat)...) {
            let points = p.map { CGPoint(x: $0.0, y: $0.1).applying(transform) }
            result.append(.face(points: points, color: color, opacity: opacity))
        }
        face(c.0, (x - a - b, t - d), (x + a - b, t + s), (x + a - b, y + s), (x - a - b, y - d))
        face(c.1, (x + a - b, t + s), (x + a + b, t + d), (x + a + b, y + d), (x + a - b, y + s))
        if pitch > 0 {
            let q = t - pitch
            face(c.1, (x + a - b, t + s), (x + a, q + a / 2), (x + a + b, t + d), (x + a + b, t + d))
            face(c.2, (x - a - b, t - d), (x - a, q - a / 2), (x + a, q + a / 2), (x + a - b, t + s))
        } else {
            face(c.2, (x - a + b, t - s), (x + a + b, t + d), (x + a - b, t + s), (x - a - b, t - d))
        }
    }

    private static func extras(
        _ kind: SpriteMove, _ t: CGFloat, _ B: CGRect, _ up: Bool, _ falls: Bool,
        _ P: Plan, into result: inout [Shape]
    ) {
        let cx = B.midX, wd = B.width, y = B.maxY - wd * 0.22
        func dust(_ at: CGFloat, _ len: CGFloat, _ n: Int) {
            let d = clamp((t - at) / len)
            if d <= 0 || d >= 1 { return }
            for i in 0..<n {
                let w = CGFloat(i) / CGFloat(n) * 6.283 + 0.4
                let r = wd * (0.42 + 0.2 * out(d))
                let s = (5 + rnd(CGFloat(i)) * 4) * (1 - d * 0.5)
                let x = cx + cos(w) * r
                let q = y + sin(w) * r * 0.5 - sin(d * .pi) * 12 * rnd(CGFloat(i + 5))
                result.append(.face(points: [
                    CGPoint(x: x, y: q - s / 2), CGPoint(x: x + s, y: q),
                    CGPoint(x: x, y: q + s / 2), CGPoint(x: x - s, y: q)
                ], color: Color(red: 233 / 255, green: 211 / 255, blue: 170 / 255), opacity: (1 - d) * 0.8))
            }
        }
        if kind == .drop && !up { dust(0.5, 0.5, 6) }
        if kind == .build && P.changed > 0 { dust(up ? 0.12 : 0, 0.45, up ? 6 : 9) }
        if kind == .rise && P.changed > 0 { dust(0, 0.6, 10) }
        if falls { dust(0.3, 0.55, 14) }

        if kind == .leap {
            let d = clamp((t - 0.68) / 0.32)
            if d > 0 && d < 1 {
                for i in 0..<9 {
                    let w = CGFloat(i) / 9 * 6.283
                    let x = cx + cos(w) * wd * 0.5 * (0.6 + d * 0.5)
                    let q = y + sin(w) * wd * 0.22 - sin(d * .pi) * 40
                    result.append(.face(points: [
                        CGPoint(x: x - 4, y: q - 4), CGPoint(x: x + 4, y: q - 4),
                        CGPoint(x: x + 4, y: q + 4), CGPoint(x: x - 4, y: q + 4)
                    ], color: Earthy.waterShine, opacity: 1 - d))
                }
            }
        }

        if kind == .glow {
            let n = clamp((t - 0.25) / 0.75)
            if n > 0 && n < 1 {
                let f = sin(pow(n, 0.6) * .pi) * (1 + 0.12 * sin(t * 46))
                let r = max(wd, 70) * 0.95
                let gy = B.minY + (B.maxY - B.minY) * 0.3
                result.append(.glow(center: CGPoint(x: cx, y: gy), edge: CGPoint(x: cx + r, y: gy), opacity: clamp(f * 0.9)))
            }
        }

        if kind == .shine || kind == .scatter {
            for i in 0..<6 {
                let d = clamp((t - 0.2 - CGFloat(i) * 0.09) / 0.32)
                if d <= 0 || d >= 1 { continue }
                let s = sin(d * .pi) * (11 + wd * 0.03)
                let x = B.minX + wd * (0.08 + 0.84 * rnd(CGFloat(i + 2)))
                let q = B.minY + (B.maxY - B.minY) * (0.05 + 0.7 * rnd(CGFloat(i + 8)))
                let points = (0..<8).map { j in
                    let w = CGFloat(j) * .pi / 4, r = j % 2 == 0 ? s : s * 0.26
                    return CGPoint(x: x + sin(w) * r, y: q - cos(w) * r)
                }
                result.append(.face(points: points, color: Color(red: 255 / 255, green: 246 / 255, blue: 214 / 255), opacity: 0.95))
            }
        }
    }
}
