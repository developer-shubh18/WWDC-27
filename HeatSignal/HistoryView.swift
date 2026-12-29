import SwiftUI
import SwiftData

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
                                Text("\(max(0, session.events.count - 1)) decisions explored")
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
        let decoded = try? JSONDecoder().decode(ScenarioConfiguration.self, from: session.configurationData)
        configuration = decoded?.isValid == true ? decoded : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Surface {
                    Text(session.completedAt, format: .dateTime.month().day().year().hour().minute())
                        .font(.headline)
                    if let configuration {
                        Text("\(Int(usesFahrenheit ? configuration.temperatureCelsius * 9 / 5 + 32 : configuration.temperatureCelsius)) \(usesFahrenheit ? "°F" : "°C") · \(Int(configuration.humidityPercentage))% humidity")
                        Text("\(configuration.activity.title) activity · \(configuration.durationMinutes) minutes")
                        Text(configuration.directSun ? "Direct sunlight" : "Out of direct sunlight")
                        Text(configuration.protectiveClothing ? "Heavy or protective clothing" : "No heavy clothing selected")
                    } else {
                        Text("Original settings are unavailable. Your recorded events are shown below.")
                    }
                }
                ExposureTimelineView(events: events)
                EducationalNote()
            }
            .frame(maxWidth: 680).padding(20).frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(LocalizedStringKey(session.scenarioName))
        .navigationBarTitleDisplayMode(.inline)
    }
}
