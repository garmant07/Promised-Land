import Foundation

enum SpriteMove: String, CaseIterable, Decodable {
    case build, grow, flow, lay, rise, step, fly, swarm, drift, scatter, sail, roll
    case raise, unfurl, glow, shine, ring, write, spin, leap, part, fall, drop
}

struct SpriteMoves: Decodable {
    let ms: [String: Int]
    let moves: [String: SpriteMove]

    static let shared: SpriteMoves? = {
        guard let url = Bundle.main.url(forResource: "sprite_moves", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(SpriteMoves.self, from: data)
    }()

    func durationMilliseconds(for move: SpriteMove) -> Int? { ms[move.rawValue] }
    func move(for sprite: String) -> SpriteMove? { moves[sprite] }
}
