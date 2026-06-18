import SwiftUI
import QuickLook

struct GalleryView: View {
    @State private var models: [URL] = []

    var body: some View {
        NavigationStack {
            Group {
                if models.isEmpty {
                    ContentUnavailableView(
                        "No models yet",
                        systemImage: "cube",
                        description: Text("Scan an object and it will show up here.")
                    )
                } else {
                    List {
                        ForEach(models, id: \.self) { url in
                            NavigationLink {
                                ModelViewer(url: url)
                                    .ignoresSafeArea()
                                    .navigationTitle(url.deletingPathExtension().lastPathComponent)
                                    .navigationBarTitleDisplayMode(.inline)
                            } label: {
                                Label(
                                    url.deletingPathExtension().lastPathComponent,
                                    systemImage: "cube.fill"
                                )
                            }
                        }
                        .onDelete(perform: deleteAt)
                    }
                }
            }
            .navigationTitle("Gallery")
        }
        .onAppear { models = ModelStore.all() }
    }

    private func deleteAt(_ offsets: IndexSet) {
        for index in offsets { ModelStore.delete(models[index]) }
        models = ModelStore.all()
    }
}

struct ModelViewer: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: QLPreviewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(url: url) }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL
        init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}
