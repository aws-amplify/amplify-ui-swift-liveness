//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import XCTest
import AVFoundation
@testable import FaceLiveness

final class LivenessCaptureSessionTests: XCTestCase {
    private let configurationQueue = "com.amazonaws.faceliveness.sessionconfiguration"

    /// Given: A camera that is still starting
    /// When: The main thread stops it, as the timeout does
    /// Then: The call returns at once and teardown runs on the configuration queue after the start
    func testStopRunningDoesNotBlockTheCallerAndFollowsTheStart() {
        let log = EventLog<String>()
        let session = RecordingCaptureSession(name: "check", log: log)
        let startGate = makeGate()
        session.startGate = startGate
        let torndown = expectation(description: "outputs removed")
        session.onRemoveOutput = { torndown.fulfill() }
        let captureSession = makeCaptureSession(with: session)

        captureSession.startSession()
        captureSession.stopRunning()

        XCTAssertNil(captureSession.captureSession)
        XCTAssertEqual(log.events, [], "the camera was torn down on the caller's thread")

        startGate.signal()
        wait(for: [torndown], timeout: 5)
        XCTAssertEqual(log.events, [
            "check.startRunning on \(configurationQueue)",
            "check.stopRunning on \(configurationQueue)",
            "check.removeOutput on \(configurationQueue)"
        ])
    }

    /// Given: A running camera
    /// When: Several threads stop it at once, then the view stops it again
    /// Then: It is torn down once
    func testConcurrentAndRepeatedStopsTearTheSessionDownOnce() {
        let log = EventLog<String>()
        let session = RecordingCaptureSession(name: "check", log: log, isRunning: true)
        let captureSession = makeCaptureSession(with: session)

        DispatchQueue.concurrentPerform(iterations: 8) { _ in
            captureSession.stopRunning()
        }
        captureSession.stopRunning()
        waitForConfigurationQueue()

        XCTAssertNil(captureSession.captureSession)
        XCTAssertEqual(log.events, [
            "check.stopRunning on \(configurationQueue)",
            "check.removeOutput on \(configurationQueue)"
        ])
    }

    /// Given: A camera that is still starting
    /// When: It is stopped and the next check starts its camera right away
    /// Then: The next camera starts after the first one is torn down
    func testNextSessionStartsOnceThePreviousOneIsTornDown() {
        let log = EventLog<String>()
        let first = RecordingCaptureSession(name: "first", log: log)
        let startGate = makeGate()
        first.startGate = startGate
        let next = RecordingCaptureSession(name: "next", log: log)
        let nextStarted = expectation(description: "next camera started")
        next.onStart = { nextStarted.fulfill() }
        let firstCaptureSession = makeCaptureSession(with: first)
        let nextCaptureSession = makeCaptureSession(with: next)

        firstCaptureSession.startSession()
        firstCaptureSession.stopRunning()
        nextCaptureSession.startSession()
        startGate.signal()

        wait(for: [nextStarted], timeout: 5)
        XCTAssertEqual(log.events, [
            "first.startRunning on \(configurationQueue)",
            "first.stopRunning on \(configurationQueue)",
            "first.removeOutput on \(configurationQueue)",
            "next.startRunning on \(configurationQueue)"
        ])
    }

    // MARK: - Helpers

    /// A `LivenessCaptureSession` holding `session`, with an output to remove.
    private func makeCaptureSession(with session: AVCaptureSession) -> LivenessCaptureSession {
        let output = AVCaptureVideoDataOutput()
        XCTAssertTrue(session.canAddOutput(output))
        session.addOutput(output)

        let captureSession = LivenessCaptureSession(
            captureDevice: .init(avCaptureDevice: nil),
            outputDelegate: CameraPreviewOutputSampleBufferDelegate { _ in }
        )
        captureSession.captureSession = session
        return captureSession
    }

    /// Holds a camera start until signalled; released at teardown so a failing test can't block the queue.
    private func makeGate() -> DispatchSemaphore {
        let gate = DispatchSemaphore(value: 0)
        addTeardownBlock { gate.signal() }
        return gate
    }

    /// Waits for queued work by starting a camera on the shared serial queue.
    private func waitForConfigurationQueue() {
        let started = expectation(description: "configuration queue drained")
        let barrier = RecordingCaptureSession(name: "barrier", log: EventLog())
        barrier.onStart = { started.fulfill() }
        makeCaptureSession(with: barrier).startSession()
        wait(for: [started], timeout: 5)
    }
}

/// A camera-less capture session that records each call and the queue it ran on.
private final class RecordingCaptureSession: AVCaptureSession, @unchecked Sendable {
    private let name: String
    private let log: EventLog<String>
    private let runningState: Synchronized<Bool>
    /// Holds `startRunning()` until signalled, like a slow camera start.
    var startGate: DispatchSemaphore?
    var onStart: (() -> Void)?
    var onRemoveOutput: (() -> Void)?

    init(name: String, log: EventLog<String>, isRunning: Bool = false) {
        self.name = name
        self.log = log
        self.runningState = Synchronized(isRunning)
        super.init()
    }

    override var isRunning: Bool { runningState.value }

    override func startRunning() {
        _ = startGate?.wait(timeout: .now() + 5)
        runningState.value = true
        record("startRunning")
        onStart?()
    }

    override func stopRunning() {
        runningState.value = false
        record("stopRunning")
    }

    override func removeInput(_ input: AVCaptureInput) {
        record("removeInput")
        super.removeInput(input)
    }

    override func removeOutput(_ output: AVCaptureOutput) {
        record("removeOutput")
        super.removeOutput(output)
        onRemoveOutput?()
    }

    private func record(_ call: String) {
        let queue = String(cString: __dispatch_queue_get_label(nil))
        log.append("\(name).\(call) on \(queue)")
    }
}
