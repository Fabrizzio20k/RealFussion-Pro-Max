import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "cube.transparent.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.tint)
                        VStack(alignment: .leading) {
                            Text("RealFussion Pro Max")
                                .font(.headline)
                            Text("LiDAR object scanner")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Section("How it works") {
                    Text("Point the camera at an object, place the bounding box, and walk around it. RealFussion uses the LiDAR sensor and Object Capture to build a textured 3D model on device.")
                }
                Section("Requirements") {
                    Text("iPhone Pro with LiDAR, iOS 26 or later.")
                }
            }
            .navigationTitle("About")
        }
    }
}
