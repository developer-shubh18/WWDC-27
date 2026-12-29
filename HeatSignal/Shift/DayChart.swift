import SwiftUI
import Charts

/// The player's day, with another version of the same day beside it when there is one.
struct DayChart: View {
    let events: [SimulationEvent]
    var comparison: DayComparison?

    private var yours: String { String(localized: "Your day") }
    private var other: String {
        comparison?.kind == .withoutBreaks ? String(localized: "Without breaks") : String(localized: "With breaks")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if comparison != nil { Text("Two versions of one day").font(.headline) }
            Chart {
                RuleMark(y: .value("High exposure", 65))
                    .foregroundStyle(HeatStyle.danger.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .annotation(position: .top, alignment: .leading) {
                        Text("High").font(.caption).foregroundStyle(HeatStyle.danger)
                    }
                if let comparison {
                    ForEach(comparison.points) { point in
                        LineMark(x: .value("Time", point.minute), y: .value("Illustrative exposure", point.score),
                                 series: .value("Day", other))
                            .foregroundStyle(by: .value("Day", other))
                            .lineStyle(StrokeStyle(lineWidth: 3, dash: [6, 5]))
                    }
                }
                ForEach(events) { event in
                    LineMark(x: .value("Time", event.minute), y: .value("Illustrative exposure", event.score),
                             series: .value("Day", yours))
                        .foregroundStyle(by: .value("Day", yours))
                        .lineStyle(StrokeStyle(lineWidth: 3))
                    PointMark(x: .value("Time", event.minute), y: .value("Illustrative exposure", event.score))
                        .foregroundStyle(by: .value("Day", yours))
                }
            }
            .chartForegroundStyleScale([yours: HeatStyle.warning, other: HeatStyle.accent])
            .chartYScale(domain: 0...100)
            .chartXScale(domain: 0...345)
            .chartXAxis {
                AxisMarks(values: [0, 120, 240]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let minute = value.as(Int.self) {
                            Text(StoryClock.time(minute: minute), format: .dateTime.hour())
                        }
                    }
                }
            }
            // Larger labels would cover the lines. The summary below grows with the reader's setting.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .frame(height: 200)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Illustrative exposure through the day")
            .accessibilityValue(summary)
            Text(summary).font(.subheadline).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        }
    }

    private var summary: String { EndingCopy.chartSummary(events: events, comparison: comparison) }
}
