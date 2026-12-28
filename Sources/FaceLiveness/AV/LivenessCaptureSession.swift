//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import UIKit
import AVFoundation

class LivenessCaptureSession {
    let captureDevice: LivenessCaptureDevice
    private let captureQueue = DispatchQueue(label: "com.amazonaws.faceliveness.cameracapturequeue")
    /// Runs the blocking camera start and stop. Shared so a new session starts after the previous one stops.
    private static let configurationQueue = DispatchQueue(label: "com.amazonaws.faceliveness.sessionconfiguration", qos: .userInteractive)
    let outputDelegate: AVCaptureVideoDataOutputSampleBufferDelegate
    /// Locked because the service's queue can stop the camera while the main thread uses it.
    var captureSession: AVCaptureSession? {
        get { captureSessionStorage.value }
        set { captureSessionStorage.value = newValue }
    }
    private let captureSessionStorage = Synchronized<AVCaptureSession?>(nil)
    
    var outputSampleBufferCapturer: OutputSampleBufferCapturer? {
        return outputDelegate as? OutputSampleBufferCapturer
    }

    init(captureDevice: LivenessCaptureDevice, outputDelegate: AVCaptureVideoDataOutputSampleBufferDelegate) {
        self.captureDevice = captureDevice
        self.outputDelegate = outputDelegate
    }

    func configureCamera(frame: CGRect) throws -> CALayer {
        // keep the camera the get ready screen started, rather than restarting it
        stopPreview()
        if captureSession == nil {
            try configureCamera()
        }

        guard let captureSession = captureSession else {
            throw LivenessCaptureSessionError.captureSessionUnavailable
        }
        
        let previewLayer = previewLayer(
            frame: frame,
            for: captureSession
        )

        return previewLayer
    }
    
    func configureCamera() throws {
        guard let camera = captureDevice.avCaptureDevice
        else { throw LivenessCaptureSessionError.cameraUnavailable }

        let cameraInput = try AVCaptureDeviceInput(device: camera)
        let videoOutput = AVCaptureVideoDataOutput()

        teardownExistingSession(input: cameraInput)
        captureSession = AVCaptureSession()

        guard let captureSession = captureSession else {
            throw LivenessCaptureSessionError.captureSessionUnavailable
        }

        try setupInput(cameraInput, for: captureSession)
        captureSession.sessionPreset = captureDevice.preset
        try setupOutput(videoOutput, for: captureSession)
        try captureDevice.configure()

        videoOutput.setSampleBufferDelegate(
            outputDelegate,
            queue: captureQueue
        )
    }

    func startSession() {
        guard let session = captureSession else { return }
        let diagnostics = outputSampleBufferCapturer?.diagnostics
        let facing = captureDevice.avCaptureDevice?.position
        Self.configurationQueue.async {
            session.startRunning()
            if session.isRunning {
                diagnostics?.onCameraBound(facing: facing == .back ? "back" : "front")
            }
        }
    }

    /// Starts the camera for the get ready screen, sending its frames to `onFrame`. The check
    /// then takes over the running session in `configureCamera(frame:)`.
    func startPreview(onFrame: @escaping (CVImageBuffer) -> Void) throws {
        outputSampleBufferCapturer?.previewFrameHandler.value = onFrame
        if captureSession == nil {
            do {
                try configureCamera()
            } catch {
                // drop the half-configured session, so the check configures the camera again
                // and reports the error if it fails again
                stopPreview()
                stopRunning()
                throw error
            }
        }
        startSession()
    }

    /// Stops sending frames to the get ready screen; the camera keeps running for the check.
    func stopPreview() {
        outputSampleBufferCapturer?.previewFrameHandler.value = nil
    }

    /// Tears the session down on the configuration queue without blocking the caller.
    /// Only the first of concurrent or repeated calls does anything.
    func stopRunning() {
        guard let session = captureSessionStorage.exchange(nil) else { return }

        Self.configurationQueue.async {
            if session.isRunning {
                session.stopRunning()
            }

            session.beginConfiguration()
            for input in session.inputs {
                session.removeInput(input)
            }

            for output in session.outputs {
                session.removeOutput(output)
            }
            session.commitConfiguration()
        }
    }

    private func teardownExistingSession(input: AVCaptureDeviceInput) {
        stopRunning()
        captureSession?.removeInput(input)
    }

    private func setupInput(
        _ input: AVCaptureDeviceInput,
        for captureSession: AVCaptureSession
    ) throws {
        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        } else {
            throw LivenessCaptureSessionError.captureSessionInputUnavailable
        }
    }

    private func setupOutput(
        _ output: AVCaptureVideoDataOutput,
        for captureSession: AVCaptureSession
    ) throws {
        if captureSession.canAddOutput(output) {
            captureSession.addOutput(output)
        } else {
            throw LivenessCaptureSessionError.captureSessionOutputUnavailable
        }
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]

        output.connections
            .filter(\.isVideoOrientationSupported)
            .forEach {
                $0.videoOrientation = .portrait
                $0.isVideoMirrored = true
        }
    }

    private func previewLayer(
        frame: CGRect,
        for captureSession: AVCaptureSession
    ) -> AVCaptureVideoPreviewLayer {
        let previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.connection?.videoOrientation = .portrait
        previewLayer.frame = frame
        return previewLayer
    }
}
