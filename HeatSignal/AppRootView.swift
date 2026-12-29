import SwiftUI

enum AppSection: Hashable {
    case simulate, learn, progress
}

struct AppRootView: View {
    @State private var enteredApp = false
    @State private var selection: AppSection = .simulate
    @State private var showSettings = false
    @State private var feedback: GuidanceService
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(defaults: UserDefaults = .standard) {
        _feedback = State(initialValue: GuidanceService(defaults: defaults))
    }
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if enteredApp {
                TabView(selection: $selection) {
                    Tab("Simulate", systemImage: "sun.max", value: .simulate) {
                        ContentView()
                    }
                    Tab("Learn", systemImage: "book", value: .learn) {
                        NavigationStack { LearnView() }
                    }
                    Tab("Progress", systemImage: "chart.xyaxis.line", value: .progress) {
                        NavigationStack { HistoryView() }
                    }
                }
                .safeAreaInset(edge: .top, spacing: 0) {
                    let layout = dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
                    layout {
                        Button("Welcome", systemImage: "house") { enteredApp = false }
                        if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                        Button("Settings", systemImage: "slider.horizontal.3") { showSettings = true }
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(.bar)
                }
            } else {
                LandingView { section in
                    selection = section
                    enteredApp = true
                }
            }
        }
        .tint(HeatStyle.accent)
        .sheet(isPresented: $showSettings) { NavigationStack { SettingsView() } }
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
                    Text("Your next shift.\nA little more prepared.")
                        .font(.largeTitle.bold())
                        .fixedSize(horizontal: false, vertical: true)
                    Text("For the people who keep the world moving. Practice heat-safety decisions before heading out.")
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
                Label("Offline. Private. No account needed.", systemImage: "checkmark.shield")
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
        ZStack {
            RoundedRectangle(cornerRadius: 32)
                .fill(HeatStyle.accent.opacity(0.1))
            Circle().fill(Color.orange.opacity(0.25))
                .frame(width: 140, height: 140)
                .offset(x: 65, y: -30)
            Image(systemName: "sun.max.fill")
                .font(.system(size: 58)).foregroundStyle(.orange)
                .offset(x: 65, y: -30)
            Image(systemName: "bicycle")
                .font(.system(size: 112, weight: .light))
                .foregroundStyle(HeatStyle.accent)
                .offset(x: -24, y: 32)
        }
        .frame(height: 240)
        .clipped()
        .accessibilityHidden(true)
    }
}

#Preview {
    LandingView { _ in }
}
