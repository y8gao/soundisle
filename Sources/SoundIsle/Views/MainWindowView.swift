import AppKit
import SoundIsleCore
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Main window

struct MainWindowView: View {
    @ObservedObject var model: AppModel
    @Environment(\.colorScheme) private var colorScheme

    @FocusState private var searchFocused: Bool
    @State private var isDropTargeted = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var palette: ThemePalette {
        let settings = model.library.settings
        return ThemePalette.resolve(
            preset: settings.preset,
            mode: settings.mode,
            customAccentHex: settings.customAccentHex,
            systemIsDark: colorScheme == .dark
        )
    }

    var body: some View {
        GeometryReader { geometry in
            let contentHeight = max(0, geometry.size.height - 46 - 84)
            VStack(spacing: 0) {
                topBar
                HStack(alignment: .top, spacing: 0) {
                    SidebarView(model: model)
                        .frame(width: 190)
                    ZStack {
                        if model.showsLyricsPage {
                            NowPlayingLyricsView(model: model)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        } else {
                            TrackListView(model: model)
                                .transition(.opacity)
                        }
                    }
                    // A flexible frame alone is not enough: the lyrics page
                    // reports a smaller ideal height, and the HStack would
                    // centre it with a large top gap. Give it the row height.
                    .frame(maxWidth: .infinity)
                    .frame(height: contentHeight)
                    .clipped()
                }
                .frame(height: contentHeight)
                PlayerBarView(model: model)
                    .frame(height: 84)
            }
        }
        .background {
            ZStack {
                AppBackground()
                if let track = model.currentTrack,
                   let artworkURL = model.library.artworkURL(for: track) {
                    ArtworkBackdrop(url: artworkURL)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
            }
        }
        // Inside the theme so the menu panel is themed, above everything so
        // the list cannot clip it.
        .overlay(ThemedMenuHost())
        .overlay(alignment: .bottom) { noticeOverlay }
        .soundIsleTheme(palette)
        .overlay(dropOverlay)
        .onDrop(of: [UTType.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDrop(providers)
            return true
        }
        .background(WindowConfigurator(model: model))
        .onAppear { model.start() }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: model.appNotice?.id)
        .onChange(of: model.searchFocusRequest) { _ in
            searchFocused = true
        }
        .onChange(of: searchFocused) { focused in
            model.isSearchFocused = focused
        }
        .onChange(of: model.endSearchFocusRequest) { _ in
            searchFocused = false
            NSApp.keyWindow?.makeFirstResponder(nil)
        }
        .onChange(of: model.isSettingsPresented) { presented in
            if !presented {
                searchFocused = false
                NSApp.keyWindow?.makeFirstResponder(nil)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { _ in
            model.savePlaybackState()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            model.savePlaybackState()
        }
        .sheet(isPresented: $model.isSettingsPresented) {
            SettingsView(model: model)
        }
        .sheet(item: $model.tagEditorRequest) { request in
            TagEditorView(model: model, tracks: request.tracks)
        }
        .sheet(item: $model.organizerRequest) { request in
            OrganizerPreviewView(model: model, tracks: request.tracks)
        }
    }

    /// Update results and other app-level messages. Rendered at the window
    /// root so it shows on the lyrics page too — the list's own banner is
    /// page-scoped and an update check is not.
    @ViewBuilder
    private var noticeOverlay: some View {
        if let notice = model.appNotice {
            AppNoticeView(notice: notice) { model.dismissNotice() }
                .padding(.horizontal, 24)
                .padding(.bottom, 84 + 12)
                .transition(
                    reduceMotion
                        ? .opacity
                        : .move(edge: .bottom).combined(with: .opacity)
                )
        }
    }

    private var topBar: some View {
        ZStack {
            WindowDragArea()
            HStack(spacing: 12) {
                HStack(spacing: 7) {
                    NoteIcon(size: 17, color: palette.accentLight)
                    Text(L("声屿"))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(palette.accentLight)
                }

                Spacer(minLength: 12)

                HStack(spacing: 6) {
                    Icons.search
                        .foregroundColor(palette.mutedText(0.45))
                    TextField(L("搜索歌曲、歌手、专辑"), text: $model.searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundColor(palette.text)
                        .focused($searchFocused)
                        .accessibilityLabel(L("搜索歌曲、歌手、专辑"))
                }
                .padding(.horizontal, 9)
                .frame(minWidth: 160, maxWidth: 220, minHeight: 26, maxHeight: 26)
                .background(palette.raisedFill, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.5)
                )

                UpdatePillView(model: model)

                Button {
                    model.isSettingsPresented = true
                } label: {
                    Icons.settings
                        .foregroundColor(palette.text.opacity(0.7))
                        .frame(width: 26, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .themeFocusRing(cornerRadius: 8)
                .help(L("设置"))
                .accessibilityLabel(L("设置"))
            }
        }
        // The title bar sits above the content, so the brand aligns with the
        // sidebar's content inset (10 outer + 9 inner) instead of leaving a
        // traffic-light-sized gap on the left.
        .padding(.leading, 19)
        .padding(.trailing, 16)
        .frame(height: 46)
    }

    @ViewBuilder
    private var dropOverlay: some View {
        if isDropTargeted {
            ZStack {
                palette.playerTint.opacity(0.55).ignoresSafeArea()
                VStack(spacing: 10) {
                    Icons.dropImport
                        .foregroundColor(palette.accent)
                    Text(L("松开以导入"))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(palette.text)
                    Text(L("文件夹会递归扫描，单个文件会导入所在文件夹"))
                        .font(.system(size: 11))
                        .foregroundColor(palette.mutedText(0.55))
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 24)
                .glassPanel(cornerRadius: 16)
            }
            .allowsHitTesting(false)
        }
    }

    private func handleDrop(_ providers: [NSItemProvider]) {
        Task { @MainActor in
            var urls: [URL] = []
            for provider in providers {
                if let url = await provider.fileURLValue() {
                    urls.append(url)
                }
            }
            model.importFolders(urls)
        }
    }
}

extension NSItemProvider {
    /// Track rows drag their track ID as plain text; sidebar playlists and
    /// playlist rows accept it.
    func textValue() async -> String? {
        await withCheckedContinuation { continuation in
            loadItem(forTypeIdentifier: UTType.utf8PlainText.identifier, options: nil) { item, _ in
                if let data = item as? Data,
                   let text = String(data: data, encoding: .utf8) {
                    continuation.resume(returning: text)
                } else if let text = item as? String {
                    continuation.resume(returning: text)
                } else if let text = item as? NSString {
                    continuation.resume(returning: text as String)
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    func fileURLValue() async -> URL? {
        await withCheckedContinuation { continuation in
            loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil) {
                    continuation.resume(returning: url)
                } else if let url = item as? URL {
                    continuation.resume(returning: url)
                } else if let url = item as? NSURL {
                    continuation.resume(returning: url as URL)
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
}

// MARK: - Window dragging

/// The frameless window is dragged from the top bar only, so track rows stay
/// free to begin playlist drag sessions. The mini player reuses it too.
struct WindowDragArea: NSViewRepresentable {
    final class DragView: NSView {
        override var mouseDownCanMoveWindow: Bool { true }

        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }

    func makeNSView(context: Context) -> NSView { DragView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

// MARK: - Window configuration

/// Sets the 900x600 launch size, hides the title text, makes the top bar
/// draggable, and parks the window instead of destroying it when the user
/// closes it while "关闭后继续运行" is on.
private struct WindowConfigurator: NSViewRepresentable {
    let model: AppModel

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    final class Coordinator: NSObject, NSWindowDelegate {
        let model: AppModel
        weak var originalDelegate: NSWindowDelegate?

        init(model: AppModel) {
            self.model = model
        }

        func windowShouldClose(_ sender: NSWindow) -> Bool {
            guard model.library.settings.keepRunningOnClose else { return true }
            sender.orderOut(nil)
            model.setMainWindowVisible(false)
            return false
        }

        /// Keep SwiftUI's own window delegate working for every other
        /// callback by forwarding what this coordinator does not implement.
        override func responds(to aSelector: Selector!) -> Bool {
            super.responds(to: aSelector) || (originalDelegate?.responds(to: aSelector) ?? false)
        }

        override func forwardingTarget(for aSelector: Selector!) -> Any? {
            if let originalDelegate, originalDelegate.responds(to: aSelector) {
                return originalDelegate
            }
            return super.forwardingTarget(for: aSelector)
        }
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let coordinator = context.coordinator
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            // Rows must be able to start drag sessions; whole-window background
            // dragging swallowed those gestures. The top bar carries its own
            // drag area instead.
            window.isMovableByWindowBackground = false
            // Clear so `AppBackground`'s under-window material shows the
            // desktop through the glass. Text contrast comes from its tint.
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = true
            window.minSize = NSSize(width: 900, height: 600)
            window.setContentSize(NSSize(width: 900, height: 600))
            window.center()
            // Keep the search field from grabbing first responder at launch;
            // space and arrow keys belong to playback until search is clicked.
            window.initialFirstResponder = nil
            window.makeFirstResponder(nil)
            coordinator.originalDelegate = window.delegate
            window.delegate = coordinator
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

// MARK: - Artwork backdrop

/// The main window's full-window backdrop: the current cover, cropped to fill
/// the window (never stretched), blurred into a colour field, with the theme
/// gradient and accent glow over it so text and chrome keep their contrast.
/// It runs on the list page and the lyrics page alike. The theme gradient
/// stays underneath, so a track without artwork or a still-loading image falls
/// back to the normal background.
struct ArtworkBackdrop: View {
    @Environment(\.theme) private var theme
    let url: URL
    /// Blur radius in the cached thumbnail's pixels. The full window uses 20
    /// and the mini capsule uses 8; the thumbnail is upscaled, so the display
    /// blur stays soft without touching a full-resolution image.
    var blurRadius: CGFloat = 20
    var overscan: CGFloat = 1.18
    /// Downsampled, pre-blurred cover plus its average colour. Until it is
    /// ready the cover stays hidden so a bright cover can never flash over
    /// light text without its contrast veil.
    @State private var resource: ArtworkBackdropResource?

    var body: some View {
        let coverOpacity = 0.80
        ZStack {
            if let resource {
                Image(decorative: resource.image, scale: 1)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .scaleEffect(overscan)
                    .opacity(coverOpacity)

                if let base = theme.backgroundMiddle.themeRGB,
                   let veil = theme.backgroundTop.themeRGB {
                    let alpha = ArtworkBackdropContrast.scrimAlpha(
                        cover: resource.average,
                        base: base,
                        veil: veil,
                        coverOpacity: coverOpacity,
                        isDark: theme.isDark
                    )
                    theme.backgroundTop.opacity(alpha)
                }
            }

            LinearGradient(
                colors: [
                    theme.backgroundTop.opacity(theme.isDark ? 0.10 : 0.12),
                    theme.backgroundMiddle.opacity(theme.isDark ? 0.06 : 0.08),
                    theme.backgroundBottom.opacity(theme.isDark ? 0.12 : 0.14),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [theme.accent.opacity(theme.isDark ? 0.12 : 0.08), .clear],
                center: UnitPoint(x: 0.2, y: 0.1),
                startRadius: 0,
                endRadius: 420
            )
        }
        .task(id: "\(url.path)|\(blurRadius)") {
            resource = nil
            let loaded = await Task.detached(priority: .utility) {
                ArtworkCache.shared.backdrop(url: url, blurRadius: Double(blurRadius))
            }.value
            guard !Task.isCancelled else { return }
            resource = loaded
        }
        .allowsHitTesting(false)
    }
}

