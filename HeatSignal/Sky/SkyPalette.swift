import Foundation

nonisolated struct SkyState: Equatable {
    /// Unit coordinates, with zero at the top left.
    let sunPosition: CGPoint
    let haze: Double
    let shimmer: Double
}

nonisolated struct SkyColor: Equatable {
    var red: Double
    var green: Double
    var blue: Double

    func mixed(with other: SkyColor, _ amount: Double) -> SkyColor {
        SkyColor(red: red + (other.red - red) * amount,
                 green: green + (other.green - green) * amount,
                 blue: blue + (other.blue - blue) * amount)
    }
}

/// The clock moves the sun, and exposure thickens the haze and bakes the colors.
nonisolated enum SkyPalette {
    static func state(minute: Double, exposure: Double, moves: Bool) -> SkyState {
        let time = min(345, max(0, minute))
        let heat = unit(exposure / 100)
        let fromNoon = (time - 195) / 195
        return SkyState(sunPosition: CGPoint(x: 0.15 + 0.7 * time / 345, y: 0.2 + 0.16 * fromNoon * fromNoon),
                        haze: 0.1 + 0.8 * heat,
                        shimmer: moves ? unit((exposure - 20) / 80) : 0)
    }

    static func top(exposure: Double) -> SkyColor {
        blend(SkyColor(red: 0.26, green: 0.60, blue: 0.80),
              SkyColor(red: 0.62, green: 0.78, blue: 0.76),
              SkyColor(red: 0.91, green: 0.53, blue: 0.30), exposure)
    }

    static func horizon(exposure: Double) -> SkyColor {
        blend(SkyColor(red: 0.84, green: 0.94, blue: 0.93),
              SkyColor(red: 0.99, green: 0.90, blue: 0.68),
              SkyColor(red: 0.99, green: 0.76, blue: 0.44), exposure)
    }

    /// Passing through a pale middle keeps blue and orange from meeting as grey.
    private static func blend(_ clear: SkyColor, _ warm: SkyColor, _ hot: SkyColor, _ exposure: Double) -> SkyColor {
        let heat = unit(exposure / 100)
        return heat < 0.5 ? clear.mixed(with: warm, heat * 2) : warm.mixed(with: hot, heat * 2 - 1)
    }

    private static func unit(_ value: Double) -> Double { min(1, max(0, value)) }
}
