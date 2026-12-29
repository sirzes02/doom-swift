import SwiftUI

struct ContentView: View {
    let renderer: Result<ScreenRenderer, any Error>

    var body: some View {
        content
            .frame(minWidth: 640, maxWidth: .infinity, minHeight: 480, maxHeight: .infinity)
            .background(.black)
    }

    /// The monitors of 1993 stretched the 320 x 200 pixels to 4:3, and the art was drawn to be seen like that.
    @ViewBuilder private var content: some View {
        switch renderer {
        case let .success(renderer):
            ScreenView(renderer: renderer)
                .aspectRatio(4 / 3, contentMode: .fit)
        case let .failure(error):
            Text(error.localizedDescription)
                .foregroundStyle(.white)
                .padding()
        }
    }
}
