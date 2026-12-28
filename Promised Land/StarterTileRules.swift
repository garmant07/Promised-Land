import CoreGraphics
import Foundation

enum StarterTileDropResult: Equatable {
    case accepted
    case conflict
    case tooFar
    case starterReserved
}

enum StarterRevealDecision: Equatable {
    case play
    case markSeen
    case neither
}

/// Pure decisions shared by the island views and their tests.
enum StarterTileRules {
    static func walkCrossesStarter(from: CGPoint, to: CGPoint, rect: CGRect) -> Bool {
        guard rect.width > 0, rect.height > 0 else { return false }
        var tMin: CGFloat = 0
        var tMax: CGFloat = 1
        for (start, delta, lower, upper) in [(from.x, to.x - from.x, rect.minX, rect.maxX),
                                             (from.y, to.y - from.y, rect.minY, rect.maxY)] {
            if abs(delta) < .ulpOfOne {
                if start >= lower && start <= upper { continue }
                return false
            }
            let a = (lower - start) / delta
            let b = (upper - start) / delta
            tMin = max(tMin, min(a, b))
            tMax = min(tMax, max(a, b))
            if tMin > tMax { return false }
        }
        return tMax >= 0 && tMin <= 1
    }

    static func cornerToWalkAround(from: CGPoint, to: CGPoint, rect: CGRect) -> CGPoint? {
        guard walkCrossesStarter(from: from, to: to, rect: rect) else { return nil }
        let corners = [CGPoint(x: rect.minX - 0.5, y: rect.minY - 0.5),
                       CGPoint(x: rect.maxX + 0.5, y: rect.minY - 0.5),
                       CGPoint(x: rect.minX - 0.5, y: rect.maxY + 0.5),
                       CGPoint(x: rect.maxX + 0.5, y: rect.maxY + 0.5)]
        return corners.filter {
            !walkCrossesStarter(from: from, to: $0, rect: rect)
                && !walkCrossesStarter(from: $0, to: to, rect: rect)
        }.min {
            hypot($0.x - from.x, $0.y - from.y) + hypot(to.x - $0.x, to.y - $0.y)
                < hypot($1.x - from.x, $1.y - from.y) + hypot(to.x - $1.x, to.y - $1.y)
        }
    }

    static func dropResult(conflict: Bool, tooFar: Bool,
                           starterWasFree: Bool, starterIsNowBlocked: Bool) -> StarterTileDropResult {
        if conflict { return .conflict }
        if tooFar { return .tooFar }
        if starterWasFree && starterIsNowBlocked { return .starterReserved }
        return .accepted
    }

    static func extraCell(tiles: [Island.Tile], openLand: Set<Island.Tile>, taken: Set<Island.Tile>,
                          starter: CGRect, reference: CGPoint) -> Island.Tile? {
        tiles.filter { tile in
            openLand.contains(tile) && !taken.contains(tile)
                && !starter.contains(CGPoint(x: CGFloat(tile.x) + 0.5, y: CGFloat(tile.y) + 0.5))
        }.min {
            hypot(CGFloat($0.x) + 0.5 - reference.x, CGFloat($0.y) + 0.5 - reference.y)
                < hypot(CGFloat($1.x) + 0.5 - reference.x, CGFloat($1.y) + 0.5 - reference.y)
        }
    }

    static func revealDecision(gardenSeen: Int, starterSeen: Bool, starterFilled: Bool) -> StarterRevealDecision {
        if gardenSeen < 0 { return starterFilled ? .markSeen : .neither }
        if starterSeen || !starterFilled { return .neither }
        return .play
    }

    static func fillsQuietly(wasFilled: Bool, isFilled: Bool) -> Bool {
        !wasFilled && isFilled
    }
}
