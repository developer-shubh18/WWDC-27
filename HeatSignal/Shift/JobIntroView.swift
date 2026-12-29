import SwiftUI
import SwiftData

/// Where the player goes when a shift closes.
enum ShiftExit {
    case close, anotherJob, learn
}

struct JobIntroView: View {
    let story: Story
    let openLearn: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false
    @State private var configuration: ScenarioConfiguration
    @State private var showShift = false
    @State private var showConditions = false

    init(story: Story, openLearn: @escaping () -> Void) {
        self.story = story
        self.openLearn = openLearn
        _configuration = State(initialValue: story.conditions)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SkyScene(minute: 0, exposure: ExposureModel.start(configuration), scenario: story.scenario, isPaused: showShift)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                Text(story.intro)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Surface {
                    Label("Up to \(TemperatureText.string(celsius: configuration.temperatureCelsius, fahrenheit: usesFahrenheit))",
                          systemImage: "thermometer.sun")
                    Label("\(Int(configuration.humidityPercentage))% humidity", systemImage: "humidity")
                    Label("\(clock(0)) to \(clock(345))", systemImage: "clock")
                }
                Button { showShift = true } label: {
                    Label("Start the shift", systemImage: "play.fill")
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(HeatStyle.buttonFill)
                .foregroundStyle(.white)
                .accessibilityIdentifier("startShift")
                Button { showConditions = true } label: {
                    Label("Adjust conditions", systemImage: "slider.horizontal.3")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("adjustConditions")
                EducationalNote()
            }
            .frame(maxWidth: 680)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(story.scenario.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showConditions) {
            NavigationStack { ConditionsView(configuration: $configuration, standard: story.conditions) }
                .tint(HeatStyle.accent)
        }
        .fullScreenCover(isPresented: $showShift) {
            NavigationStack {
                ShiftView(story: story, configuration: configuration,
                          repository: SwiftDataSessionRepository(container: context.container), leave: leave)
            }
            .tint(HeatStyle.accent)
        }
    }

    private func clock(_ minute: Int) -> String {
        StoryClock.time(minute: minute).formatted(date: .omitted, time: .shortened)
    }

    private func leave(_ exit: ShiftExit) {
        showShift = false
        switch exit {
        case .close: break
        case .anotherJob: dismiss()
        case .learn:
            dismiss()
            openLearn()
        }
    }
}

struct ConditionsView: View {
    @Binding var configuration: ScenarioConfiguration
    let standard: ScenarioConfiguration
    @Environment(\.dismiss) private var dismiss
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false

    private var temperature: String {
        TemperatureText.string(celsius: configuration.temperatureCelsius, fahrenheit: usesFahrenheit)
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Hottest point", value: temperature)
                Slider(value: $configuration.temperatureCelsius, in: 32...44, step: 1)
                    .accessibilityLabel("Hottest point")
                    .accessibilityValue(temperature)
                LabeledContent("Humidity", value: "\(Int(configuration.humidityPercentage))%")
                Slider(value: $configuration.humidityPercentage, in: 20...90, step: 5)
                    .accessibilityLabel("Humidity")
                    .accessibilityValue("\(Int(configuration.humidityPercentage)) percent")
                Toggle("Use Fahrenheit", isOn: $usesFahrenheit)
            } footer: {
                Text("An imagined day, not live weather.")
            }
            Button("Use this job’s usual day") {
                configuration.temperatureCelsius = standard.temperatureCelsius
                configuration.humidityPercentage = standard.humidityPercentage
            }
        }
        .navigationTitle("Adjust conditions")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
        }
    }
}
