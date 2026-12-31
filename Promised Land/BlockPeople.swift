import JavaScriptCore
import SwiftUI
import UIKit

@MainActor
final class BlockPeople {
    static let shared = BlockPeople()

    nonisolated struct Figure {
        let bounds: CGRect
        let polygonCount: Int

        let stroke: CGFloat
        private let colours: [CGColor]
        private let shapes: [(path: CGPath, colour: Int)]

        private struct Drawing: Decodable {
            let stroke: CGFloat
            let colours: [String]
            let polygons: [[CGFloat]]
            let bounds: [CGFloat]
        }

        init?(json: String) {
            guard let drawing = try? JSONDecoder().decode(Drawing.self, from: Data(json.utf8)),
                  drawing.bounds.count == 4 else { return nil }
            let colours = drawing.colours.compactMap { hex -> CGColor? in
                guard let rgb = UInt32(hex.dropFirst(hex.hasPrefix("#") ? 1 : 0), radix: 16) else { return nil }
                return CGColor(srgbRed: CGFloat(rgb >> 16) / 255,
                               green: CGFloat((rgb >> 8) & 255) / 255,
                               blue: CGFloat(rgb & 255) / 255, alpha: 1)
            }
            guard colours.count == drawing.colours.count,
                  drawing.polygons.allSatisfy({ polygon in
                      polygon.count >= 7 && polygon.count % 2 == 1 &&
                      Int(exactly: polygon[0]).map(colours.indices.contains) == true
                  }) else { return nil }
            self.colours = colours
            stroke = drawing.stroke
            shapes = drawing.polygons.map { polygon in
                let path = CGMutablePath()
                path.move(to: CGPoint(x: polygon[1], y: polygon[2]))
                for index in stride(from: 3, to: polygon.count, by: 2) {
                    path.addLine(to: CGPoint(x: polygon[index], y: polygon[index + 1]))
                }
                path.closeSubpath()
                return (path, Int(polygon[0]))
            }
            polygonCount = shapes.count
            bounds = CGRect(x: drawing.bounds[0], y: drawing.bounds[1],
                            width: drawing.bounds[2] - drawing.bounds[0],
                            height: drawing.bounds[3] - drawing.bounds[1])
        }

        func paint(in context: GraphicsContext, scale: CGFloat, ground: CGPoint) {
            var context = context
            context.translateBy(x: ground.x, y: ground.y)
            context.scaleBy(x: scale, y: scale)
            for shape in shapes {
                let path = Path(shape.path)
                let colour = Color(cgColor: colours[shape.colour])
                context.fill(path, with: .color(colour))
                if stroke > 0 {
                    context.stroke(path, with: .color(colour), style: StrokeStyle(lineWidth: stroke, lineJoin: .round))
                }
            }
        }

        // The island rasterizes into Core Graphics on its worker. Both painters use these same paths and colours.
        func paint(in context: CGContext) {
            context.setLineWidth(stroke)
            context.setLineJoin(.round)
            for shape in shapes {
                let colour = colours[shape.colour]
                context.setFillColor(colour)
                context.addPath(shape.path)
                context.fillPath()
                if stroke > 0 {
                    context.setStrokeColor(colour)
                    context.addPath(shape.path)
                    context.strokePath()
                }
            }
        }
    }

    private enum Key: Hashable {
        case player(AvatarConfig, Int, Int)
        case character(String, Int, Int, Bool)
        case stand
    }

    nonisolated final class Script {
        private lazy var context: JSContext? = {
            guard let url = Bundle.main.url(forResource: "block_people", withExtension: "txt"),
                  let source = try? String(contentsOf: url, encoding: .utf8),
                  let context = JSContext(), context.evaluateScript(source) != nil,
                  context.exception == nil else {
                assertionFailure("Could not load the block people script")
                return nil
            }
            return context
        }()

        func call(_ name: String, _ arguments: [Any] = []) -> String? {
            guard let script = context else { return nil }
            script.exception = nil
            guard let value = script.objectForKeyedSubscript(name)?.call(withArguments: arguments),
                  script.exception == nil, value.isString else {
                assertionFailure("Block people script failed in \(name)")
                return nil
            }
            return value.toString()
        }
    }

    private let script = Script()
    private var figures: [Key: Figure] = [:]
    private var memoryWarnings: Task<Void, Never>?
    private(set) var drawCalls = 0

    init() {
        memoryWarnings = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didReceiveMemoryWarningNotification) {
                self?.figures.removeAll()
            }
        }
    }

    deinit {
        memoryWarnings?.cancel()
    }

    lazy var characterIDs: [String] = {
        script.call("characterIDs")?.split(separator: ",").map(String.init) ?? []
    }()

    func player(_ look: AvatarConfig, facing: Int, step: Int = 0) -> Figure? {
        cached(.player(look, facing, step)) {
            guard let data = try? JSONEncoder().encode(look) else { return nil }
            return playerJSON(String(decoding: data, as: UTF8.self), facing: facing, step: step)
        }
    }

    func character(_ id: String, facing: Int, step: Int = 0, walking: Bool = false) -> Figure? {
        cached(.character(id, facing, step, walking)) {
            characterJSON(id, facing: facing, step: step, walking: walking)
        }
    }

    func stand() -> Figure? { cached(.stand) { standJSON() } }

    func playerJSON(_ look: String, facing: Int, step: Int) -> String? {
        drawCalls += 1
        return script.call("drawPlayer", [look, facing, step])
    }

    func characterJSON(_ id: String, facing: Int, step: Int, walking: Bool) -> String? {
        drawCalls += 1
        return script.call("drawCharacter", [id, facing, step, walking])
    }

    func standJSON() -> String? {
        drawCalls += 1
        return script.call("drawStand")
    }

    private func cached(_ key: Key, draw: () -> String?) -> Figure? {
        if let figure = figures[key] { return figure }
        guard let json = draw(), !json.isEmpty else { return nil }
        guard let figure = Figure(json: json) else {
            assertionFailure("Invalid block people drawing")
            return nil
        }
        if figures.count == 400, let keyToEvict = figures.keys.first {
            figures.removeValue(forKey: keyToEvict)
        }
        figures[key] = figure
        return figure
    }
}

enum BlockPersonFraming {
    case fitted, face, whole
}

struct BlockPersonCanvas: View {
    let figure: BlockPeople.Figure?
    var framing: BlockPersonFraming = .fitted

    var body: some View {
        Canvas { context, size in
            guard let figure else { return }
            let scale: CGFloat
            let ground: CGPoint
            switch framing {
            case .fitted:
                let bounds = figure.bounds
                guard bounds.width > 0, bounds.height > 0 else { return }
                scale = min(size.width / bounds.width, size.height / bounds.height)
                ground = CGPoint(x: size.width / 2 - bounds.midX * scale,
                                 y: size.height - bounds.maxY * scale)
            case .face:
                scale = 0.01647 * size.height
                ground = CGPoint(x: size.width / 2, y: 1.42 * size.height)
            case .whole:
                scale = 0.01 * size.height
                ground = CGPoint(x: size.width / 2, y: 0.91 * size.height)
            }
            figure.paint(in: context, scale: scale, ground: ground)
        }
    }
}

struct AvatarView: View {
    let config: AvatarConfig
    var facing = 0
    var framing: BlockPersonFraming = .fitted

    var body: some View {
        BlockPersonCanvas(figure: BlockPeople.shared.player(config, facing: facing), framing: framing)
            .accessibilityHidden(true)
    }
}

#Preview("Player") {
    AvatarView(config: AvatarConfig())
        .frame(width: 90, height: 144)
}

#if DEBUG
/// The approved Journey figures in all four directions (-avatarGallery).
struct AvatarGallery: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(BlockPeople.shared.characterIDs, id: \.self) { id in
                    VStack(spacing: 4) {
                        HStack(spacing: 8) {
                            ForEach(0..<4) { facing in
                                CharacterFigure(id: id, look: .default, facing: facing)
                                    .frame(maxWidth: 80)
                                    .frame(height: 100)
                            }
                        }
                        Text(id).font(.caption)
                    }
                }
            }
            .padding()
        }
        .background(Color.cream)
    }
}
#endif

struct CharacterStage: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var facing = 0
    let config: AvatarConfig
    var editable = false

    var body: some View {
        ZStack {
            drawing(BlockPeople.shared.stand())
                .accessibilityHidden(true)
            let figure = drawing(BlockPeople.shared.player(config, facing: facing))
            Group {
                if editable && !reduceMotion {
                    figure.modifier(CharacterBob())
                } else {
                    figure
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Preview of your character")
            if editable {
                VStack {
                    Spacer()
                    HStack {
                        turnButton("Turn left", icon: "chevron.left", increment: 1)
                        Spacer()
                        turnButton("Turn right", icon: "chevron.right", increment: 3)
                    }
                }
                .padding(10)
            }
        }
        .aspectRatio(1 / 0.68, contentMode: .fit)
        .frame(maxWidth: 420)
        .background(editable ? Earthy.sea : .clear, in: RoundedRectangle(cornerRadius: 18))
    }

    private func drawing(_ figure: BlockPeople.Figure?) -> some View {
        Canvas { context, size in
            let width = size.width
            figure?.paint(in: context, scale: 0.00585 * width,
                          ground: CGPoint(x: width / 2, y: 0.5116 * width))
        }
    }

    private func turnButton(_ label: LocalizedStringKey, icon: String, increment: Int) -> some View {
        Button {
            facing = (facing + increment) % 4
        } label: {
            Image(systemName: icon)
                .foregroundStyle(theme.accent)
                .frame(width: 44, height: 44)
                .background(theme.card, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

private struct CharacterBob: ViewModifier {
    @State private var phase = 0.0

    func body(content: Content) -> some View {
        content
            .modifier(CharacterBobOffset(phase: phase).ignoredByLayout())
            .onAppear {
                withAnimation(.linear(duration: .pi).repeatForever(autoreverses: false)) {
                    phase = 2 * .pi
                }
            }
    }
}

@Animatable
private struct CharacterBobOffset: GeometryEffect {
    var phase: Double

    func effectValue(size: CGSize) -> ProjectionTransform {
        let rise = max(0, sin(phase)) * 0.004 * size.width
        return ProjectionTransform(CGAffineTransform(translationX: 0, y: -rise))
    }
}

#Preview("Character stage") {
    CharacterStage(config: AvatarConfig(), editable: true)
        .padding()
}
