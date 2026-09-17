//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
@_spi(PredictionsFaceLiveness) import AWSPredictionsPlugin

struct GetReadyPageView: View {
    @Environment(\.faceLivenessDetectorTheme) private var theme
    @Environment(\.faceLivenessDetectorLocalizedStrings) private var localized
    let beginCheckButtonDisabled: Bool
    let onBegin: () -> Void
    let challenge: Challenge
    let cameraPosition: LivenessCamera
    let sharedCaptureSession: LivenessCaptureSession?
    
    init(
        onBegin: @escaping () -> Void,
        beginCheckButtonDisabled: Bool = false,
        challenge: Challenge,
        cameraPosition: LivenessCamera,
        sharedCaptureSession: LivenessCaptureSession? = nil
    ) {
        self.onBegin = onBegin
        self.beginCheckButtonDisabled = beginCheckButtonDisabled
        self.challenge = challenge
        self.cameraPosition = cameraPosition
        self.sharedCaptureSession = sharedCaptureSession
    }

    var body: some View {
        VStack {
            GeometryReader { geometry in
                ZStack {
                    CameraPreviewView(cameraPosition: cameraPosition, sharedCaptureSession: sharedCaptureSession)
                    VStack {
                        WarningBox(
                            titleText: localized(LocalizedStrings.get_ready_photosensitivity_title),
                            bodyText: localized(LocalizedStrings.get_ready_photosensitivity_description),
                            infoButtonAccessibilityLabel: localized(LocalizedStrings.get_ready_photosensitivity_icon_a11y),
                            popoverContent: { photosensitivityWarningPopoverContent }
                        )
                        .accessibilityElement(children: .combine)
                        .opacity(challenge == Challenge.faceMovementAndLightChallenge("2.0.0") ? 1.0 : 0.0)
                        Text(localized(LocalizedStrings.preview_center_your_face_text))
                            .font(theme.fonts.title)
                            .foregroundColor(theme.colors.onBackground)
                            .multilineTextAlignment(.center)
                        Spacer()
                    }.padding()
                }
                // never wider than a 3:4 column of the available height, so the ellipse (sized
                // as a fraction of its container) stays proportionate on wide windows; on
                // phones the width binds, so the layout is unchanged
                .frame(width: LivenessPreviewGeometry.columnWidth(fittingIn: geometry.size))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            beginCheckButton
        }
    }

    private var beginCheckButton: some View {
        Button(
            action: onBegin,
            label: {
                Text(localized(LocalizedStrings.get_ready_begin_check))
                    .font(theme.fonts.body)
                    .foregroundColor(theme.colors.onPrimary)
                    .frame(maxWidth: .infinity)
            }
        )
        .disabled(beginCheckButtonDisabled)
        .frame(height: 52)
        ._background { theme.colors.primary }
        .cornerRadius(14)
        .padding([.leading, .trailing])
        .padding(.bottom, 16)
    }

    private var photosensitivityWarningPopoverContent: some View {
        VStack {
            Text(localized(LocalizedStrings.get_ready_photosensitivity_dialog_title))
                .font(theme.fonts.title3)
                .fontWeight(.medium)
                .frame(alignment: .center)
                .padding()
            Text(localized(LocalizedStrings.get_ready_photosensitivity_dialog_description))
                .font(theme.fonts.body)
                .padding()
            Spacer()
        }
    }
}

struct GetReadyPageView_Previews: PreviewProvider {
    static var previews: some View {
        GetReadyPageView(
            onBegin: {},
            challenge: .faceMovementAndLightChallenge("2.0.0"),
            cameraPosition: .front)
    }
}
