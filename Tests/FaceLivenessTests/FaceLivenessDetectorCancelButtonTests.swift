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
final class FaceLivenessDetectorCancelButtonTests: XCTestCase {
    private func makeDetector() -> FaceLivenessDetectorView {
        FaceLivenessDetectorView(
            sessionID: UUID().uuidString,
            credentialsProvider: MockCredentialsProvider {
                MockAWSCredentials(accessKeyId: "accessKey", secretAccessKey: "secretKey")
            },
            region: "us-east-1",
            isPresented: .constant(true),
            onCompletion: { _ in }
        )
    }

    /// Given: A detector with no cancel button options set
    /// When: Its close button is resolved
    /// Then: It's the standard close button
    func testTheStandardCloseButtonShowsByDefault() {
        XCTAssertEqual(makeDetector().cancelButtonOptions.resolved, .standard)
    }

    /// Given: A detector
    /// When: `hidesCancelButton` is set to `true`, then back to `false`
    /// Then: The close button is hidden, then standard again
    func testHidesCancelButtonHidesTheCloseButton() {
        let hidden = makeDetector().hidesCancelButton()
        XCTAssertEqual(hidden.cancelButtonOptions.resolved, .hidden)

        let shown = hidden.hidesCancelButton(false)
        XCTAssertEqual(shown.cancelButtonOptions.resolved, .standard)
    }

    /// Given: A detector with a replacement close button, inside
    ///   `faceLivenessDetectorLocalizedStrings`
    /// When: The replacement is rendered and calls the cancel action in its configuration
    /// Then: The action is the one that cancels the check, and the configuration has the app's
    ///   text for the close button's accessibility label
    func testTheReplacementIsGivenTheCancelActionAndAccessibilityLabel() {
        var givenConfiguration: FaceLivenessDetectorView.CancelButtonConfiguration?
        let detector = makeDetector().cancelButton { configuration -> EmptyView in
            givenConfiguration = configuration
            return EmptyView()
        }
        XCTAssertEqual(detector.cancelButtonOptions.resolved, .custom)

        var cancelled = false
        render(
            CancelButton(options: detector.cancelButtonOptions, action: { cancelled = true })
                .faceLivenessDetectorLocalizedStrings { _, _ in "Cerrar" }
        )
        givenConfiguration?.cancel()

        XCTAssertTrue(cancelled)
        XCTAssertEqual(givenConfiguration?.accessibilityLabel, "Cerrar")
    }

    /// Given: A detector with both a replacement close button and `hidesCancelButton`
    /// When: They're set in either order
    /// Then: The close button is hidden
    func testHidingWinsOverAReplacementWhicheverIsSetFirst() {
        let replacedThenHidden = makeDetector()
            .cancelButton { _ in Text("Leave") }
            .hidesCancelButton()
        let hiddenThenReplaced = makeDetector()
            .hidesCancelButton()
            .cancelButton { _ in Text("Leave") }

        XCTAssertEqual(replacedThenHidden.cancelButtonOptions.resolved, .hidden)
        XCTAssertEqual(hiddenThenReplaced.cancelButtonOptions.resolved, .hidden)
    }

    // MARK: - Helpers

    private var window: UIWindow?

    private func render<Content: View>(_ view: Content) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        self.window = window
        window.rootViewController?.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    }

    override func tearDown() {
        window = nil
    }
}
