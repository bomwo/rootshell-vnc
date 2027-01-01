# Mini Remote

아이폰으로 맥을 원격 조작할 때 손가락이 화면을 가리고, 한글을 입력하면 맥에서 글자가 보일 때까지 기다려야 했습니다. 그래서 [rootshellVNC](https://github.com/kitknox/rootshell-vnc)의 iOS 예제에 **화면 아래 전용 트랙패드**와 **아이폰에서 먼저 입력하는 한글·영문 입력창**을 추가했습니다.

[설치 및 사용법](시작하기.md) · [변경 코드 보기](https://github.com/bomwo/rootshell-vnc/commit/b2b857d) · [원본 문서](#rootshellvnc)

## 앱 화면

| ① 연결 설정 | ② 트랙패드 조작 | ③ 빠른 입력 |
| :---: | :---: | :---: |
| [![접속 정보와 전송 모드 선택](docs/screenshots/login.png)](docs/screenshots/login.png) | [![전용 트랙패드와 단축키](docs/screenshots/pad.png)](docs/screenshots/pad.png) | [![한글·영문 빠른 입력창](docs/screenshots/entry.png)](docs/screenshots/entry.png) |

iPhone 17 시뮬레이터에서 Mini Remote를 실행해 캡처했습니다. 개인 접속 정보는 비워 두었고, 원격 화면에는 로컬 테스트 서버가 전송한 예시 터미널을 표시했습니다. 이미지를 누르면 크게 볼 수 있습니다.

## 원본과 달라진 점

[원본 iOS 예제와 라이브러리의 기준 커밋](https://github.com/kitknox/rootshell-vnc/tree/cc051825c4b5bb104ac4f135c6c7525cc8121a7f)과 비교했습니다.

| 기능 | 원본 rootshellVNC | Mini Remote |
| --- | --- | --- |
| 마우스 조작 | 원격 화면 위에서 직접 터치 또는 트랙패드 모드 사용 | 화면 아래에 전용 패드와 좌클릭·우클릭 버튼 추가. 가로로 돌리면 패드가 숨겨집니다. |
| 이동 방향 | 트랙패드에서 손가락을 움직인 방향으로 커서 이동 | 한 손가락 커서와 두 손가락 스크롤의 방향을 각각 반전하고 설정을 저장합니다. |
| 글자 입력 | 키보드 입력과 클립보드 전송 지원 | 아이폰에서 글을 보며 작성하고, 잠시 멈추면 자동으로 보내거나 문장을 완성한 뒤 직접 보냅니다. |
| 단축키 | 메뉴에서 명령 선택 | 하단에 앱 전환, Spotlight, Esc, Tab, 복사·붙여넣기, 실행 취소 등을 배치했습니다. |
| 확대 | 전체 화면 맞춤과 제스처 확대 지원 | 처음 표시할 때 앱 화면 폭이 550pt 미만이고 맥 화면이 가로형이면 1.75배로 확대합니다. |
| 접속 설정 | 범용 VNC 접속 폼과 화질 옵션 | 맥 주소와 계정을 미리 채울 수 있는 로그인 화면과 전송 모드 3가지를 제공합니다. |

### 빠른 입력 사용법

1. 맥 화면에서 글을 입력할 곳을 클릭하고 아이폰 하단의 **키보드 아이콘**을 누릅니다.
2. 아이폰 입력창에 한글이나 영어를 입력합니다. 문장 끝에서 **0.45초** 동안 입력을 멈추면 완성된 글을 맥에 붙여넣습니다. 한글 조합 중이거나 문장 중간을 편집 중이면 자동 전송을 보류합니다.
3. 바로 확정하려면 **보내기**를 누릅니다. 전송 중에도 다음 글을 쓸 수 있습니다. 문장 전체를 검토한 뒤 보내려면 하단 **한글** 버튼으로 수동 입력창을 여세요.

> [!IMPORTANT]
> 두 입력창 모두 맥 클립보드 내용을 덮어씁니다. 암호나 민감한 정보는 입력하지 마세요. 빠른 입력은 아이폰에서 즉시 글을 확인할 수 있게 해 주며, 맥 화면에 반영되는 시간은 네트워크 상태에 따라 달라집니다.

### 조작 기본값

| 설정 | 원본 | Mini Remote |
| --- | --- | --- |
| 포인터 모드 | 직접 터치 | 트랙패드 |
| 확대 화면 이동 | 포인터가 가장자리에 닿으면 이동 | 포인터를 계속 따라 이동 |
| 커서 높이 | 17pt | 24pt |
| 포인터 속도 계수 | 1.0 | 1.15 |

**☰ → 트랙패드 방향**에서 커서 반전과 스크롤 반전을 따로 바꿀 수 있습니다. 처음에는 커서 반전만 켜져 있습니다.

### 전송 모드

원본의 영상 전송 옵션을 세 가지로 묶었습니다. 프레임 수는 설정한 목표값입니다.

| 모드 | 전송 설정 | 목표 | 원격 소리 |
| --- | --- | --- | --- |
| 모바일 (기본) | 고성능 모드, 대역폭 절약 | 60fps | 끔 |
| 고화질 | 고성능 모드, 전체 대역폭 | 60fps | 켬 |
| 안정 연결 | 표준 모드, TCP 및 자동 해상도 | 30fps | 끔 |

VNC 인증, 영상 전송, 렌더링은 원본 구현을 사용합니다. Tailscale은 별도 앱에서 연결한 뒤 Mini Remote에 맥의 주소를 입력합니다. 개인 접속 정보와 서명 설정은 [로컬 설정 안내](시작하기.md#로컬-설정)에 따라 Git에서 제외할 수 있습니다.

---

# rootshellVNC

`rootshellVNC` is a native Swift VNC client for Apple platforms. It combines an
RFB protocol implementation, secure transports, Apple Screen Sharing support,
hardware-accelerated rendering, and a reusable SwiftUI remote-desktop UI.

This is the VNC package used by [rootshell](https://github.com/kitknox/rootshell),
the terminal app for iPhone, iPad, visionOS, and macOS. rootshell embeds this
package to provide remote graphical desktop access alongside its terminal and
SSH workflows. The rootshell repository remains the place for app-level
information and support; this repository contains the VNC implementation and a
small standalone viewer used to develop it.

## Features

### VNC and RFB

- RFB 3.3, 3.7, and 3.8 protocol negotiation, plus Apple's RFB extensions
- Raw, CopyRect, Zlib, ZRLE, Tight, Apple Adaptive DCT, and Apple HEVC display
  paths, selected according to the configured quality mode and server support
- Standard cursor, desktop-size, and extended-desktop-size extensions
- Extended clipboard with UTF-8 text, RTF, HTML, and images, falling back to
  plain text on servers without it
- Configurable pixel format, encoding preference, and frame-request rate
- One display, combined physical displays, or two client-sized virtual displays
  on capable Apple servers

### Apple Screen Sharing

- High Performance mode with low-latency HEVC video over UDP
- Standard adaptive and lossless Full Quality modes over TCP
- Remote system audio with synchronized audio/video playback
- Match Client sizing and live display reconfiguration
- Apple precise scrolling and native gesture events, with portable RFB fallbacks
- Shared and manual clipboard transfers that keep images and rich text
- Drag-and-drop file transfer with progress and cancel: files dropped on the
  screen copy into the Mac folder they land on, and files dragged to the
  download target on the Mac's screen are saved on the device
- Remote curtain control and Apple login-window detection with an explicit
  user-confirmed password-send flow

### Security and transport

- Classic VNC authentication
- Apple Remote Desktop authentication, including Apple DH and Mac/SRP flows
- VeNCrypt 0.2 with X.509 TLS and host-supplied certificate validation for
  trust-on-first-use policies
- Configurable security policy, including an encryption-required mode
- Direct TCP connections or a host-provided `RFBConnection`, allowing the
  package to run through an SSH direct-tcpip channel, tssh tunnel, or another
  application-owned transport
- Encrypted Apple control and media channels, including SRTP/SRTCP support
- Encrypted keyboard and pointer input to Macs in Standard and High
  Performance sessions

### Native client experience

- `VNCSession`, an observable high-level API for connection lifecycle, display
  state, input, clipboard, resizing, reconnection, and statistics
- Reusable `ConnectionView` and `RemoteDesktopView` SwiftUI components
- `RemoteScreenView`, which gives another protocol's video the same input,
  zoom, and HUD as `RemoteDesktopView`, with optional physical-key forwarding
- Touch, mouse, trackpad, and Apple Pencil input for pointer movement, left,
  middle, and right clicks and drags, scrolling, hover, and multi-finger gestures
  (`RemoteTouchGestureConfiguration` sets the hold delay and swipe mappings)
- Software and hardware keyboard capture with host-reserved shortcut routing
- Zooming, panning, viewport controls, fullscreen integration, and keyboard-aware
  layout
- Automatic reconnection with bounded exponential backoff and jitter
- Protocol tracing, structured debug logging, connection diagnostics, and live
  session statistics

## Package structure

The Swift package manifest, sources, and tests live at the repository root.

| Product | Responsibility |
| --- | --- |
| `rootshellVNC` | Public session API, SwiftUI views, input, clipboard, and diagnostics |
| `RFBProtocol` | RFB types, messages, state machine, and framebuffer encoding decoders |
| `RFBTransport` | TCP/UDP I/O, authentication, encryption, tunneling hooks, and Apple media negotiation |
| `RFBRendering` | Framebuffer composition, cursor rendering, VideoToolbox HEVC decoding, and remote audio |

[`Examples/rootshell-vnc`](Examples/rootshell-vnc) contains a lightweight
standalone viewer and integration harness. Its Xcode project uses the repository
root as a local package, so changes to the library are immediately available to
the viewer.

## Requirements

- Swift 6
- iOS 18 or later for the package
- macOS 15 or later for the package

The standalone viewer currently has an iOS and iPadOS 26.2 deployment target
and also supports Mac Catalyst. It therefore requires an Xcode installation
with the corresponding platform SDK, even though the reusable package supports
the older OS versions above.

The package uses system frameworks including SwiftUI, Network, VideoToolbox,
Core Media, and AVFoundation. Its external Swift dependencies are BigInt,
SwiftNIO, SwiftNIO SSL, and SwiftNIO Transport Services.

## Add the package to an app

In Xcode, choose **File → Add Package Dependencies** and enter:

```text
https://github.com/kitknox/rootshell-vnc.git
```

Add the `rootshellVNC` product to the application target. The DCT decoder uses
normal Debug and Release build settings starting in `0.1.3`, so that version and
later support semantic-version requirements. Tags through `0.1.2` still contain
the old unsafe build flags.

```swift
dependencies: [
    .package(
        url: "https://github.com/kitknox/rootshell-vnc.git",
        from: "0.1.3"
    ),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "rootshellVNC", package: "rootshell-vnc"),
        ]
    ),
]
```

For local development, clone the repository and add its root as a local Swift
package in Xcode:

1. Choose **File → Add Package Dependencies**.
2. Choose **Add Local…**.
3. Select the `rootshell-vnc` repository root.
4. Add the `rootshellVNC` product to the application target.

A neighboring Swift package can use the same checkout by path:

```swift
dependencies: [
    .package(path: "../rootshell-vnc"),
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [
            .product(name: "rootshellVNC", package: "rootshell-vnc"),
        ]
    ),
]
```

## Quick start

For a complete connection form and remote-desktop flow, create a session and
pass it to `ConnectionView`:

```swift
import SwiftUI
import rootshellVNC

@MainActor
struct VNCClientView: View {
    @State private var session = VNCSession()

    var body: some View {
        ConnectionView(session: session)
    }
}
```

For an app-owned connection flow, configure and connect the session directly,
then present `RemoteDesktopView`:

```swift
var configuration = VNCConfiguration(
    videoQualityMode: .adaptive,
    displaySizingMode: .matchClient
)
configuration.securityPolicy = .automatic

let session = VNCSession(configuration: configuration)

try await session.connect(
    credentials: VNCCredentials(
        host: "mac.example.com",
        password: "password",
        username: "username"
    )
)
```

```swift
RemoteDesktopView(session: session)
```

Use `.standard` for a reliable compressed TCP path on constrained, tunneled, or
UDP-hostile networks, and `.fullQuality` for lossless framebuffer updates on a
fast network. High Performance `.adaptive` mode requires direct UDP reachability
and is automatically unavailable when a custom transport provider is installed.

### Require Mac Authentication with SRP

To require type 33 with SRP, set both options before creating the session and
provide the Mac account's short name as `username`.

```swift
configuration.securityPolicy = .macAuthentication
configuration.requiresSRPForMacAuthentication = true
```

The policy selects type 33. The flag disables plain login within type 33, so a
refused proof ends the connection attempt. With `.automatic`, the flag alone
still allows other security types. Leave the diagnostic override
`ROOTSHELL_VNC_SECURITY_TYPE` unset when testing this policy.

## Developing

Open `Examples/rootshell-vnc/rootshell-vnc.xcodeproj` to run the standalone
viewer, or build and test the package from the repository root:

```sh
swift test
```

Both rendering targets use the normal configuration defaults, without unsafe
optimization flags. The Adaptive DCT decoder borrows buffers once per rectangle,
reuses coefficient storage, and uses DC and constant-chroma kernel shortcuts.
Release builds are still faster than unoptimized Debug builds.

Run the deterministic offline Retina workloads in both configurations:

```sh
VNC_DCT_BENCHMARK=1 swift test --filter AppleDCTPerformanceTests
VNC_DCT_BENCHMARK=1 swift test -c release --filter AppleDCTPerformanceTests
```

The benchmark reports median decode time after warm-up, excluding stream
construction. `draw=false` suppresses DCT pixel generation; the existing
solid/palette/copy commands still render. Pixel fixtures, truncated streams,
cache wraparound, resize, and quantization changes run without the environment
flag. Kernel golden checks exercise native and portable scalar implementations
at both `-O0` and `-O3`, including extreme coefficients:

```sh
Tools/Diagnostics/check_apple_dct_kernel.sh --sanitize
swift test --sanitize=address --filter 'AppleDCTPerformanceTests|AppleAdaptiveDCTDecoderTests'
```

The test suites cover protocol parsing and state transitions, authentication and
crypto, TCP/UDP transport behavior, Apple media negotiation and resiliency,
frame ordering and decoding, clipboard synchronization, viewport behavior, and
reconnection.

### Standard-mode network benchmark

The opt-in live benchmark runs Standard adaptive DCT through a deterministic,
unprivileged loopback conditioner. It covers baseline, good WAN, typical WAN,
and adverse WAN profiles while reporting update cadence, bandwidth, decoder
time, DCT base/refinement mix, and simulated recovery events. Packet loss is
modeled as a TCP head-of-line retransmission stall, so the conditioner never
discards or corrupts bytes in the RFB stream.

Every transport run also evaluates 0, 8, 16, 25, 33, and 50 ms presentation
holds against the same DCT event stream. The `TRADEOFF` records report the
client delay, fully refined frame rate, and refined rectangle-area percentage
for each candidate.

```sh
export VNC_TEST_HOST=192.0.2.10
export VNC_TEST_USERNAME=test-user
export VNC_TEST_PASSWORD='test-password'
Tools/Diagnostics/run_standard_network_matrix.sh
```

Set `VNC_NETWORK_SCENARIOS=baseline,typical-wan` to select profiles,
`VNC_PROBE_SECONDS=20` for longer samples, or `VNC_NETWORK_MATRIX_OUT` to choose
the result directory. Each profile also measures the app-level image publication
cadence; set `VNC_PROBE_INCLUDE_PRESENTATION=0` for a transport-only run. The
`VNC_PROBE_PRESENTATION_HOLDS=8,16,25` setting runs app-level A/B samples for
multiple holds; use `default` in that list to exercise the production policy
without an override. `VNC_PROBE_INCLUDE_TRANSPORT=0` skips the transport probe
when only app-level presentation comparisons are needed. The script keeps
credentials in the environment and does not write them to source or result
files.

## Related project

- [rootshell](https://github.com/kitknox/rootshell) — the free,
  Metal-accelerated terminal app that uses this package
- [rootshell.com](https://www.rootshell.com) — downloads, screenshots, release
  notes, and documentation for the rootshell app

## Cursor artwork

Remote cursor images come from the connected server. The client preserves their
shapes and hotspots; it does not bundle extracted macOS cursor artwork. An original
vector arrow is the fallback before a trackpad session receives its first cursor.

The original arrow and text-caret paths live in
`Sources/rootshellVNC/Views/TrackpadCursorArtwork.swift` and are covered by the
repository's MIT license. The app renders the vectors at the display's pixel density.

## License

rootshellVNC is available under the [MIT License](LICENSE).
