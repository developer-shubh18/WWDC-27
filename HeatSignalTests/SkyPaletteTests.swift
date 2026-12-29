import CoreFoundation
import Testing
@testable import HeatSignal

struct SkyPaletteTests {
    @Test func hazeNeverFallsAsExposureRises() {
        for minute in StoryClock.minutes {
            let haze = stride(from: 0.0, through: 100, by: 5).map {
                SkyPalette.state(minute: Double(minute), exposure: $0, moves: true).haze
            }
            #expect(haze == haze.sorted())
            #expect(haze[0] < haze[haze.count - 1])
        }
    }

    @Test func sunIsHighestInTheEarlyAfternoon() {
        // Smaller y is higher on screen.
        let heights = StoryClock.minutes.map { SkyPalette.state(minute: Double($0), exposure: 50, moves: true).sunPosition.y }
        #expect(max(heights[1], heights[2]) < min(heights[0], heights[4]))
        let across = StoryClock.minutes.map { SkyPalette.state(minute: Double($0), exposure: 50, moves: true).sunPosition.x }
        #expect(across == across.sorted())
    }

    @Test func stillPictureNeverShimmers() {
        for exposure in stride(from: 0.0, through: 100, by: 10) {
            #expect(SkyPalette.state(minute: 240, exposure: exposure, moves: false).shimmer == 0)
        }
        #expect(SkyPalette.state(minute: 240, exposure: 90, moves: true).shimmer > 0)
    }

    @Test func valuesStayInRange() {
        for minute in [-10, 0, 100, 345, 900] {
            for exposure in [-20.0, 0, 50, 100, 180] {
                let state = SkyPalette.state(minute: Double(minute), exposure: exposure, moves: true)
                #expect((0...1).contains(state.haze) && (0...1).contains(state.shimmer))
                #expect((0...1).contains(state.sunPosition.x) && (0...1).contains(state.sunPosition.y))
                let colors = [SkyPalette.top(exposure: exposure), SkyPalette.horizon(exposure: exposure)]
                #expect(colors.allSatisfy { [$0.red, $0.green, $0.blue].allSatisfy { (0...1).contains($0) } })
            }
        }
    }
}
