//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import XCTest
import SwiftUI
@testable import FaceLiveness

@MainActor
final class FaceLivenessDetectorLocalizedStringsTests: XCTestCase {
    /// Given: A string the app's main bundle doesn't define
    /// When: It's resolved without an override
    /// Then: It's this package's English text
    func testStringsWithoutAnOverrideUseThePackageDefault() {
        let resolver = LivenessStringResolver()

        XCTAssertEqual(resolver(LocalizedStrings.challenge_instruction_hold_still), "Hold still")
    }

    /// Given: An override
    /// When: A string is resolved
    /// Then: The override is given the string's key and default, and its result is shown
    func testTheOverrideIsGivenTheKeyAndDefaultAndItsResultIsShown() {
        var given: [(key: String, defaultValue: String)] = []
        let resolver = LivenessStringResolver { key, defaultValue in
            given.append((key, defaultValue))
            return "No te muevas"
        }

        XCTAssertEqual(resolver(LocalizedStrings.challenge_instruction_hold_still), "No te muevas")
        XCTAssertEqual(given.map { $0.key }, ["amplify_ui_liveness_challenge_instruction_hold_still"])
        XCTAssertEqual(given.map { $0.defaultValue }, ["Hold still"])
    }

    /// Given: A view inside `faceLivenessDetectorLocalizedStrings`
    /// When: It renders
    /// Then: It shows the override's text
    func testTheModifierReachesTheViews() {
        let probe = StringsProbe()
        render(
            StringsReader(probe: probe)
                .faceLivenessDetectorLocalizedStrings { key, _ in "Conectando... (\(key))" }
        )

        XCTAssertEqual(probe.strings.last, "Conectando... (amplify_ui_liveness_challenge_connecting)")
    }

    /// Given: A view without `faceLivenessDetectorLocalizedStrings`
    /// When: It renders
    /// Then: It shows the default text
    func testViewsWithoutTheModifierShowTheDefault() {
        let probe = StringsProbe()
        render(StringsReader(probe: probe))

        XCTAssertEqual(probe.strings.last, "Connecting...")
    }

    /// Given: A view rendered inside `faceLivenessDetectorLocalizedStrings`, with a closure that
    ///   captures the app's language
    /// When: The language changes, so a closure capturing the new language is passed
    /// Then: The view shows the new language's text
    func testPassingANewClosureUpdatesTheViews() {
        let probe = StringsProbe()
        let host = LanguageHost()
        render(LocalizedRoot(host: host, probe: probe))
        XCTAssertEqual(probe.strings.last, "Connecting... (en)")

        host.language = "es"
        spinRunLoop()

        XCTAssertEqual(probe.strings.last, "Connecting... (es)", "a closure for the new language must reach the views")
    }

    // MARK: - Helpers

    private var window: UIWindow?

    private func render<Content: View>(_ view: Content) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        self.window = window
        spinRunLoop()
    }

    private func spinRunLoop() {
        window?.rootViewController?.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    }

    override func tearDown() {
        window = nil
    }
}

/// Records the text every time a ``StringsReader`` renders.
@MainActor
private final class StringsProbe {
    var strings: [String] = []
}

private struct StringsReader: View {
    @Environment(\.faceLivenessDetectorLocalizedStrings) private var localized
    let probe: StringsProbe

    var body: some View {
        let text = localized(LocalizedStrings.challenge_connecting)
        probe.strings.append(text)
        return Text(text)
    }
}

@MainActor
private final class LanguageHost: ObservableObject {
    @Published var language = "en"
}

/// Applies `faceLivenessDetectorLocalizedStrings` the way the docs suggest: the closure captures
/// the language it shows.
private struct LocalizedRoot: View {
    @ObservedObject var host: LanguageHost
    let probe: StringsProbe

    var body: some View {
        StringsReader(probe: probe)
            .faceLivenessDetectorLocalizedStrings { [language = host.language] _, defaultValue in
                "\(defaultValue) (\(language))"
            }
    }
}
