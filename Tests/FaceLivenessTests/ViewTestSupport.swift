//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import UIKit

/// Hosts a SwiftUI view in a key window, so it renders with a real environment. Keep it while
/// the test needs the view on screen.
@MainActor
final class HostedView {
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))

    init<Content: View>(_ view: Content) {
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        spinRunLoop()
    }

    /// Lets SwiftUI apply pending updates.
    func spinRunLoop() {
        window.rootViewController?.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    }
}
