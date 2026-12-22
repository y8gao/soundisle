import SoundIsleCore
import SwiftUI

/// Main-window now-playing page. The player-bar cover toggles between this and
/// `TrackListView`; the sidebar and top bar stay put. Left is the artwork and
/// lyrics actions, right is a synced, auto-scrolling lyric list.
struct NowPlayingLyricsView: View {
    @ObservedObject var model: AppModel
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShowingSourceMenu = false
    @State private var isHoveringBack = false
    @State private var isHoveringSource = false
    @State private var isHoveringCover = false

    private var track: Track? { model.currentTrack }

    private var artworkURL: URL? {
        track.flatMap { model.library.artworkURL(for: $0) }
    }

    private var subtitle: String {
        guard let track else { return L("选择一首歌曲") }
        let parts = [track.artist, track.album].filter { !$0.isEmpty }
        return parts.isEmpty ? " " : parts.joined(separator: " · ")
    }

    private var originLabel: String? {
        switch model.lyricsOrigin {
        case .sidecar: return L("本地歌词")
        case .online: return L("在线歌词")
        case .override: return L("覆盖歌词")
        case .none: return nil
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    header
                    HStack(alignment: .top, spacing: 30) {
                        leftColumn
                            .frame(width: 250)
                        rightColumn
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    // Pin the two scroll columns to the page height. Their
                    // content is tall; letting them keep their ideal height
                    // pushed the header (and the window chrome) out of frame.
                    .frame(height: max(0, proxy.size.height - 42 - 12))
                    .padding(.horizontal, 28)
                    .padding(.bottom, 12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button {
                model.toggleLyricsPage()
            } label: {
                HStack(spacing: 5) {
                    Icons.symbol("chevron.left", size: 10, weight: .semibold)
                    Text(L("返回列表"))
                        .font(.system(size: 11.5, weight: .medium))
                }
                .foregroundColor(theme.accentLight)
                .padding(.horizontal, 11)
                .frame(height: 27)
                .background(isHoveringBack ? theme.raisedFill : Color.clear, in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .themeFocusRing(cornerRadius: 14)
            .onHover { isHoveringBack = $0 }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: isHoveringBack)
            .help(L("返回歌曲列表"))
            .accessibilityLabel(L("返回列表"))

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 22)
        .frame(height: 42)
    }

    // MARK: - Left column

    private var leftColumn: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 6) {
                Button {
                    model.toggleLyricsPage()
                } label: {
                    TrackCoverView(
                        url: artworkURL,
                        size: 210,
                        cornerRadius: 20
                    )
                    .scaleEffect(isHoveringCover && !reduceMotion ? 1.015 : 1)
                }
                .buttonStyle(.plain)
                .themeFocusRing(cornerRadius: 20)
                .onHover { isHoveringCover = $0 }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isHoveringCover)
                .help(L("返回歌曲列表"))
                .accessibilityLabel(L("专辑封面，点击返回歌曲列表"))

                // Every line is exactly one line, so the column never
                // reflows when a track changes. Long names truncate and slide
                // open under the pointer instead of wrapping.
                VStack(spacing: 4) {
                    ScrollingText(
                        text: track?.title ?? L("未在播放"),
                        size: 20,
                        weight: .semibold,
                        color: theme.accentLight,
                        maxWidth: Self.columnWidth
                    )
                    ScrollingText(
                        text: subtitle,
                        size: 11.5,
                        weight: .regular,
                        color: theme.mutedText(0.70),
                        maxWidth: Self.columnWidth
                    )
                }
                .frame(maxWidth: .infinity)
                // The artwork needs air under it; the three text lines stay
                // tight against each other.
                .padding(.top, 14)

                Group {
                    if let originLabel {
                        sourceBadge(originLabel)
                    } else {
                        Color.clear.frame(height: 24)
                    }
                }
                .frame(height: 24)
            }
            .padding(.bottom, 4)
        }
        .frame(width: Self.columnWidth)
    }

    private static let columnWidth: CGFloat = 250

    /// The source badge is also the lyrics menu: it is where the lyrics came
    /// from, so it is where changing them belongs. Clicking it opens the same
    /// panel that a right-click anywhere over the lyrics opens.
    private func sourceBadge(_ origin: String) -> some View {
        Button {
            isShowingSourceMenu.toggle()
        } label: {
            HStack(spacing: 4) {
                Icons.symbol("waveform", size: 9)
                Text(origin)
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(theme.accentLight)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(isHoveringSource ? theme.raisedFill : Color.clear, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .themeFocusRing(cornerRadius: 12)
        .onHover { isHoveringSource = $0 }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: isHoveringSource)
        .fixedSize()
        .popover(isPresented: $isShowingSourceMenu, arrowEdge: .bottom) {
            ThemedMenuPanel(width: 190) { lyricsMenu }
        }
        .help(L("歌词来源与操作"))
        .accessibilityLabel(Lf("歌词来源：%@", origin))
    }

    /// Shared by the source badge and a right-click over the lyrics.
    @ViewBuilder
    private var lyricsMenu: some View {
        ThemedMenuAction(
            symbol: model.lyrics == nil ? "square.and.arrow.down" : "arrow.triangle.2.circlepath",
            title: model.lyrics == nil ? L("导入歌词…") : L("更换歌词…"),
            isEnabled: model.currentTrack != nil,
            onClose: { isShowingSourceMenu = false }
        ) {
            model.promptImportLyrics()
        }
        ThemedMenuAction(
            symbol: "arrow.clockwise",
            title: L("重试匹配"),
            isEnabled: model.currentTrack != nil && !model.isResolvingLyrics,
            onClose: { isShowingSourceMenu = false }
        ) {
            model.retryLyrics()
        }
        if model.hasLyricsOverride {
            ThemedMenuAction(
                symbol: "wand.and.stars",
                title: L("恢复自动匹配"),
                onClose: { isShowingSourceMenu = false }
            ) {
                model.restoreAutomaticLyrics()
            }
        }
    }

    // MARK: - Right column

    @ViewBuilder
    private var rightColumn: some View {
        Group {
            if let lyrics = model.lyrics, !lyrics.lines.isEmpty {
                lyricsList(lyrics)
            } else {
                emptyState
            }
        }
        .themedContextMenu(width: 190) { lyricsMenu }
    }

    private func lyricsList(_ lyrics: Lyrics) -> some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(lyrics.lines.enumerated()), id: \.offset) { index, line in
                        LyricLineRow(
                            text: line.text,
                            isCurrent: isCurrentLine(index, lyrics: lyrics),
                            isSynced: lyrics.isSynced,
                            canSeek: lyrics.isSynced && !line.text.trimmingCharacters(in: .whitespaces).isEmpty,
                            onSeek: { model.seek(to: line.time) }
                        )
                        .id(index)
                    }
                }
                .padding(.vertical, 150)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .onAppear {
                scrollToCurrent(proxy, lyrics: lyrics, animated: false)
            }
            .onChange(of: model.currentLyricLineIndex) { _ in
                scrollToCurrent(proxy, lyrics: lyrics, animated: true)
            }
            .onChange(of: model.currentTrack?.id) { _ in
                scrollToCurrent(proxy, lyrics: lyrics, animated: false)
            }
        }
    }

    private func isCurrentLine(_ index: Int, lyrics: Lyrics) -> Bool {
        guard lyrics.isSynced, !lyrics.lines.isEmpty else { return false }
        let current = min(model.currentLyricLineIndex ?? 0, lyrics.lines.count - 1)
        return current == index
    }

    private func scrollToCurrent(_ proxy: ScrollViewProxy, lyrics: Lyrics, animated: Bool) {
        guard let index = effectiveIndex(lyrics) else { return }
        DispatchQueue.main.async {
            if animated && !reduceMotion {
                withAnimation(.easeInOut(duration: 0.32)) {
                    proxy.scrollTo(index, anchor: .center)
                }
            } else {
                proxy.scrollTo(index, anchor: .center)
            }
        }
    }

    private func effectiveIndex(_ lyrics: Lyrics) -> Int? {
        guard lyrics.isSynced, !lyrics.lines.isEmpty else { return nil }
        return min(model.currentLyricLineIndex ?? 0, lyrics.lines.count - 1)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 0)
            Icons.symbol("text.alignleft", size: 34, weight: .light)
                .foregroundColor(theme.mutedText(0.3))
            Text(model.isResolvingLyrics ? L("正在匹配歌词…") : L("暂无歌词"))
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(theme.text.opacity(0.85))
            Text(model.isResolvingLyrics ? L("正在查找同名歌词与在线来源") : L("可以重试匹配，或导入本地歌词文件"))
                .font(.system(size: 11.5))
                .foregroundColor(theme.mutedText(0.5))

            HStack(spacing: 8) {
                Button {
                    model.retryLyrics()
                } label: {
                    Text(L("重试匹配"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(theme.onAccent)
                        .padding(.horizontal, 13)
                        .frame(height: 28)
                        .background(theme.accent, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .themeFocusRing(cornerRadius: 14)
                .disabled(model.currentTrack == nil || model.isResolvingLyrics)
                .opacity(model.currentTrack == nil || model.isResolvingLyrics ? 0.45 : 1)
                .help(L("重新查找同名歌词或在线匹配"))
                .accessibilityLabel(L("重试匹配"))

                Button {
                    model.promptImportLyrics()
                } label: {
                    Text(L("导入歌词…"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(theme.accentLight)
                        .padding(.horizontal, 13)
                        .frame(height: 28)
                        .background(theme.raisedFill, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .themeFocusRing(cornerRadius: 14)
                .disabled(model.currentTrack == nil)
                .opacity(model.currentTrack == nil ? 0.45 : 1)
                .help(L("选择 .lrc 或 .txt 文件"))
                .accessibilityLabel(L("导入歌词"))
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 12)
    }
}

/// One line of text in the fixed-width info column. Wrapping made the block
/// jump between one and two lines on a track change, and a title that always
/// scrolls is noise on a page you are meant to read, so the line truncates
/// and only slides while the pointer is on it: hovering reveals the rest,
/// leaving with the pointer slides it back.
private struct ScrollingText: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    let maxWidth: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var isHovering = false
    @State private var pending: DispatchWorkItem?

    private var overflow: CGFloat {
        // Measuring the string rather than the laid-out view keeps the
        // decision out of the layout pass: a GeometryReader here would report
        // the full width only after the text had already been placed.
        let font = NSFont.systemFont(
            ofSize: size,
            weight: weight == .semibold ? .semibold : .regular
        )
        let width = ceil((text as NSString).size(withAttributes: [.font: font]).width)
        return max(0, width - maxWidth)
    }

    private var label: Text {
        Text(text)
            .font(.system(size: size, weight: weight))
            .foregroundColor(color)
    }

    var body: some View {
        Group {
            if overflow > 0 && !reduceMotion {
                label
                    .lineLimit(1)
                    .fixedSize()
                    .offset(x: offset)
                    .frame(width: maxWidth, alignment: .leading)
                    .clipped()
            } else {
                label
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(width: maxWidth)
            }
        }
        .onHover(perform: hover)
        .onChange(of: text) { _ in
            pending?.cancel()
            offset = 0
        }
    }

    private func hover(_ hovering: Bool) {
        isHovering = hovering
        pending?.cancel()
        guard overflow > 0, !reduceMotion else { return }
        guard hovering else {
            withAnimation(.easeOut(duration: 0.22)) { offset = 0 }
            return
        }
        // A pointer that is only passing through should not start a slide.
        let work = DispatchWorkItem {
            guard isHovering else { return }
            // Constant-ish speed so a long name does not rush; the ease in and
            // out gives the turnaround at each end a moment of rest.
            let duration = min(6, Double(overflow) / 40 + 0.9)
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                offset = -overflow
            }
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
    }
}

/// One line in the lyrics page. Synced lines are buttons: clicking seeks the
/// player to that line's timestamp, the same gesture users expect from a
/// karaoke player.
private struct LyricLineRow: View {
    let text: String
    let isCurrent: Bool
    let isSynced: Bool
    let canSeek: Bool
    let onSeek: () -> Void

    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovering = false

    var body: some View {
        Button(action: onSeek) {
            HStack(alignment: .center, spacing: 8) {
                label
                // Hovering a synced line shows a play triangle at the trailing
                // edge; the reserved slot keeps the text from shifting.
                playIndicator
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            // A shared minimum height makes every single-line row the same
            // size, so the hover band does not grow or shrink with the type
            // size. Wrapped lines are still allowed to be taller.
            .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(rowBackground)
            )
            .contentShape(Rectangle())
            // Animate only colour and band, never layout: the type size is
            // shared by every line, so moving the highlight cannot reflow the
            // list or make glyphs jump between sizes.
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: isCurrent)
        }
        .buttonStyle(.plain)
        .themeFocusRing(cornerRadius: 7)
        .disabled(!canSeek)
        .onHover { isHovering = $0 }
        .accessibilityLabel(canSeek ? Lf("跳转到这一句：%@", text) : text)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }

    /// The current line is carried by weight and colour alone; a background
    /// band here would add a second, permanent highlight to the list. Only the
    /// transient hover affordance needs a fill.
    private var rowBackground: Color {
        isHovering && canSeek ? theme.accent.opacity(0.07) : .clear
    }

    @ViewBuilder
    private var playIndicator: some View {
        if canSeek {
            Icons.symbol("play.fill", size: 12)
                // Keep the affordance present without out-shouting the
                // lyric colour: it should read as part of the text row.
                .foregroundColor(theme.accent.opacity(isCurrent ? 0.55 : 0.40))
                .frame(width: 16, height: 18)
                .opacity(isHovering ? 1 : 0)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: isHovering)
        } else {
            Color.clear.frame(width: 16, height: 18)
        }
    }

    private var label: some View {
        // One type size for every line: the current row is marked by weight,
        // colour and the accent band instead of growing, which is what made
        // the line change flash and reflow.
        Text(text.isEmpty ? " " : text)
            .font(.system(size: 16, weight: isCurrent ? .semibold : .regular))
            .foregroundColor(theme.accentLight)
            .lineSpacing(3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
