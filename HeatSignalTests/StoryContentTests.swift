import Foundation
import Testing
@testable import HeatSignal

struct StoryContentTests {
    private func words(_ text: String) -> Int { text.split(whereSeparator: \.isWhitespace).count }

    private func situations(_ story: Story) -> [Situation] {
        [story.opening, story.peak, story.checkLower, story.checkElevated, story.last,
         story.situation(at: 240, category: .high), story.situation(at: 300, category: .high)]
    }

    private func text(_ situation: Situation) -> String {
        ([situation.text] + situation.choices.flatMap { [$0.title, $0.outcome, $0.why.text] }).joined(separator: " ")
    }

    private func everything(_ story: Story) -> String {
        let emergency = story.emergency.flatMap { [$0.question] + $0.choices.flatMap { [$0.title, $0.reply.text] } }
        return (situations(story).map(text) + emergency + [story.intro, story.emergencyOpening]).joined(separator: " ")
    }

    @Test func wordLimitsHold() {
        for story in StoryLibrary.allWritten {
            for situation in situations(story) {
                #expect(words(situation.text) <= 25, "\(situation.id)")
                for choice in situation.choices {
                    #expect(words(choice.title) <= 7, "\(choice.id)")
                    #expect(words(choice.outcome) + words(choice.why.text) <= 30, "\(choice.id)")
                }
            }
            #expect(words(story.emergencyOpening) <= 25)
        }
    }

    @Test func lowerAndElevatedTextAvoidsWarningSigns() throws {
        let signs = try Regex("\\b(headaches?|aches?|nausea|dizz\\w*|weak\\w*|tired\\w*|sweat\\w*|thirst\\w*|irritab\\w*|cramps?|faint\\w*|confus\\w*)\\b")
            .ignoresCase()
        for story in StoryLibrary.allWritten {
            #expect(text(story.checkLower).firstMatch(of: signs) == nil)
            #expect(text(story.checkElevated).firstMatch(of: signs) == nil)
        }
    }

    @Test func highTextNamesTheSignsAndSaysStop() {
        for story in StoryLibrary.allWritten {
            for minute in [240, 300] {
                let high = story.situation(at: minute, category: .high)
                #expect(high.choices.map(\.kind) == [.stop, .push])
                #expect(high.text.contains("head aches") && high.text.contains("sick") && high.text.contains("dizzy"))
                #expect(high.choices.allSatisfy { $0.why.text.contains("heat exhaustion") })
            }
        }
    }

    @Test func everySituationHasPushAndBreaks() {
        for story in StoryLibrary.allWritten {
            for situation in [story.opening, story.peak, story.checkLower, story.checkElevated, story.last] {
                #expect(situation.choices.filter { $0.kind == .push }.count == 1, "\(situation.id)")
                #expect(situation.choices.filter { $0.kind == .breaks }.count == 1, "\(situation.id)")
                #expect(Set(situation.choices.map(\.id)).count == situation.choices.count)
            }
        }
    }

    @Test func highVersionReplacesTwoAndThreeOClock() {
        for story in StoryLibrary.allWritten {
            #expect(story.situation(at: 0, category: .high).id == story.opening.id)
            #expect(story.situation(at: 150, category: .high).id == story.peak.id)
            #expect(story.situation(at: 240, category: .lower).id == story.checkLower.id)
            #expect(story.situation(at: 240, category: .elevated).id == story.checkElevated.id)
            #expect(story.situation(at: 300, category: .elevated).id == story.last.id)
            #expect(story.situation(at: 240, category: .high).id != story.checkElevated.id)
            #expect(story.situation(at: 300, category: .high).id != story.last.id)
        }
    }

    @Test func workTotalsMatchThePlan() {
        let expected: [WorkScenario: (push: Int, breaks: Int)] = [.delivery: (9, 5), .vending: (11, 7), .outdoor: (10, 6)]
        func total(_ kind: ChoiceKind, _ slots: [Situation]) -> Int {
            slots.compactMap { $0.choices.first { $0.kind == kind }?.work }.reduce(0, +)
        }
        for story in StoryLibrary.allWritten {
            let want = expected[story.scenario]
            #expect(total(.push, [story.opening, story.peak, story.checkElevated, story.last]) == want?.push)
            #expect(total(.breaks, [story.opening, story.peak, story.checkLower, story.last]) == want?.breaks)
            #expect(story.situation(at: 240, category: .high).choices[1].work == story.checkElevated.choices[0].work)
            #expect(story.situation(at: 300, category: .high).choices[1].work == story.last.choices[0].work)
        }
    }

    @Test func workIsOrderedByKind() {
        let order: [ChoiceKind] = [.push, .water, .breaks, .stop]
        for situation in StoryLibrary.allWritten.flatMap(situations) {
            let work = order.compactMap { kind in situation.choices.first { $0.kind == kind }?.work }
            #expect(work == work.sorted(by: >), "\(situation.id)")
            #expect(work.allSatisfy { (0...3).contains($0) })
        }
    }

    @Test func noForbiddenWording() {
        for story in StoryLibrary.allWritten {
            for banned in ["911", "$", "₹", "€"] { #expect(!everything(story).contains(banned)) }
        }
    }

    @Test func emergencyDecisionsHaveOneRightAnswer() {
        for story in StoryLibrary.allWritten {
            #expect(story.emergency.count == 3)
            for decision in story.emergency {
                #expect(decision.choices.count == 3)
                #expect(decision.choices.filter(\.isRight).count == 1)
            }
            #expect(story.emergency[0].choices.first(where: \.isRight)?.title == "Call emergency services")
        }
    }

    @Test func everySourceIsASecurePublicHealthPage() {
        for source in HealthSource.allCases {
            #expect(source.url.scheme == "https")
            #expect(["www.cdc.gov", "www.osha.gov"].contains(source.url.host()))
        }
    }

    @Test func defaultConditionsAreValid() {
        for story in StoryLibrary.allWritten {
            #expect(story.conditions.isValid)
            #expect(story.conditions.scenario == story.scenario)
        }
    }
}
