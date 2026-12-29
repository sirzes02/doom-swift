import DoomKit
import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("DOOM v\(Version.number / 100).\(Version.number % 100)")
            .frame(width: 640, height: 400)
    }
}
