import SwiftUI
import SwiftData

@main
struct HeatSignalApp: App {
    var body: some Scene {
        WindowGroup { AppBootstrapView() }
    }
}

struct AppBootstrapView: View {
    @State private var container: ModelContainer?
    @State private var storageFailed = false

    var body: some View {
        Group {
            if let container {
                AppRootView().modelContainer(container)
            } else if storageFailed {
                ContentUnavailableView {
                    Label("History couldn’t open", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Your saved data has not been deleted. Try opening it again.")
                } actions: {
                    Button("Try again", action: openStorage)
                }
            } else {
                ProgressView("Opening Heat Signal")
            }
        }
        .task { if container == nil { openStorage() } }
    }

    private func openStorage() {
        do {
            container = try SessionStore.container()
            storageFailed = false
        } catch {
            storageFailed = true
        }
    }
}
