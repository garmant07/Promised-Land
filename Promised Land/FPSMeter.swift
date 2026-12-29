import SwiftUI
import QuartzCore
#if DEBUG
import Darwin
#endif

/// Times named pieces of the island's main-thread work (DEBUG only; a plain call in Release).
/// Read by the FPS overlay and by the `-perfLog` console log.
@MainActor
enum PerfProbe {
    #if DEBUG
    /// Seconds spent in each section, and how many times it ran, since the last report.
    static var totals: [String: (time: Double, calls: Int)] = [:]
    private static var worstGrowthDraw: Double = 0
    static let logging = ProcessInfo.processInfo.arguments.contains("-perfLog")
    static var enabled = AppPreferences.defaults.bool(forKey: "debug.fpsOverlay") || logging
    private static let launchTime = CACurrentMediaTime()
    private static var firstSceneDraw: CFTimeInterval?
    private static var scenePictureBuilds = 0
    private static var lastSceneTransition: String?
    private static var peakFootprint: UInt64 = 0

    /// Physical footprint from the app's own task, sampled once per logged second.
    static func memoryReport() -> String {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return "memory=unavailable" }
        peakFootprint = max(peakFootprint, info.phys_footprint)
        return String(format: "footprint=%.1fMiB sampledPeak=%.1fMiB", Double(info.phys_footprint) / 1_048_576,
                      Double(peakFootprint) / 1_048_576)
    }

    static func setEnabled(_ value: Bool) {
        enabled = value || logging
        totals.removeAll()
        RenderStats.reset()
        if logging { FrameCounter.logger.start() }
        else { FrameCounter.logger.stop() }
    }

    static func growthPhase(_ phase: String) {
        guard logging else { return }
        print(String(format: "GROWTH phase=%@ time=%.6f", phase, CACurrentMediaTime()))
    }

    static func sceneDraw() {
        guard logging else { return }
        if firstSceneDraw == nil {
            firstSceneDraw = CACurrentMediaTime()
            print(String(format: "SCENE firstDraw=%.0fms", (firstSceneDraw! - launchTime) * 1000))
        }
    }

    struct FrameCounters {
        var spriteImagesDrawn = 0
        var imagesLoadedOrDecoded = 0
        var alphaMeasurements = 0
        var opaqueMeasurements = 0
        var tallLayerRedraws = 0
        var scenePictureRenders = 0
    }

    static private(set) var frameCounters = FrameCounters()

    static func resetFrameCounters() { frameCounters = FrameCounters() }
    static func spriteImageDrawn() { frameCounters.spriteImagesDrawn += 1 }
    static func imageLoadedOrDecoded() { frameCounters.imagesLoadedOrDecoded += 1 }
    static func alphaMeasurement() { frameCounters.alphaMeasurements += 1 }
    static func opaqueMeasurement() { frameCounters.opaqueMeasurements += 1 }
    static func tallLayerRedraw() { frameCounters.tallLayerRedraws += 1 }

    static func scenePictureBuild(key: NSString) {
        frameCounters.scenePictureRenders += 1
        guard logging else { return }
        scenePictureBuilds += 1
        print("SCENE pictureBuild=\(scenePictureBuilds) key=\(key)")
    }

    static func reportFrame(_ label: String) {
        guard logging else { return }
        let c = frameCounters
        print("SCENE frame=\(label) sprites=\(c.spriteImagesDrawn) loaded=\(c.imagesLoadedOrDecoded) alpha=\(c.alphaMeasurements) opaque=\(c.opaqueMeasurements) tall=\(c.tallLayerRedraws) pictures=\(c.scenePictureRenders)")
    }

    static func sceneTransition(zoomBucket: CGFloat, baked: Bool, cacheKey: String, drawn: String) {
        guard logging else { return }
        let value = String(format: "zoom=%.2f baked=%@ key=%@ drawn=%@", zoomBucket, baked ? "yes" : "no", cacheKey, drawn)
        guard value != lastSceneTransition else { return }
        lastSceneTransition = value
        print("SCENE transition \(value)")
    }
    #endif

    @inline(__always)
    static func measure<T>(_ label: StaticString, _ body: () throws -> T) rethrows -> T {
        #if DEBUG
        guard enabled else { return try body() }
        let start = CACurrentMediaTime()
        defer {
            let key = "\(label)"
            let duration = CACurrentMediaTime() - start
            let old = totals[key] ?? (0, 0)
            totals[key] = (old.time + duration, old.calls + 1)
            if logging {
                if key == "growth.draw" {
                    worstGrowthDraw = max(worstGrowthDraw, duration)
                }
            }
        }
        #endif
        return try body()
    }

    struct GrowthPreparation {
        #if DEBUG
        private let start = CACurrentMediaTime()
        private var time: Double = 0
        private var worst: Double = 0
        #endif

        mutating func measure(_ work: () -> Void) {
            #if DEBUG
            guard PerfProbe.logging else { work(); return }
            let start = CACurrentMediaTime()
            work()
            let duration = CACurrentMediaTime() - start
            time += duration
            worst = max(worst, duration)
            #else
            work()
            #endif
        }

        func report() {
            #if DEBUG
            guard PerfProbe.logging else { return }
            print(String(format: "GROWTH prepare=%.3fms worstSlice=%.3fms elapsed=%.3fms",
                         time * 1000, worst * 1000, (CACurrentMediaTime() - start) * 1000))
            #endif
        }
    }

    #if DEBUG
    static func growthDrawReport() -> String {
        defer { worstGrowthDraw = 0 }
        guard let draw = totals["growth.draw"] else { return "" }
        return String(format: " | growthDraw total=%.3fms calls=%d worst=%.3fms",
                      draw.time * 1000, draw.calls, worstGrowthDraw * 1000)
    }
    #endif
}

#if DEBUG
/// DEBUG: frames per second, measured with a display link (Settings → Developer → FPS overlay).
/// The island is a SwiftUI `Canvas`, not SpriteKit, so the SpriteKit counters map like this:
/// - **nodes**: everything the island holds (items, villagers, travellers, Bible characters);
///   what SpriteKit would keep as nodes. Only what's on screen is ever looked at.
/// - **draws**: images, items and figures drawn in the last frame (`RenderStats`).
/// - **ms**: main-thread time per frame spent planning and drawing the island.
struct FPSMeter: View {
    @State private var counter = FrameCounter()

    var body: some View {
        Text("\(counter.fps) fps · \(counter.nodes) nodes · \(counter.draws) draws · \(counter.ms, format: .number.precision(.fractionLength(1))) ms")
            .font(.caption.monospacedDigit().weight(.bold))
            .foregroundStyle(counter.fps >= 55 ? Color.olive : counter.fps >= 40 ? Color.wheat : Color.terracotta)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.cream.opacity(0.9), in: Capsule())
            .onAppear { counter.start() }
            .onDisappear { counter.stop() }
            .accessibilityHidden(true)
    }
}

@MainActor @Observable
final class FrameCounter {
    private(set) var fps = 0
    private(set) var draws = 0
    private(set) var nodes = 0
    private(set) var ms: Double = 0
    @ObservationIgnored private var link: CADisplayLink?
    @ObservationIgnored private var frames = 0
    @ObservationIgnored private var since = CACurrentMediaTime()
    /// The longest gap between two frames in this window (a hitch shows here, not in the average).
    @ObservationIgnored private var lastFrame = CACurrentMediaTime()
    @ObservationIgnored private var worst: Double = 0
    /// With `-perfLog`, one counter runs for the whole session and prints once a second.
    @ObservationIgnored private let logs: Bool

    init(logs: Bool = false) { self.logs = logs }

    static let logger = FrameCounter(logs: true)

    func start() {
        // Not gated on `PerfProbe.enabled`: the overlay can appear before the setting's onChange
        // has turned timing on; `tick` stops the counter if timing is still off by the next frame.
        guard link == nil else { return }
        frames = 0
        worst = 0
        since = CACurrentMediaTime()
        lastFrame = since
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() { link?.invalidate(); link = nil }

    @objc private func tick() {
        guard PerfProbe.enabled else { stop(); return }
        frames += 1
        let now = CACurrentMediaTime()
        worst = max(worst, now - lastFrame)
        lastFrame = now
        let window = logs ? 1.0 : 0.5
        guard now - since >= window else { return }
        let elapsed = now - since
        fps = Int((Double(frames) / elapsed).rounded())
        draws = RenderStats.total
        nodes = RenderStats.nodes
        let island = PerfProbe.totals.values.reduce(0) { $0 + $1.time }
        ms = frames > 0 ? island / Double(frames) * 1000 : 0
        if logs {
            let parts = PerfProbe.totals.sorted { $0.key < $1.key }.map { key, v in
                String(format: "%@ %.2fms×%d", key, v.time / Double(frames) * 1000, v.calls)
            }
            print(String(format: "PERF fps=%d worst=%.1fms nodes=%d draws=%d ms/frame=%.2f | ", fps, worst * 1000, nodes, draws, ms)
                  + parts.joined(separator: " | ") + PerfProbe.growthDrawReport() + " | " + PerfProbe.memoryReport() + String(format: " | window=%.6f..%.6f frames=%d", since, now, frames))
        }
        // Only the logger empties the totals, so the overlay reads the same numbers it does.
        if logs || !PerfProbe.logging { PerfProbe.totals = [:] }
        frames = 0
        worst = 0
        since = now
    }
}
#endif

#if DEBUG
/// DEBUG: how long a screen takes to open, from the moment it's asked for to its first frame.
/// Prints "OPEN <name>: n ms" to the console (used with the `-open…` launch options).
@MainActor
enum OpenTiming {
    private static var started: [String: CFTimeInterval] = [:]

    static func begin(_ name: String) {
        guard PerfProbe.enabled else { return }
        started[name] = CACurrentMediaTime()
    }

    /// Called when the screen appears; reports once its first frame has gone out.
    static func end(_ name: String) {
        guard let start = started.removeValue(forKey: name), PerfProbe.enabled else { return }
        DispatchQueue.main.async {
            print(String(format: "OPEN %@: %.0f ms", name, (CACurrentMediaTime() - start) * 1000))
        }
    }

    /// The `-openDelay <seconds>` launch option: wait this long after launch before opening
    /// anything, so the timing isn't mixed up with launch.
    static var launchDelay: Double {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-openDelay"), i + 1 < args.count else { return 0 }
        return Double(args[i + 1]) ?? 0
    }

    /// The value after a launch option, if given.
    static func argument(_ flag: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
}
#endif

extension View {
    /// DEBUG: ends an `OpenTiming` measurement when this screen appears. No effect in Release.
    func debugOpenTiming(_ name: String) -> some View {
        #if DEBUG
        onAppear { OpenTiming.end(name) }
        #else
        self
        #endif
    }
}

extension View {
    /// DEBUG: "-openBook psalms" takes that book down from the shelf a second after this screen
    /// appears (as if tapped), timing it as "OPEN Book". No effect in Release.
    func debugOpenBook(_ path: Binding<NavigationPath>) -> some View {
        #if DEBUG
        onAppear {
            guard let id = OpenTiming.argument("-openBook"), let book = BibleCatalog.book(id: id) else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                OpenTiming.begin("Book")
                path.wrappedValue.append(book)
            }
        }
        #else
        self
        #endif
    }
}

extension View {
    /// DEBUG: "-autoScroll" scrolls this list to `target` and back over a few seconds, to measure
    /// scrolling with `-perfLog`. No effect in Release.
    func debugAutoScroll<ID: Hashable>(_ proxy: ScrollViewProxy, to target: ID?) -> some View {
        #if DEBUG
        onAppear {
            guard ProcessInfo.processInfo.arguments.contains("-autoScroll"), let target else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                print("SCROLL start")
                withAnimation(.linear(duration: 3)) { proxy.scrollTo(target, anchor: .bottom) }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                    withAnimation(.linear(duration: 3)) { proxy.scrollTo("top", anchor: .top) }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { print("SCROLL end") }
                }
            }
        }
        #else
        self
        #endif
    }
}
