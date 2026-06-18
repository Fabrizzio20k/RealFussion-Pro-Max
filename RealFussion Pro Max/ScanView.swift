import SwiftUI
import RealityKit

struct ScanView: View {
    @State private var controller = ScanController()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Scan")
        }
    }

    @ViewBuilder
    private var content: some View {
        switch controller.phase {
        case .unsupported:
            ContentUnavailableView(
                "LiDAR not available",
                systemImage: "exclamationmark.triangle",
                description: Text("Object scanning needs an iPhone Pro with a LiDAR sensor.")
            )

        case .idle:
            VStack(spacing: 24) {
                Image(systemName: "cube.transparent")
                    .font(.system(size: 72))
                    .foregroundStyle(.tint)
                Text("Scan a real object into a 3D model.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Start scanning") { controller.startCapture() }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
            }
            .padding()

        case .capturing:
            captureView

        case .reconstructing(let progress):
            VStack(spacing: 20) {
                ProgressView(value: progress) {
                    Text("Building model")
                }
                .progressViewStyle(.linear)
                Text("\(Int(progress * 100))%")
                    .font(.title2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .padding(40)

        case .finished(let url):
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                Text("Saved to your gallery.")
                    .foregroundStyle(.secondary)
                NavigationLink {
                    ModelViewer(url: url)
                        .ignoresSafeArea()
                        .navigationTitle("Preview")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    Text("View model")
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                Button("Scan another") { controller.reset() }
                    .buttonStyle(.glass)
            }
            .padding()

        case .failed(let message):
            VStack(spacing: 20) {
                Image(systemName: "xmark.octagon.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.red)
                Text(message)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Try again") { controller.reset() }
                    .buttonStyle(.glassProminent)
            }
            .padding()
        }
    }

    @ViewBuilder
    private var captureView: some View {
        if let session = controller.session {
            ZStack(alignment: .bottom) {
                ObjectCaptureView(session: session)
                    .ignoresSafeArea()
                captureControls(for: session)
                    .padding(.bottom, 40)
            }
        }
    }

    @ViewBuilder
    private func captureControls(for session: ObjectCaptureSession) -> some View {
        switch session.state {
        case .ready:
            Button("Place box") { controller.startDetecting() }
                .buttonStyle(.glassProminent)
                .controlSize(.large)

        case .detecting:
            Button("Start capture") { controller.startCapturing() }
                .buttonStyle(.glassProminent)
                .controlSize(.large)

        case .capturing:
            if session.userCompletedScanPass {
                Button("Finish") { controller.finishCapture() }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
            }

        default:
            EmptyView()
        }
    }
}
