#if os(iOS) && !targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

enum MiniEntryPolicy {
    static func ready(_ text: String, marked: Bool, atEnd: Bool,
                      busy: Bool, active: Bool) -> Bool {
        active && !busy && !marked && atEnd && !text.isEmpty
    }
}

@MainActor
private final class LiveBuffer: NSObject, ObservableObject, UITextViewDelegate {
    weak var field: UITextView?
    @Published var pending = false
    @Published var sending = false
    @Published var status = "0.45초 멈추면 맥에 붙여넣기"
    @Published var paused = false
    private var timer: Task<Void, Never>?
    private var transfer: Task<Void, Never>?
    private var active = true
    private var session: VNCSession?
    private var keys: KeyboardInputHandler?
    private var unsent = ""

    func attach(_ session: VNCSession, _ keys: KeyboardInputHandler) {
        self.session = session
        self.keys = keys
    }

    func textViewDidChange(_ textView: UITextView) {
        pending = !textView.text.isEmpty || !unsent.isEmpty
        schedule()
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        schedule()
    }

    private func schedule() {
        timer?.cancel()
        guard !sending, active, !paused else { return }
        timer = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(450)) } catch { return }
            self?.flush()
        }
    }

    func flush(manual: Bool = false) {
        guard let field, let session, let keys, active, !sending,
              UIApplication.shared.applicationState == .active else { return }
        timer?.cancel()
        if manual {
            field.unmarkText()
            timer?.cancel()
            paused = false
        }
        let value = field.text ?? ""
        guard MiniEntryPolicy.ready(unsent + value, marked: field.markedTextRange != nil,
            atEnd: manual || field.selectedRange == NSRange(location: value.utf16.count, length: 0),
            busy: sending, active: active && !paused) else {
            if field.markedTextRange != nil { status = "조합 중 · 보내기로 확정" }
            return
        }
        sending = true
        let chunk = unsent + value
        unsent = ""
        field.text = ""
        pending = false
        status = "전송 중…"
        transfer = Task { [weak self] in
            let uploaded = await session.sendMiniDraft(chunk)
            guard let self else { return }
            if uploaded && !Task.isCancelled && self.active &&
                UIApplication.shared.applicationState == .active {
                keys.handleMenuShortcut(.paste)
                self.status = "붙여넣기 요청 완료"
                try? await Task.sleep(for: .milliseconds(100))
            } else {
                self.unsent = chunk
                self.paused = true
                self.pending = true
                self.status = "전송 중지 · 보내기로 다시 시도"
            }
            self.sending = false
            if self.pending { self.schedule() }
        }
    }

    func suspend() {
        active = false
        timer?.cancel()
        transfer?.cancel()
        paused = true
        status = "자동 전송 중지 · 보내기로 재개"
    }
    func resume() { active = true }
}

private struct LocalTypingView: UIViewRepresentable {
    let buffer: LiveBuffer
    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.font = .preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        view.autocorrectionType = .no
        view.autocapitalizationType = .none
        view.smartQuotesType = .no
        view.smartDashesType = .no
        view.smartInsertDeleteType = .no
        view.spellCheckingType = .no
        view.accessibilityLabel = "맥에 보낼 글"
        view.delegate = buffer
        buffer.field = view
        DispatchQueue.main.async { view.becomeFirstResponder() }
        return view
    }
    func updateUIView(_ view: UITextView, context: Context) {}
}

struct MiniLiveEntry: View {
    let session: VNCSession
    let keys: KeyboardInputHandler
    @StateObject private var buffer = LiveBuffer()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @State private var confirm = false
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Button("닫기") {
                    if buffer.pending { buffer.suspend(); confirm = true }
                    else { dismiss() }
                }.disabled(buffer.sending)
                Spacer()
                Text(buffer.status).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Spacer()
                Button("보내기") { buffer.flush(manual: true) }
                    .disabled(buffer.sending || (!buffer.pending && !buffer.paused))
            }.frame(minHeight: 36)
            LocalTypingView(buffer: buffer)
            HStack {
                Text("맥 클립보드 사용 · 암호 입력 금지").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Button("⌫") { keys.handleMenuShortcut(.backspace) }.accessibilityLabel("맥에서 지우기")
                Button("Enter") { keys.handleMenuShortcut(.enter) }
            }.buttonStyle(.bordered).disabled(buffer.pending || buffer.sending)
        }.padding(14)
        .onAppear { buffer.attach(session, keys) }
        .onDisappear { buffer.suspend() }
        .onChange(of: phase) { _, next in
            if next == .active { buffer.resume() } else { buffer.suspend() }
        }
        .confirmationDialog("보내지 않은 글을 버릴까요?", isPresented: $confirm) {
            Button("버리고 닫기", role: .destructive) { dismiss() }
            Button("계속 작성", role: .cancel) { buffer.resume() }
        }
    }
}
#endif
