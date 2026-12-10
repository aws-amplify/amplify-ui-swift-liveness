//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// A string shown by the liveness views. Its default is looked up each time it's read, in the
/// app's main bundle and then this package's, and can be replaced with
/// ``View/faceLivenessDetectorLocalizedStrings(_:)``.
struct LivenessString {
    let key: String

    init(_ key: String) {
        self.key = key
    }

    // computed on every read, so a language the app switches to while running is picked up (#280)
    var defaultValue: String { key.localized() }
}

enum LocalizedStrings {
    /// en = "Photosensitivity Warning"
    static let get_ready_photosensitivity_title = LivenessString("amplify_ui_liveness_get_ready_photosensitivity_title")

    /// en = "This check displays colored lights. Use caution if you are photosensitive."
    static let get_ready_photosensitivity_description = LivenessString("amplify_ui_liveness_get_ready_photosensitivity_description")

    /// en = "Photosensitivity Information"
    static let get_ready_photosensitivity_icon_a11y = LivenessString("amplify_ui_liveness_get_ready_photosensitivity_icon_a11y")

    /// en = "Photosensitivity warning"
    static let get_ready_photosensitivity_dialog_title = LivenessString("amplify_ui_liveness_get_ready_photosensitivity_dialog_title")

    /// en = "A small percentage of individuals may experience epileptic seizures when exposed to colored lights. Use caution if you, or anyone in your family, have an epileptic condition."
    static let get_ready_photosensitivity_dialog_description = LivenessString("amplify_ui_liveness_get_ready_photosensitivity_dialog_description")

    /// en = "Start video check"
    static let get_ready_begin_check = LivenessString("amplify_ui_liveness_get_ready_begin_check")

    /// en = "REC"
    static let challenge_recording_indicator_label = LivenessString("amplify_ui_liveness_challenge_recording_indicator_label")

    /// en = "Move back"
    static let challenge_instruction_move_face_back = LivenessString("amplify_ui_liveness_challenge_instruction_move_face_back")

    /// en = "Move closer"
    static let challenge_instruction_move_face_closer = LivenessString("amplify_ui_liveness_challenge_instruction_move_face_closer")

    /// en = "Hold still"
    static let challenge_instruction_hold_still = LivenessString("amplify_ui_liveness_challenge_instruction_hold_still")

    /// en = "Only one face per check"
    static let challenge_instruction_multiple_faces_detected = LivenessString("amplify_ui_liveness_challenge_instruction_multiple_faces_detected")

    /// en = "Connecting..."
    static let challenge_connecting = LivenessString("amplify_ui_liveness_challenge_connecting")

    /// en = "Verifying"
    static let challenge_verifying = LivenessString("amplify_ui_liveness_challenge_verifying")

    /// en = "Change Your Camera Settings"
    static let camera_setting_alert_title = LivenessString("amplify_ui_liveness_camera_setting_alert_title")

    /// en = "Allow camera permission in settings."
    static let camera_setting_alert_message = LivenessString("amplify_ui_liveness_camera_setting_alert_message")

    /// en = "Update Setting"
    static let camera_setting_alert_update_setting_button_text = LivenessString("amplify_ui_liveness_camera_setting_alert_update_setting_button_text")

    /// en = "Not Now"
    static let camera_setting_alert_not_now_button_text = LivenessString("amplify_ui_liveness_camera_setting_alert_not_now_button_text")

    /// en = "Close"
    static let close_button_a11y = LivenessString("amplify_ui_liveness_close_button_a11y")

    /// en = "Portrait orientation required"
    static let orientation_prompt_title = LivenessString("amplify_ui_liveness_orientation_prompt_title")

    /// en = "Rotate your device to portrait (vertical) orientation to continue."
    static let orientation_prompt_description = LivenessString("amplify_ui_liveness_orientation_prompt_description")
    
    /// en = "Center your face"
    static let preview_center_your_face_text = LivenessString("amplify_ui_liveness_center_your_face_text")
    
    /// en = "Change Camera Setting"
    static let camera_permission_change_setting_button_title = LivenessString("amplify_ui_liveness_camera_permission_button_title")
    
    /// en = "Camera is not accessible"
    static let camera_permission_change_setting_header = LivenessString("amplify_ui_liveness_camera_permission_button_header")
    
    /// en = "You may have to go into settings to grant camera permissions and close the app and retry"
    static let camera_permission_change_setting_description = LivenessString("amplify_ui_liveness_camera_permission_button_description")
    
    /// en = ""
    static let amplify_ui_liveness_face_not_prepared_reason_pendingCheck = LivenessString("amplify_ui_liveness_face_not_prepared_reason_pendingCheck")
    
    /// en = "Move closer"
    static let amplify_ui_liveness_face_not_prepared_reason_move_face_closer = LivenessString("amplify_ui_liveness_face_not_prepared_reason_move_face_closer")
    
    /// en = "Move face in front of camera"
    static let amplify_ui_liveness_face_not_prepared_reason_no_face = LivenessString("amplify_ui_liveness_face_not_prepared_reason_no_face")
    
    /// en = "Move face farther away"
    static let amplify_ui_liveness_face_not_prepared_reason_face_too_close = LivenessString("amplify_ui_liveness_face_not_prepared_reason_face_too_close")
}
