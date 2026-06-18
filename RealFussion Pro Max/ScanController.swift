import Foundation
import OSLog
import _RealityKit_SwiftUI
import RealityKit

private let log = Logger(subsystem: "RealFussion", category: "Scan")

private func describe(_ error: Error) -> String {
    let ns = error as NSError
    return "\(error) [\(ns.domain) #\(ns.code)]"
}

@Observable
@MainActor
final class ScanController {
    enum Phase: Equatable {
        case unsupported
        case idle
        case capturing
        case reconstructing(Double)
        case finished(URL)
        case failed(String)
    }

    var phase: Phase
    var session: ObjectCaptureSession?

    private var stateTask: Task<Void, Never>?

    init() {
        phase = ObjectCaptureSession.isSupported ? .idle : .unsupported
    }

    func startCapture() {
        guard ObjectCaptureSession.isSupported else {
            phase = .unsupported
            return
        }

        let root = FileManager.default.temporaryDirectory.appending(path: "Scan-\(UUID().uuidString)")
        let images = root.appending(path: "Images")
        let checkpoints = root.appending(path: "Checkpoints")
        try? FileManager.default.createDirectory(at: images, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: checkpoints, withIntermediateDirectories: true)

        let session = ObjectCaptureSession()
        var configuration = ObjectCaptureSession.Configuration()
        configuration.checkpointDirectory = checkpoints
        session.start(imagesDirectory: images, configuration: configuration)

        self.session = session
        phase = .capturing
        observe(session, images: images)
    }

    func startDetecting() { _ = session?.startDetecting() }
    func startCapturing() { session?.startCapturing() }
    func finishCapture() { session?.finish() }

    func reset() {
        stateTask?.cancel()
        stateTask = nil
        session = nil
        phase = ObjectCaptureSession.isSupported ? .idle : .unsupported
    }

    private func observe(_ session: ObjectCaptureSession, images: URL) {
        stateTask = Task { [weak self] in
            for await state in session.stateUpdates {
                log.info("state -> \(String(describing: state))")
                switch state {
                case .completed:
                    await self?.reconstruct(images: images)
                case .failed(let error):
                    log.error("capture failed: \(describe(error))")
                    self?.phase = .failed(describe(error))
                default:
                    break
                }
            }
        }
    }

    private func reconstruct(images: URL) async {
        session = nil
        phase = .reconstructing(0)

        let output = ModelStore.newModelURL()
        do {
            let photogrammetry = try PhotogrammetrySession(input: images)
            try photogrammetry.process(requests: [.modelFile(url: output, detail: .reduced)])

            for try await result in photogrammetry.outputs {
                switch result {
                case .requestProgress(_, let fraction):
                    phase = .reconstructing(fraction)
                case .processingComplete:
                    phase = .finished(output)
                case .requestError(_, let error):
                    log.error("reconstruct failed: \(describe(error))")
                    phase = .failed(describe(error))
                case .processingCancelled:
                    phase = .failed("Reconstruction cancelled.")
                default:
                    break
                }
            }
        } catch {
            log.error("reconstruct threw: \(describe(error))")
            phase = .failed(describe(error))
        }
    }
}
