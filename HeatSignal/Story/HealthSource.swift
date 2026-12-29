import Foundation

/// The public-health pages behind every health line in the app.
nonisolated enum HealthSource: String, CaseIterable, Identifiable {
    case illnesses, recommendations, waterRestShade, firstAid, newWorkers, heatIllnessSheet

    var id: Self { self }

    var title: String {
        switch self {
        case .illnesses: String(localized: "CDC / NIOSH · Heat-related illnesses")
        case .recommendations: String(localized: "CDC / NIOSH · Workplace recommendations")
        case .waterRestShade: String(localized: "OSHA · Water, rest and shade")
        case .firstAid: String(localized: "OSHA · Heat illness first aid")
        case .newWorkers: String(localized: "OSHA · Protecting new workers")
        case .heatIllnessSheet: String(localized: "CDC · What to look for and what to do")
        }
    }

    /// Short enough to sit under every health line. Learn lists the full titles.
    var agency: String {
        switch self {
        case .illnesses, .recommendations: "CDC / NIOSH"
        case .waterRestShade, .firstAid, .newWorkers: "OSHA"
        case .heatIllnessSheet: "CDC"
        }
    }

    var url: URL {
        switch self {
        case .illnesses: Self.page("https://www.cdc.gov/niosh/heat-stress/about/illnesses.html")
        case .recommendations: Self.page("https://www.cdc.gov/niosh/heat-stress/recommendations/")
        case .waterRestShade: Self.page("https://www.osha.gov/heat-exposure/water-rest-shade")
        case .firstAid: Self.page("https://www.osha.gov/heat-exposure/illness-first-aid")
        case .newWorkers: Self.page("https://www.osha.gov/heat-exposure/protecting-new-workers")
        case .heatIllnessSheet: Self.page("https://www.cdc.gov/extreme-heat/media/pdf/Heat_Related_Illness.pdf")
        }
    }

    private static func page(_ string: StaticString) -> URL {
        // The addresses are fixed text above, checked by a test.
        URL(string: "\(string)") ?? URL(filePath: "/")
    }
}

/// A health statement cannot exist without the page that supports it.
nonisolated struct HealthLine: Equatable {
    let text: String
    let source: HealthSource
}
