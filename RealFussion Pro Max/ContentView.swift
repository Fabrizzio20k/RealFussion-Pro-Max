import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Scan", systemImage: "cube.transparent") {
                ScanView()
            }
            Tab("Gallery", systemImage: "square.grid.2x2") {
                GalleryView()
            }
            Tab("About", systemImage: "info.circle") {
                AboutView()
            }
        }
    }
}

#Preview {
    ContentView()
}
