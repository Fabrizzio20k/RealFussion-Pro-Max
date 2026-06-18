import Foundation

enum ModelStore {
    static var folder: URL {
        let dir = URL.documentsDirectory.appending(path: "Models")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static func newModelURL() -> URL {
        folder.appending(path: "Model-\(Int(Date().timeIntervalSince1970)).usdz")
    }

    static func all() -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil
        )) ?? []
        return urls
            .filter { $0.pathExtension.lowercased() == "usdz" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    static func delete(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}
