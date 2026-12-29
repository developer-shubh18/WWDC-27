import Foundation

/// UI automation gets a separate disk store and preferences, including across relaunch.
/// Release builds ignore the automation environment entirely.
struct AppLaunchConfiguration {
    let defaults: UserDefaults
    let testID: UUID?
    let largeText: Bool
    let darkAppearance: Bool
    let simulateStorageFailure: Bool

    init(environment: [String: String] = ProcessInfo.processInfo.environment) {
        #if DEBUG
        testID = environment["HEATSIGNAL_UI_TEST_ID"].flatMap(UUID.init(uuidString:))
        largeText = testID != nil && environment["HEATSIGNAL_LARGE_TEXT"] == "1"
        darkAppearance = testID != nil && environment["HEATSIGNAL_DARK"] == "1"
        simulateStorageFailure = testID != nil && environment["HEATSIGNAL_STORAGE_FAILURE"] == "1"
        #else
        testID = nil
        largeText = false
        darkAppearance = false
        simulateStorageFailure = false
        #endif
        if let testID, let isolated = UserDefaults(suiteName: "HeatSignal.UITests." + testID.uuidString) {
            defaults = isolated
        } else {
            defaults = .standard
        }
    }

    func storeURL() throws -> URL? {
        if simulateStorageFailure { throw CocoaError(.fileReadCorruptFile) }
        guard let testID else { return nil }
        let directory = try FileManager.default.url(for: .applicationSupportDirectory,
                                                     in: .userDomainMask, appropriateFor: nil, create: true)
            .appending(path: "UITests").appending(path: testID.uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: "history.store")
    }
}
