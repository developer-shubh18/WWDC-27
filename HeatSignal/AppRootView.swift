import SwiftUI

enum AppSection: Hashable {
    case simulate, learn, progress
}

struct AppRootView: View {
    @State private var enteredApp = false
    @State private var selection: AppSection = .simulate
    @State private var showSettings = false
    @State private var feedback: GuidanceService
    @Environment(\.scenePhase) private var scenePhase

    init(defaults: UserDefaults = .standard) {
        _feedback = State(initialValue: GuidanceService(defaults: defaults))
    }

    var body: some View {
        Group {
            if enteredApp {
                TabView(selection: $selection) {
                    Tab("Simulate", systemImage: "sun.max", value: .simulate) {
                        ContentView(openSettings: openSettings, openLearn: { selection = .learn })
                    }
                    Tab("Learn", systemImage: "book", value: .learn) {
                        NavigationStack { LearnView().settingsToolbar(open: openSettings) }
                    }
                    Tab("Progress", systemImage: "chart.xyaxis.line", value: .progress) {
                        NavigationStack { HistoryView().settingsToolbar(open: openSettings) }
                    }
                }
            } else {
                LandingView { section in
                    selection = section
                    enteredApp = true
                }
            }
        }
        .tint(HeatStyle.accent)
        .sheet(isPresented: $showSettings) {
            NavigationStack { SettingsView(showWelcome: { enteredApp = false }) }
                .tint(HeatStyle.accent)
        }
        .environment(feedback)
        .onChange(of: selection) { _, _ in feedback.stop() }
        .onChange(of: enteredApp) { _, _ in feedback.stop() }
        .onChange(of: showSettings) { _, _ in feedback.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { feedback.stop() }
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: GuidanceService.interruptionNotification) {
                feedback.stop()
            }
        }
    }

    private func openSettings() { showSettings = true }
}

extension View {
    /// Settings sits in the navigation bar so it never covers the title or Back button.
    func settingsToolbar(open: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings", systemImage: "slider.horizontal.3", action: open)
            }
        }
    }
}

struct LandingView: View {
    let enter: (AppSection) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Label("HEAT SIGNAL", systemImage: "sun.max.fill")
                    .font(.headline).tracking(3)
                    .foregroundStyle(HeatStyle.accent)
                LandingArtwork()
                VStack(alignment: .leading, spacing: 14) {
                    Text(ScreenCopy.landingTitle)
                        .font(.largeTitle.bold())
                        .fixedSize(horizontal: false, vertical: true)
                    Text(ScreenCopy.landingText)
                        .font(.title3).foregroundStyle(.secondary)
                }
                VStack(spacing: 12) {
                    Button { enter(.simulate) } label: {
                        Label("Explore a workday", systemImage: "arrow.right")
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(HeatStyle.buttonFill)
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("exploreWorkday")
                    Button { enter(.learn) } label: {
                        Label("Learn the warning signs", systemImage: "book")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                }
                Label(ScreenCopy.privacy, systemImage: "checkmark.shield")
                    .font(.subheadline)
                EducationalNote()
            }
            .frame(maxWidth: 620)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct LandingArtwork: View {
    var body: some View {
        // Early afternoon, once the day has turned dangerous.
        SkyScene(minute: 200, exposure: 72, scenario: .delivery)
            .frame(height: 240)
            .clipShape(RoundedRectangle(cornerRadius: 32))
    }
}

#Preview {
    LandingView { _ in }
}
