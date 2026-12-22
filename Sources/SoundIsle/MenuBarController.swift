import AppKit
import SoundIsleCore

/// The menu bar music note. The menu is rebuilt every time it opens so the
/// track title and play/pause label are never stale.
@MainActor
final class MenuBarController: NSObject, NSMenuDelegate {
    private let model: AppModel
    private let showMainWindow: () -> Void
    private let showMiniPlayer: () -> Void
    private let menu = NSMenu()
    private let statusItem: NSStatusItem

    init(
        model: AppModel,
        showMainWindow: @escaping () -> Void,
        showMiniPlayer: @escaping () -> Void
    ) {
        self.model = model
        self.showMainWindow = showMainWindow
        self.showMiniPlayer = showMiniPlayer
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        let image = NoteGlyph.templateImage(size: 16)
            ?? NSImage(systemSymbolName: "music.note", accessibilityDescription: L("声屿"))
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.toolTip = L("声屿")

        menu.autoenablesItems = false
        menu.delegate = self
        statusItem.menu = menu
    }

    func menuWillOpen(_ menu: NSMenu) {
        rebuild()
    }

    private func rebuild() {
        menu.removeAllItems()

        let trackItem = NSMenuItem(title: currentTrackTitle, action: nil, keyEquivalent: "")
        trackItem.isEnabled = false
        menu.addItem(trackItem)
        menu.addItem(.separator())

        switch UpdatePresentation.menuBar(for: model.updates.state) {
        case .available(let version):
            addItem(Lf("发现新版本 %@…", version), action: #selector(openSettings))
            menu.addItem(.separator())
        case .downloading:
            addItem(L("取消下载…"), action: #selector(cancelUpdateDownload))
            menu.addItem(.separator())
        case .ready:
            addItem(L("重启以更新…"), action: #selector(restartToUpdate))
            menu.addItem(.separator())
        case nil:
            break
        }

        addItem(model.isPlaying ? L("暂停（空格）") : L("播放（空格）"), action: #selector(togglePlayPause))
        addItem(L("上一首（⌘←）"), action: #selector(previous))
        addItem(L("下一首（⌘→）"), action: #selector(next))
        menu.addItem(.separator())

        // One checkbox per surface: ticked means it is on screen now. The
        // main window and the mini player are exclusive, so at most one of
        // them is ticked; the desktop lyrics can ride along with either.
        // A hidden app (⌘H) counts as nothing on screen even though the
        // window flags still say otherwise.
        let appHidden = NSApp.isHidden
        let mainItem = addItem(L("主窗口"), action: #selector(toggleMainFromMenu))
        mainItem.state = (model.isMainWindowOnScreen && !appHidden) ? .on : .off

        let miniItem = addItem(L("迷你窗口"), action: #selector(toggleMiniFromMenu))
        miniItem.state = (model.isMiniPlayerVisible && !appHidden) ? .on : .off

        let lyricsItem = addItem(L("桌面歌词"), action: #selector(toggleLyrics))
        lyricsItem.state = model.isLyricsVisible ? .on : .off
        menu.addItem(.separator())

        addItem(L("设置…"), action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(.separator())

        addItem(L("退出声屿"), action: #selector(quit), keyEquivalent: "q")
    }

    @discardableResult
    private func addItem(
        _ title: String,
        action: Selector,
        keyEquivalent: String = ""
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
        item.target = self
        menu.addItem(item)
        return item
    }

    private var currentTrackTitle: String {
        guard let track = model.currentTrack else { return L("未在播放") }
        let line = track.artist.isEmpty ? track.title : "\(track.title) — \(track.artist)"
        return track.isMissing ? Lf("%@（文件缺失）", line) : line
    }

    // MARK: - Actions

    @objc private func togglePlayPause() {
        model.togglePlayPause()
    }

    @objc private func previous() {
        model.previous()
    }

    @objc private func next() {
        model.next()
    }

    @objc private func toggleMainFromMenu() {
        if model.isMainWindowOnScreen && !NSApp.isHidden {
            model.hideMainWindow()
        } else {
            showMainWindow()
        }
    }

    @objc private func toggleMiniFromMenu() {
        if model.isMiniPlayerVisible && !NSApp.isHidden {
            model.toggleMiniPlayer()
        } else {
            showMiniPlayer()
        }
    }

    @objc private func toggleLyrics() {
        model.toggleLyricsVisibility()
    }

    /// Settings live in a sheet on the main window, so bring the window back
    /// before presenting them — the menu bar may be the only surface that is
    /// visible (mini player mode).
    @objc private func cancelUpdateDownload() {
        model.updates.cancelDownload()
    }

    @objc private func restartToUpdate() {
        model.updates.restartToApply()
    }

    @objc private func openSettings() {
        showMainWindow()
        DispatchQueue.main.async { [weak self] in
            self?.model.isSettingsPresented = true
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
