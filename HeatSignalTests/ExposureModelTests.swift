import Testing
@testable import HeatSignal

struct ExposureModelTests {
    private static let peaks = Array(stride(from: 32.0, through: 44, by: 1))
    private static let humidities = Array(stride(from: 20.0, through: 90, by: 5))
    private static let stretches = [(0, 150), (150, 240), (240, 300), (300, 345)]

    private func conditions(_ peak: Double, _ humidity: Double, sun: Bool = true,
                            clothing: Bool = false, activity: ActivityLevel = .moderate) -> ScenarioConfiguration {
        ScenarioConfiguration(scenario: .delivery, temperatureCelsius: peak, humidityPercentage: humidity,
                              activity: activity, directSun: sun, protectiveClothing: clothing, durationMinutes: 345)
    }

    private var everyCondition: [ScenarioConfiguration] {
        Self.peaks.flatMap { peak in
            Self.humidities.flatMap { humidity in
                [true, false].flatMap { sun in
                    [true, false].flatMap { clothing in
                        ActivityLevel.allCases.map {
                            conditions(peak, humidity, sun: sun, clothing: clothing, activity: $0)
                        }
                    }
                }
            }
        }
    }

    private func day(_ kinds: [ChoiceKind], _ conditions: ScenarioConfiguration) -> [Double] {
        var points = [ExposureModel.start(conditions)]
        for (kind, stretch) in zip(kinds, Self.stretches) {
            points.append(ExposureModel.next(points[points.count - 1], kind: kind,
                                             from: stretch.0, to: stretch.1, conditions: conditions))
        }
        return points
    }

    private func rounded(_ points: [Double]) -> [Double] { points.map { ($0 * 10).rounded() / 10 } }

    @Test func kindsAreOrdered() {
        var failures = 0
        for condition in everyCondition {
            for exposure in stride(from: 0.0, through: 100, by: 5) {
                for (from, to) in Self.stretches {
                    func next(_ kind: ChoiceKind) -> Double {
                        ExposureModel.next(exposure, kind: kind, from: from, to: to, conditions: condition)
                    }
                    let ordered = next(.push) >= next(.water) && next(.water) >= next(.breaks) && next(.breaks) >= next(.stop)
                    if !ordered || next(.water) < exposure || next(.push) > 100 || next(.stop) < 0 { failures += 1 }
                }
            }
        }
        #expect(failures == 0)
    }

    @Test func harsherConditionsNeverLowerExposure() {
        let base = conditions(38, 50, sun: false, clothing: false, activity: .light)
        let harsher = [conditions(39, 50, sun: false, activity: .light), conditions(38, 55, sun: false, activity: .light),
                       conditions(38, 50, sun: true, activity: .light),
                       conditions(38, 50, sun: false, clothing: true, activity: .light),
                       conditions(38, 50, sun: false, activity: .moderate)]
        for condition in harsher {
            #expect(ExposureModel.start(condition) > ExposureModel.start(base))
            for kind in ChoiceKind.allCases {
                #expect(ExposureModel.next(30, kind: kind, from: 150, to: 240, conditions: condition)
                        > ExposureModel.next(30, kind: kind, from: 150, to: 240, conditions: base))
            }
        }
    }

    /// Every adjustable day against the same day made harsher in one way.
    @Test func harsherNeverLowersExposureAnywhere() {
        var failures = 0
        for condition in everyCondition {
            for harsher in harsherVersions(of: condition) {
                if ExposureModel.start(harsher) < ExposureModel.start(condition) { failures += 1 }
                for exposure in stride(from: 0.0, through: 100, by: 25) {
                    for (from, to) in Self.stretches {
                        for kind in ChoiceKind.allCases {
                            let base = ExposureModel.next(exposure, kind: kind, from: from, to: to, conditions: condition)
                            let other = ExposureModel.next(exposure, kind: kind, from: from, to: to, conditions: harsher)
                            if other < base || !(0...100).contains(other) { failures += 1 }
                        }
                    }
                }
            }
        }
        #expect(failures == 0)
    }

    private func harsherVersions(of day: ScenarioConfiguration) -> [ScenarioConfiguration] {
        func change(_ edit: (inout ScenarioConfiguration) -> Void) -> ScenarioConfiguration {
            var copy = day
            edit(&copy)
            return copy
        }
        let harder: ActivityLevel = day.activity == .light ? .moderate : .strenuous
        return [change { $0.temperatureCelsius = min(44, $0.temperatureCelsius + 1) },
                change { $0.humidityPercentage = min(90, $0.humidityPercentage + 5) },
                change { $0.directSun = true }, change { $0.protectiveClothing = true }, change { $0.activity = harder }]
    }

    @Test func nobodyIsHighBeforePeakChoice() {
        let worst = everyCondition.map { day([.push], $0)[1] }.max() ?? 100
        #expect(worst < 65)
    }

    @Test func defaultsReachHighOnlyWhenPushing() {
        for story in StoryLibrary.allWritten {
            #expect(day([.push, .push], story.conditions)[2] >= 65, "\(story.scenario)")
            #expect(day([.breaks, .breaks, .breaks, .breaks], story.conditions).allSatisfy { $0 < 65 }, "\(story.scenario)")
        }
    }

    @Test func riderNumbersArePinned() {
        let rider = conditions(38, 50)
        #expect(rounded(day([.push, .push, .push, .push], rider)) == [14.1, 43.6, 75.0, 100, 100])
        #expect(rounded(day([.breaks, .breaks, .breaks, .breaks], rider)) == [14.1, 23.0, 30.5, 35.3, 38.3])
    }

    @Test func clockTemperaturePeaksInTheAfternoon() {
        #expect(StoryClock.minutes.map { StoryClock.temperature(peak: 38, minute: $0) } == [30, 38, 38, 38, 37])
    }
}
