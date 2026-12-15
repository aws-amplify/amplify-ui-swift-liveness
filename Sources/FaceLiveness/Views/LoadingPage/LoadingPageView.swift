//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct LoadingPageView: View {
    @Environment(\.faceLivenessDetectorTheme) private var theme
    @Environment(\.faceLivenessDetectorLocalizedStrings) private var localized

    var body: some View {
        VStack {
            HStack(spacing: 5) {
                // `.tint(_:)` doesn't color the circular style on iOS 15
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: theme.colors.primary))
                    // the text next to it says the same, in the app's language
                    .accessibilityHidden(true)
                Text(localized(LocalizedStrings.challenge_connecting))
                    .font(theme.fonts.body)
                    .foregroundColor(theme.colors.onBackground)
            }
        }
    }
}

struct LoadingPageView_Previews: PreviewProvider {
    static var previews: some View {
        LoadingPageView()
    }
}
