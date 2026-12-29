import SwiftUI
import SwiftData

@main
struct HeatSignalApp: App {
    var body: some Scene {
        WindowGroup { AppBootstrapView() }
    }
}

struct AppBootstrapView: View {
    private let launch = AppLaunchConfiguration()
    @State private var container: ModelContainer?
    @State private var storageFailed = false
    @State private var showOfflineLearning = false
    @State private var fallbackGuidance = GuidanceService()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let container {
                AppRootView(defaults: launch.defaults)
                    .defaultAppStorage(launch.defaults)
                    .modelContainer(container)
                    .preferredColorScheme(launch.darkAppearance ? .dark : nil)
                    .transformEnvironment(\.dynamicTypeSize) { size in
                        if launch.largeText { size = .accessibility5 }
                    }
            } else if storageFailed {
                ContentUnavailableView {
                    Label("History couldn’t open", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Your saved data has not been deleted. Try opening it again.")
                } actions: {
                    Button("Try again", action: openStorage)
                    Button("Open heat-safety learning") { showOfflineLearning = true }
                }
            } else {
                ProgressView("Opening Heat Signal")
            }
        }
        .task { if container == nil { openStorage() } }
        .sheet(isPresented: $showOfflineLearning) {
            NavigationStack {
                LearnView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showOfflineLearning = false }
                        }
                    }
            }
            .environment(fallbackGuidance)
            .defaultAppStorage(launch.defaults)
            .onDisappear { fallbackGuidance.stop() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { fallbackGuidance.stop() }
        }
    }

    private func openStorage() {
        do {
            container = try SessionStore.container(url: launch.storeURL())
            storageFailed = false
        } catch {
            storageFailed = true
        }
    }
}
