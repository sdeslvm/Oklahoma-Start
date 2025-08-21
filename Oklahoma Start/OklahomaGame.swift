import Foundation
import SwiftUI

struct OklahomaEntryScreen: View {
    @StateObject private var loader: OklahomaWebLoader

    init(loader: OklahomaWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            OklahomaWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                OklahomaProgressIndicator(value: percent)
            case .failure(let err):
                OklahomaErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                OklahomaOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct OklahomaProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            OklahomaLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct OklahomaErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct OklahomaOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
