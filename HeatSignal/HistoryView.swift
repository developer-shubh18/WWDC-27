import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @State private var sessions: [SavedSession] = []
    @State private var errorMessage: LocalizedStringResource?
    @State private var confirmDelete = false

    var body: some View {
        List {
            Section {
                Label("Your practice, on your device", systemImage: "lock.shield")
                    .font(.headline)
                Text("Completed shifts are saved here. Your history never leaves this device.")
                    .foregroundStyle(.secondary)
            }
            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(HeatStyle.danger)
                    Button("Try loading again", action: reload)
                }
            } else if sessions.isEmpty {
                ContentUnavailableView("A fresh start", systemImage: "chart.xyaxis.line",
                                       description: Text("Complete a practice shift to see your exposure story here."))
            } else {
                Section("Completed shifts") {
                    ForEach(sessions) { session in
                        NavigationLink {
                            HistoryDetailView(session: session)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(LocalizedStringKey(session.scenarioName)).font(.headline)
                                Text(session.completedAt, format: .dateTime.month().day().hour().minute())
                                    .font(.subheadline).foregroundStyle(.secondary)
                                Text(session.workText ?? String(localized: "\(max(0, session.events.count - 1)) decisions explored"))
                                    .font(.caption)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
                Section {
                    Button("Delete all history", role: .destructive) { confirmDelete = true }
                }
            }
        }
        .navigationTitle("Progress")
        .task { reload() }
        .confirmationDialog("Delete all saved shifts?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete history", role: .destructive) {
                do {
                    try SessionStore.delete(sessions, in: context)
                    reload()
                } catch {
                    errorMessage = "History couldn’t be deleted. Your saved shifts have been kept."
                }
            }
        } message: {
            Text("This permanently removes your saved shifts and their events from this device.")
        }
    }

    private func reload() {
        do {
            sessions = try context.fetch(FetchDescriptor<SavedSession>(sortBy: [SortDescriptor(\.completedAt, order: .reverse)]))
            errorMessage = nil
        } catch {
            errorMessage = "History couldn’t be loaded. Try again."
        }
    }
}

struct HistoryDetailView: View {
    let session: SavedSession
    let events: [SimulationEvent]
    let configuration: ScenarioConfiguration?
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false

    init(session: SavedSession) {
        self.session = session
        events = session.timeline.filter { $0.score.isFinite && (0...100).contains($0.score) && $0.minute >= 0 }
        configuration = session.configuration
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Surface {
                    Text(session.completedAt, format: .dateTime.month().day().year().hour().minute())
                        .font(.headline)
                    if let configuration {
                        let temperature = TemperatureText.string(celsius: configuration.temperatureCelsius, fahrenheit: usesFahrenheit)
                        Text("\(temperature) · \(Int(configuration.humidityPercentage))% humidity")
                        if session.ending == nil {
                            Text("\(configuration.activity.title) activity · \(configuration.durationMinutes) minutes")
                        } else {
                            Text("\(configuration.activity.title) activity")
                        }
                        Text(configuration.directSun ? "Direct sunlight" : "Out of direct sunlight")
                        Text(configuration.protectiveClothing ? "Heavy or protective clothing" : "No heavy clothing selected")
                    } else {
                        Text("Original settings are unavailable. Your recorded events are shown below.")
                    }
                }
                if let ending = session.ending {
                    StoryDayView(session: session, events: events, ending: ending)
                } else {
                    ExposureTimelineView(events: events)
                }
                EducationalNote()
            }
            .frame(maxWidth: 680).padding(20).frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(LocalizedStringKey(session.scenarioName))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A finished story shift: how it ended, the two days, and each choice at its clock time.
private struct StoryDayView: View {
    let session: SavedSession
    let events: [SimulationEvent]
    let ending: ShiftEnding

    var body: some View {
        let comparison = session.comparison
        Surface {
            if let workText = session.workText { Text(workText).font(.title.bold()).foregroundStyle(HeatStyle.accent) }
            Text(EndingCopy.title(ending: ending)).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
            DayChart(events: events, comparison: comparison)
            if let comparison, let unit = session.story?.unit {
                Text(EndingCopy.cost(comparison.kind, difference: comparison.workDifference, unit: unit)).font(.headline)
            }
        }
        Surface {
            Text("Your choices").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            // Each event holds the state a choice led to, so the choice itself was made one stop earlier.
            ForEach(zip(events, events.dropFirst()).map { ChoiceRow(madeAt: $0.minute, result: $1) }) { row in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(clock(row.madeAt)) · \(row.result.title)").font(.headline)
                    Text(row.result.explanation).font(.subheadline).foregroundStyle(.secondary)
                    Label("By \(clock(row.id)): \(row.result.category.title)", systemImage: row.result.category.symbol)
                        .font(.subheadline)
                }
                .accessibilityElement(children: .combine)
                if row.id != events.last?.id { Divider() }
            }
        }
    }

    private struct ChoiceRow: Identifiable {
        let madeAt: Int
        let result: SimulationEvent
        var id: Int { result.minute }
    }

    private func clock(_ minute: Int) -> String {
        StoryClock.time(minute: minute).formatted(date: .omitted, time: .shortened)
    }
}

/// The chart for shifts saved before stories existed.
struct ExposureTimelineView: View {
    let events: [SimulationEvent]

    var body: some View {
        Surface {
            Text("Your exposure story").font(.title2.bold())
            Text("Illustrative points • not a clinical measurement")
                .font(.caption).foregroundStyle(.secondary)
            Chart(events) { event in
                LineMark(x: .value("Minutes", event.minute), y: .value("Illustrative points", event.score))
                    .foregroundStyle(HeatStyle.accent)
                PointMark(x: .value("Minutes", event.minute), y: .value("Illustrative points", event.score))
                    .foregroundStyle(HeatStyle.color(for: event.category))
            }
            .chartYScale(domain: 0...100)
            .chartXScale(domain: 0...max(30, events.last?.minute ?? 30))
            .chartXAxisLabel("Simulated minutes")
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .frame(height: 180)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Illustrative exposure timeline")
            .accessibilityValue("Starts at \(Int(events.first?.score ?? 0)) points and ends at \(Int(events.last?.score ?? 0)) points. Every event is described below.")
            ForEach(events.reversed()) { event in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(event.minute) min · \(event.title)").font(.headline)
                    Label(LocalizedStringKey(event.category.title), systemImage: event.category.symbol)
                        .font(.subheadline)
                    Text(LocalizedStringKey(event.explanation))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                if event.id != events.first?.id { Divider() }
            }
        }
    }
}
