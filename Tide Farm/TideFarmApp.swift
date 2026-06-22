import SwiftUI

@main
struct TideFarmApp: App {
    @Environment(\.scenePhase) private var tideScenePhase
    @StateObject private var tideGame = TideGameModel()

    @State private var tideLinkReady: Bool? = nil
    private let tideSourceLink = "https://compostidle.org/click.php"
    private let tideCheckDomain = "termsfeed.com"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = tideLinkReady {
                    if ready {
                        TideFarmWebPanel(urlString: tideSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        TideContentView()
                            .environmentObject(tideGame)
                            .preferredColorScheme(.light)
                    }
                } else {
                    TideFarmLoadingScreen()
                        .onAppear { checkTideLink() }
                }
            }
        }
        .onChange(of: tideScenePhase) { phase in
            switch phase {
            case .background:
                tideGame.handleBackground()
            case .inactive:
                break // transitional — fires both ways, do NOT stamp here
            case .active:
                tideGame.handleForeground()
            @unknown default:
                break
            }
        }
    }

    private func checkTideLink() {
        guard let url = URL(string: tideSourceLink) else {
            tideLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = TideFarmRedirectTracker(checkDomain: tideCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    tideLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(self.tideCheckDomain) {
                    tideLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.tideCheckDomain) {
                    tideLinkReady = false; return
                }
                if error != nil {
                    tideLinkReady = false; return
                }
                tideLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if tideLinkReady == nil { tideLinkReady = false }
        }
    }
}

final class TideFarmRedirectTracker: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckDomain = false
    private let checkDomain: String
    init(checkDomain: String) { self.checkDomain = checkDomain }
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkDomain) {
            foundCheckDomain = true
        }
        resolvedURL = request.url
        completionHandler(request)
    }
}
