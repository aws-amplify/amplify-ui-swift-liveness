//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

extension View {
    /// Sets the text shown by the ``FaceLivenessDetectorView`` and all its views.
    ///
    /// By default, each string is looked up with `NSLocalizedString`, first in your app's main
    /// bundle and then in this package, so it follows the app's language as iOS chooses it and
    /// falls back to this package's English text. Use this modifier when your app shows text in a
    /// language it chooses itself, for example one the user picked in the app, or loads its text
    /// at runtime.
    ///
    /// The closure is given each string's key, such as
    /// `amplify_ui_liveness_challenge_instruction_hold_still`, and the text that would otherwise
    /// be shown. Return the text to show, or `defaultValue` to keep the default. The keys are the
    /// ones your app can already define in its own `Localizable.strings`, listed in this package's
    /// `Resources/Base.lproj/Localizable.strings`. The default for
    /// `amplify_ui_liveness_face_not_prepared_reason_pendingCheck` is empty, so nothing is shown
    /// unless you return text for it.
    ///
    /// ```swift
    /// FaceLivenessDetectorView(...)
    ///     .faceLivenessDetectorLocalizedStrings { key, defaultValue in
    ///         appStrings.string(forKey: key, language: selectedLanguage) ?? defaultValue
    ///     }
    /// ```
    ///
    /// The views call the closure each time they show a string, so keep it fast. Passing a new
    /// closure while the views are on screen updates them.
    ///
    /// Web equivalent: the `displayText` prop, which takes named fields rather than keys.
    ///
    /// - Parameter localizedString: Returns the text to show for a key, given the default text.
    public func faceLivenessDetectorLocalizedStrings(
        _ localizedString: @escaping @MainActor (_ key: String, _ defaultValue: String) -> String
    ) -> some View {
        environment(\.faceLivenessDetectorLocalizedStrings, LivenessStringResolver(override: localizedString))
    }
}

/// Resolves a ``LivenessString`` to the text to show, using the app's override if it set one.
struct LivenessStringResolver {
    var override: (@MainActor (_ key: String, _ defaultValue: String) -> String)?

    @MainActor
    func callAsFunction(_ string: LivenessString) -> String {
        override?(string.key, string.defaultValue) ?? string.defaultValue
    }
}

extension EnvironmentValues {
    var faceLivenessDetectorLocalizedStrings: LivenessStringResolver {
        get { self[LivenessStringResolverKey.self] }
        set { self[LivenessStringResolverKey.self] = newValue }
    }
}

private struct LivenessStringResolverKey: EnvironmentKey {
    static let defaultValue = LivenessStringResolver()
}
