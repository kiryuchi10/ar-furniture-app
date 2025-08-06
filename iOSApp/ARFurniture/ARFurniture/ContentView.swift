import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            ARViewContainer()
                .navigationTitle("AR Furniture")
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}