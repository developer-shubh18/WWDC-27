import SwiftUI

/// The day's sky behind each situation. Decoration only: the clock, temperature
/// and exposure beside it are always given as text.
struct SkyScene: View, Animatable {
    var minute: Double
    var exposure: Double
    let scenario: WorkScenario
    /// Set when something covers the scene, so it stops using power unseen.
    var isPaused = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

    /// Lets the sun travel and the colors warm between two moments of the day.
    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(minute, exposure) }
        set { (minute, exposure) = (newValue.first, newValue.second) }
    }

    private var moves: Bool { !reduceMotion && !lowPower && !isPaused && scenePhase == .active }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !moves)) { timeline in
            let state = SkyPalette.state(minute: minute, exposure: exposure, moves: moves)
            let time = moves ? timeline.date.timeIntervalSinceReferenceDate : 0
            Canvas { context, size in
                drawSky(in: &context, size: size, state: state)
                drawForeground(in: &context, size: size)
                drawHeat(in: &context, size: size, state: state, time: time)
            }
        }
        .accessibilityHidden(true)
        .task {
            for await _ in NotificationCenter.default.notifications(named: .NSProcessInfoPowerStateDidChange).map({ _ in }) {
                lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
        }
    }

    private func drawSky(in context: inout GraphicsContext, size: CGSize, state: SkyState) {
        let area = Path(CGRect(origin: .zero, size: size))
        let sky = Gradient(colors: [Color(SkyPalette.top(exposure: exposure)), Color(SkyPalette.horizon(exposure: exposure))])
        context.fill(area, with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height * 0.85)))
        let sun = CGPoint(x: state.sunPosition.x * size.width, y: state.sunPosition.y * size.height)
        let radius = size.height * (0.09 + 0.05 * state.haze)
        let glow = Gradient(colors: [.white.opacity(0.8), Color(red: 1, green: 0.93, blue: 0.75).opacity(0.35), .white.opacity(0)])
        context.fill(area, with: .radialGradient(glow, center: sun, startRadius: radius * 0.8,
                                                 endRadius: radius * (2.4 + 3 * state.haze)))
        context.fill(Path(ellipseIn: CGRect(x: sun.x - radius, y: sun.y - radius, width: radius * 2, height: radius * 2)),
                     with: .color(Color(red: 1, green: 0.96, blue: 0.82)))
    }

    private func drawForeground(in context: inout GraphicsContext, size: CGSize) {
        let ground = size.height * 0.84
        let horizon = SkyPalette.horizon(exposure: exposure)
        let ink = SkyColor(red: 0.05, green: 0.27, blue: 0.27)
        let dark = Color(ink)
        // Solid tints, so the sun is hidden by what stands in front of it.
        let far = Color(horizon.mixed(with: ink, 0.22))
        let near = Color(horizon.mixed(with: ink, 0.42))
        switch scenario {
        case .delivery: drawStreet(in: &context, size: size, ground: ground, far: far, near: near)
        case .vending: drawMarket(in: &context, size: size, ground: ground, far: far, near: near)
        case .outdoor: drawSite(in: &context, size: size, ground: ground, far: far, near: near)
        }
        context.fill(Path(CGRect(x: 0, y: ground, width: size.width, height: size.height - ground)), with: .color(dark))
        switch scenario {
        case .delivery:
            place("figure.outdoor.cycle", at: 0.72, height: 0.42, in: &context, size: size, ground: ground, color: dark)
        case .vending:
            place("storefront.fill", at: 0.66, height: 0.42, in: &context, size: size, ground: ground, color: dark)
            place("figure.stand", at: 0.86, height: 0.32, in: &context, size: size, ground: ground, color: dark)
        case .outdoor:
            place("figure.walk", at: 0.60, height: 0.36, in: &context, size: size, ground: ground, color: dark)
            place("shippingbox.fill", at: 0.76, height: 0.18, in: &context, size: size, ground: ground, color: dark)
            place("shippingbox.fill", at: 0.87, height: 0.18, in: &context, size: size, ground: ground, color: dark)
            place("shippingbox.fill", at: 0.815, height: 0.18, in: &context, size: size, ground: ground - size.height * 0.17, color: dark)
        }
    }

    private func drawStreet(in context: inout GraphicsContext, size: CGSize, ground: CGFloat, far: Color, near: Color) {
        // Two rows of rooftops, the closer one darker and lower.
        for (heights, color) in [([0.42, 0.56, 0.38, 0.62, 0.46, 0.58, 0.40], far), ([0.24, 0.34, 0.20, 0.30, 0.38, 0.22, 0.32, 0.26, 0.36], near)] {
            let width = size.width / CGFloat(heights.count)
            for (index, height) in heights.enumerated() {
                let tall = size.height * height
                context.fill(Path(CGRect(x: CGFloat(index) * width, y: ground - tall, width: width + 0.5, height: tall)), with: .color(color))
            }
        }
    }

    private func drawMarket(in context: inout GraphicsContext, size: CGSize, ground: CGFloat, far: Color, near: Color) {
        let width = size.width / 5
        for index in 0..<5 {
            let left = CGFloat(index) * width
            let top = ground - size.height * 0.42
            let eave = ground - size.height * 0.28
            for post in [left + width * 0.14, left + width * 0.82] {
                context.fill(Path(CGRect(x: post, y: eave, width: 3, height: ground - eave)), with: .color(far))
            }
            context.fill(Path(CGRect(x: left + width * 0.14, y: ground - size.height * 0.12, width: width * 0.7, height: size.height * 0.12)), with: .color(far))
            // Striped awnings.
            let stripes = 4
            for stripe in 0..<stripes {
                let from = CGFloat(stripe) / CGFloat(stripes), to = CGFloat(stripe + 1) / CGFloat(stripes)
                var cloth = Path()
                cloth.move(to: CGPoint(x: left + width * (0.18 + 0.64 * from), y: top))
                cloth.addLine(to: CGPoint(x: left + width * (0.18 + 0.64 * to), y: top))
                cloth.addLine(to: CGPoint(x: left + width * (0.06 + 0.88 * to), y: eave))
                cloth.addLine(to: CGPoint(x: left + width * (0.06 + 0.88 * from), y: eave))
                cloth.closeSubpath()
                context.fill(cloth, with: .color(stripe.isMultiple(of: 2) ? near : far))
            }
        }
    }

    private func drawSite(in context: inout GraphicsContext, size: CGSize, ground: CGFloat, far: Color, near: Color) {
        // A half-finished block behind scaffolding.
        context.fill(Path(CGRect(x: size.width * 0.05, y: ground - size.height * 0.44, width: size.width * 0.5, height: size.height * 0.44)), with: .color(far))
        context.fill(Path(CGRect(x: size.width * 0.05, y: ground - size.height * 0.62, width: size.width * 0.24, height: size.height * 0.2)), with: .color(far))
        var frame = Path()
        for column in 0...4 {
            let x = size.width * (0.03 + 0.135 * CGFloat(column))
            frame.move(to: CGPoint(x: x, y: ground))
            frame.addLine(to: CGPoint(x: x, y: ground - size.height * 0.56))
        }
        for row in 1...3 {
            let y = ground - size.height * 0.17 * CGFloat(row)
            frame.move(to: CGPoint(x: 0, y: y))
            frame.addLine(to: CGPoint(x: size.width * 0.6, y: y))
        }
        context.stroke(frame, with: .color(near), lineWidth: 2.5)
    }

    /// Stands a symbol on the ground, sized by a share of the scene's height.
    private func place(_ symbol: String, at x: CGFloat, height: CGFloat, in context: inout GraphicsContext,
                       size: CGSize, ground: CGFloat, color: Color) {
        var figure = context.resolve(Image(systemName: symbol))
        figure.shading = .color(color)
        let tall = size.height * height
        let wide = tall * figure.size.width / max(1, figure.size.height)
        context.draw(figure, in: CGRect(x: size.width * x - wide / 2, y: ground - tall + 1, width: wide, height: tall))
    }

    /// Rising heat: soft waves that grow with exposure and hold still when motion is off.
    private func drawHeat(in context: inout GraphicsContext, size: CGSize, state: SkyState, time: TimeInterval) {
        let ground = size.height * 0.84
        let veil = Gradient(colors: [.clear, Color(red: 1, green: 0.84, blue: 0.62).opacity(0.4 * state.haze)])
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: ground)),
                     with: .linearGradient(veil, startPoint: CGPoint(x: 0, y: size.height * 0.3), endPoint: CGPoint(x: 0, y: ground)))
        for line in 0..<4 {
            let base = size.height * (0.52 + 0.08 * CGFloat(line))
            let amplitude = 1.5 + 4 * state.shimmer
            let phase = time * 1.2 + Double(line) * 1.7
            var wave = Path()
            wave.move(to: CGPoint(x: 0, y: base))
            for x in stride(from: 0, through: size.width + 8, by: 8) {
                wave.addLine(to: CGPoint(x: x, y: base + sin(Double(x) * 0.045 + phase) * amplitude))
            }
            context.stroke(wave, with: .color(.white.opacity(0.35 * state.haze)), lineWidth: 2)
        }
    }
}

private extension Color {
    init(_ color: SkyColor) { self.init(red: color.red, green: color.green, blue: color.blue) }
}
