//
//  ContentView.swift
//  rootshell-vnc
//
//  Created by Kit Knox on 3/17/26.
//

import SwiftUI
import rootshellVNC
import RFBTransport

#if os(iOS)
import UIKit
#endif

#if targetEnvironment(macCatalyst)
/// Objective-C declaration for the AppKit responder action exposed through
/// Catalyst's hosting window. Declaring it here gives `#selector` a symbol it
/// can validate without importing AppKit, which is unavailable to Catalyst.
@objc private protocol CatalystFullScreenResponder {
    @objc optional func toggleFullScreen(_ sender: Any?)
}
#endif

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var session: VNCSession
    @State private var clipboardSynchronizer: VNCClipboardSynchronizer
    @State private var isFullScreen = false
    #if os(iOS) && !targetEnvironment(macCatalyst)
    @State private var backgroundTimeExtension = BackgroundTimeExtension()
    #endif

    init() {
        let session = VNCSession()
        self._session = State(initialValue: session)
        self._clipboardSynchronizer = State(
            initialValue: VNCClipboardSynchronizer(session: session))
    }

    var body: some View {
        Group {
            if session.connectionState.isConnected, isFullScreen {
                // A hidden navigation bar still reserves its container's safe
                // area on iPad. Remove the NavigationStack from the hierarchy
                // entirely so the framebuffer owns the physical screen.
                remoteDesktop
            } else {
                NavigationStack {
                    standardContent
                }
            }
        }
        #if os(iOS)
        // `persistentSystemOverlays` does not consistently own the iPad status
        // bar when the content lives inside a NavigationStack. Apply the
        // explicit preference at the stack/scene boundary so the clock, Wi-Fi,
        // and battery indicators cannot remain over the remote desktop.
        .statusBarHidden(isFullScreen)
        #endif

        .onChange(of: scenePhase) { _, newPhase in
            #if os(iOS) && !targetEnvironment(macCatalyst)
            updateBackgroundTimeExtension(for: newPhase)
            #endif
        }
        .onChange(of: session.connectionState) { _, newState in
            #if os(iOS) && !targetEnvironment(macCatalyst)
            updateBackgroundTimeExtension(for: scenePhase)

            // Arm full screen while the connection is still negotiating. That
            // way the first connected RemoteDesktopView is created directly
            // in the full-screen hierarchy and can never publish the smaller
            // NavigationStack geometry as the active client display size.
            if newState.isConnecting || newState.isConnected {
                enterFullScreen()
            } else if isFullScreen {
                exitFullScreen()
            }
            #else
            if !newState.isConnected, !newState.isConnecting, isFullScreen {
                exitFullScreen()
            }
            #endif
        }
        #if targetEnvironment(macCatalyst)
        // Catalyst posts the AppKit window notifications through the default
        // notification center. Observing both keeps the viewer in sync when
        // full screen is changed with the green button, the View menu, or Esc.
        .onReceive(NotificationCenter.default.publisher(
            for: Notification.Name("NSWindowWillEnterFullScreenNotification")
        )) { _ in
            isFullScreen = true
        }
        .onReceive(NotificationCenter.default.publisher(
            for: Notification.Name("NSWindowDidExitFullScreenNotification")
        )) { _ in
            isFullScreen = false
        }
        #endif
    }

    #if os(iOS) && !targetEnvironment(macCatalyst)
    private func updateBackgroundTimeExtension(for phase: ScenePhase) {
        let needsConnectionTime = session.connectionState.isConnecting
            || session.connectionState.isConnected

        // Acquire the assertion as soon as the scene becomes inactive. Waiting
        // for `.background` leaves a small unprotected window in which active
        // sockets can already fail and change the session to a disconnected
        // state, preventing the request from ever being made.
        if phase != .active, needsConnectionTime {
            backgroundTimeExtension.begin()
        } else if phase == .active {
            // Once acquired, keep the assertion through transient connection
            // state changes so reconnect work remains eligible to run.
            backgroundTimeExtension.end()
        }
    }
    #endif

    @ViewBuilder
    private var standardContent: some View {
        switch session.connectionState {
        case .idle, .disconnected:
            MiniLogin(session: session)
        case .connecting:
            // Black backdrop so the transition into the remote desktop (also
            // black until the first frame) is seamless; the glass card carries
            // live handshake-phase text and a cancel escape hatch.
            ZStack {
                Color.black
                    .ignoresSafeArea()
                ConnectionStatusOverlay(session: session)
            }
        case .connected, .reconnecting:
            remoteDesktop
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Text(session.serverName)
                            .font(.headline)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("연결 종료") {
                            session.disconnect()
                        }
                    }
                }
        case .disconnecting:
            VStack(spacing: 16) {
                ProgressView()
                Text("연결 종료 중…")
                    .foregroundStyle(.secondary)
            }
        case .failed(let reason):
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                    .foregroundStyle(.red)
                Text("연결 실패")
                    .font(.headline)
                Text(reason)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("다시 시도") {
                    session.retryConnection()
                    // Initial connection failures intentionally discard their
                    // credentials, so return to the form when there is no
                    // established session available to retry.
                    if case .failed = session.connectionState {
                        session.connectionState = .idle
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }

    private var remoteDesktop: some View {
        RemoteDesktopView(
            session: session,
            isFullScreen: isFullScreen,
            toggleFullScreen: toggleFullScreen,
            clipboardSynchronizer: clipboardSynchronizer,
            initialViewportPanningMode: .continuous,
            initialPointerMode: .trackpad, pointerSpeed: 1.15, cursorHeight: 24)
            // RemoteDesktopView applies its own dock-aware keyboard inset.
            // Ignore the system regions here so SwiftUI does not reserve a
            // full keyboard-sized area for a detached iPad keyboard.
            .ignoresSafeArea(.keyboard)
            .persistentSystemOverlays(isFullScreen ? .hidden : .automatic)
            .animation(.easeInOut(duration: 0.2), value: isFullScreen)
    }

    private func toggleFullScreen() {
        isFullScreen ? exitFullScreen() : enterFullScreen()
    }

    private func enterFullScreen() {
        guard !isFullScreen else { return }
        #if targetEnvironment(macCatalyst)
        isFullScreen = true
        if !toggleCatalystFullScreen() {
            isFullScreen = false
        }
        #else
        isFullScreen = true
        #endif
    }

    private func exitFullScreen() {
        guard isFullScreen else { return }
        #if targetEnvironment(macCatalyst)
        toggleCatalystFullScreen()
        #else
        isFullScreen = false
        #endif
    }

    #if targetEnvironment(macCatalyst)
    /// `toggleFullScreen:` is the public macOS responder-chain action used by
    /// the standard View > Enter Full Screen command. Sending it through
    /// UIApplication lets Catalyst hand the request to its hosting NSWindow.
    @discardableResult
    private func toggleCatalystFullScreen() -> Bool {
        UIApplication.shared.sendAction(
            #selector(CatalystFullScreenResponder.toggleFullScreen(_:)),
            to: nil,
            from: nil,
            for: nil)
    }
    #endif


}

#if os(iOS) && !targetEnvironment(macCatalyst)
/// Owns the finite amount of execution time iOS may grant after the app moves
/// to the background, giving an active connection a chance to remain alive.
@MainActor
private final class BackgroundTimeExtension {
    private var identifier: UIBackgroundTaskIdentifier = .invalid

    func begin() {
        guard identifier == .invalid else { return }

        identifier = UIApplication.shared.beginBackgroundTask(
            withName: "Keep VNC connection alive"
        ) { [weak self] in
            self?.end()
        }
    }

    func end() {
        guard identifier != .invalid else { return }

        let taskToEnd = identifier
        identifier = .invalid
        UIApplication.shared.endBackgroundTask(taskToEnd)
    }

    deinit {
        if identifier != .invalid {
            UIApplication.shared.endBackgroundTask(identifier)
        }
    }
}
#endif

#Preview {
    ContentView()
}

private struct MiniLogin: View {
    let session: VNCSession
    private static let defaults: [String: String] = {
        guard let file = Bundle.main.url(forResource: "MiniLocal", withExtension: "plist"),
              let data = try? Data(contentsOf: file) else { return [:] }
        return (try? PropertyListDecoder().decode([String: String].self, from: data)) ?? [:]
    }()
    @State private var user = MiniLogin.defaults["user"] ?? ""
    @AppStorage("networkProfile") private var profile = 0
    @State private var password = ""
    @State private var busy = false
    @State private var error = ""
    @FocusState private var editing: Bool
    @State private var host = MiniLogin.defaults["host"] ?? ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Label("MINI REMOTE", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.caption.bold()).tracking(2).foregroundStyle(.mint)
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mac mini").font(.largeTitle.bold())
                        TextField("Tailscale IP / hostname", text: $host)
                            .font(.body.monospaced()).foregroundStyle(.secondary)
                            .keyboardType(.asciiCapable).textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Spacer()
                    Image(systemName: "macmini.fill").font(.system(size: 52)).foregroundStyle(.mint)
                }.padding(.vertical, 12)
                VStack(spacing: 16) {
                    TextField("Mac 계정 이름", text: $user)
                        .textContentType(.username).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.next).onSubmit { editing = true }
                    Divider()
                    SecureField("Mac 로그인 암호", text: $password)
                        .textContentType(.password).focused($editing).submitLabel(.go).onSubmit(connect)
                }.padding(20).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                Picker("전송 모드", selection: $profile) {
                    Text("모바일").tag(0)
                    Text("고화질").tag(1)
                    Text("안정 연결").tag(2)
                }.pickerStyle(.segmented)
                Text(["데이터 절약 · 오디오 끔", "빠른 Wi-Fi · 원본 대역폭", "화면이 끊길 때 · TCP 자동 해상도"][profile])
                    .font(.caption).foregroundStyle(.secondary)
                Button(action: connect) {
                    Label(busy ? "연결 중…" : "화면 연결", systemImage: "desktopcomputer")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 10)
                }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black).disabled(!ready)
                if !error.isEmpty { Text(error).foregroundStyle(.orange) }
                Label("아이폰에서 Tailscale을 켜 주세요. Mac 로그인 암호는 기기에 저장하지 않습니다.", systemImage: "lock.shield")
                    .font(.footnote).foregroundStyle(.secondary)
            }.frame(maxWidth: 440).padding(24).padding(.top, 32).frame(maxWidth: .infinity)
        }.background(Color(red: 0.04, green: 0.08, blue: 0.12).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private var ready: Bool { !busy && !host.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !user.isEmpty && !password.isEmpty }
    private func connect() {
        guard ready else { return }
        busy = true
        editing = false
        session.configuration = VNCConfiguration(
            videoQualityMode: profile == 2 ? .standard : .adaptive,
            highPerformanceBandwidth: profile == 0 ? .constrained : .full,
            streamResolution: .automatic, enableRemoteAudio: profile == 1,
            targetFrameRate: profile == 2 ? 30 : 60)
        let login = VNCCredentials(host: host.trimmingCharacters(in: .whitespacesAndNewlines), port: 5900, password: password, username: user)
        password = ""
        Task {
            defer { busy = false }
            do { try await session.connect(credentials: login) }
            catch { self.error = error.localizedDescription }
        }
    }
}
