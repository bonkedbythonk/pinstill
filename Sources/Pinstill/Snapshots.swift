import AppKit
import PinstillCore
import SwiftUI

/// `Pinstill --snapshot <dir>` renders every screen with made-up demo data to PNGs
/// (README screenshots, visual checks) and quits. Touches no real account or files.
@MainActor
enum Snapshots {
    static func render(to folder: URL) async {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let samples = makeSampleWallpapers()

        for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            let model = demoModel(wallpapers: samples)
            await snap(MenuView().environment(model), appearance: appearance, to: folder.appending(path: "menu-\(name).png"))
        }

        let pinned = demoModel(wallpapers: samples)
        pinned.pinnedWallpaper = samples[1].url
        pinned.loadDemoStuckDesktops(1)
        await snap(MenuView().environment(pinned), appearance: .darkAqua, to: folder.appending(path: "menu-pinned.png"))

        let empty = demoModel(wallpapers: [])
        empty.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: [],
                       skipped: empty.leftOutPins, activity: .idle, lastResult: "0 added · 1 skipped")
        await snap(MenuView().environment(empty), appearance: .darkAqua, to: folder.appending(path: "menu-empty-skipped.png"))

        let outgrown = demoModel(wallpapers: samples)
        outgrown.loadDemoRenderedTarget(PixelSize(width: outgrown.target.width / 2, height: outgrown.target.height / 2))
        await snap(MenuView().environment(outgrown), appearance: .darkAqua, to: folder.appending(path: "menu-bigger-display.png"))

        let pinstillMode = demoModel(wallpapers: samples)
        pinstillMode.rotationMode = .pinstill
        await snap(SettingsView(tab: .rotation).environment(pinstillMode), appearance: .darkAqua,
                   to: folder.appending(path: "settings-rotation-pinstill.png"))

        let editing = demoModel(wallpapers: samples)
        await snap(CropEditorView(record: samples[0].record!, boardID: nil, originalURL: samples[0].url).environment(editing),
                   appearance: .darkAqua, to: folder.appending(path: "crop-editor.png"))

        let several = demoModel(wallpapers: samples)
        several.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: samples,
                         skipped: [], activity: .idle, lastResult: "Wallpapers: 2 added · Anime scenery: 1 added",
                         extraBoards: [demoBoards[1]])
        await snap(MenuView().environment(several), appearance: .darkAqua, to: folder.appending(path: "menu-two-boards.png"))
        let shownOne = demoModel(wallpapers: samples)
        shownOne.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: samples,
                          skipped: [], activity: .idle, lastResult: "Up to date", extraBoards: [demoBoards[1]])
        shownOne.shownBoardID = demoBoards[1].id
        await snap(MenuView().environment(shownOne), appearance: .darkAqua, to: folder.appending(path: "menu-one-board-shown.png"))
        await snap(SettingsView(tab: .pinterest).environment(several), appearance: .darkAqua,
                   to: folder.appending(path: "settings-pinterest-two-boards.png"))

        let busy = demoModel(wallpapers: samples)
        busy.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: samples,
                      skipped: [], activity: .processing(done: 1, total: 3), lastResult: nil)
        await snap(MenuView().environment(busy), appearance: .darkAqua, to: folder.appending(path: "menu-syncing.png"))

        let fresh = AppModel(defaults: UserDefaults(suiteName: "pinstill-snapshot-\(UUID())")!,
                             libraryFile: FileManager.default.temporaryDirectory.appending(path: "pinstill-demo-\(UUID()).json"),
                             demo: true)
        await snap(MenuView().environment(fresh), appearance: .darkAqua, to: folder.appending(path: "menu-welcome.png"))

        for (name, scheme) in [("light", ColorScheme.light), ("dark", .dark)] {
            draw(BeforeAfter(wallpaperSize: "3024×1964").padding(20), scheme: scheme, scale: 2,
                 to: folder.appending(path: "hero-\(name).png"))
        }
        draw(SocialCard(), to: folder.appending(path: "social.png"))

        for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            for step in [SetupView.Step.welcome, .board, .done] {
                let model = demoModel(wallpapers: samples)
                await snap(SetupView(onFinish: {}, step: step).environment(model), appearance: appearance,
                           to: folder.appending(path: "setup-\(step)-\(name).png"))
            }
        }
        let importing = demoModel(wallpapers: [])
        importing.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: Array(samples.prefix(2)),
                           skipped: [], activity: .processing(done: 2, total: 24), lastResult: nil)
        await snap(SetupView(onFinish: {}, step: .done).environment(importing), appearance: .darkAqua,
                   to: folder.appending(path: "setup-done-importing.png"))
        let nothing = demoModel(wallpapers: [])
        nothing.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: [],
                         skipped: [], activity: .idle, lastResult: nil)
        await snap(SetupView(onFinish: {}, step: .done).environment(nothing), appearance: .darkAqua,
                   to: folder.appending(path: "setup-done-empty.png"))

        for (name, state) in [("missing", AppModel.UpscaylInstall.idle), ("downloading", .downloading(0.42)),
                              ("failed", .failed("The download didn't finish. Check your connection and try again."))] {
            let model = demoModel(wallpapers: samples)
            model.loadDemoUpscaylMissing(state)
            await snap(SetupView(onFinish: {}, step: .done).environment(model), appearance: .darkAqua,
                       to: folder.appending(path: "setup-upscayl-\(name).png"))
        }

        for tab in [SettingsView.Tab.general, .rotation, .pinterest, .upscaling, .about] {
            let model = demoModel(wallpapers: samples)
            await snap(SettingsView(tab: tab).environment(model), appearance: .darkAqua,
                       to: folder.appending(path: "settings-\(tab).png"))
        }
        print("snapshots written to \(folder.path(percentEncoded: false))")
    }

    static let demoBoards = [
        Board(id: "1", name: "Wallpapers", privacy: "secret", path: "/you/wallpapers/", pinCount: 24),
        Board(id: "2", name: "Anime scenery", privacy: "secret", path: "/you/anime-scenery/", pinCount: 58),
        Board(id: "3", name: "Travel", privacy: "public", path: "/you/travel/", pinCount: 12),
    ]

    private static func demoModel(wallpapers: [Wallpaper]) -> AppModel {
        let model = AppModel(defaults: UserDefaults(suiteName: "pinstill-snapshot-\(UUID())")!,
                             libraryFile: FileManager.default.temporaryDirectory.appending(path: "pinstill-demo-\(UUID()).json"),
                             demo: true)
        model.hasCompletedSetup = true
        model.outputFolder = URL(filePath: NSHomeDirectory()).appending(path: "Pictures/Pinstill")
        let skipped = [PinRecord(pin: Pin(id: "s1", title: "", pinURL: URL(string: "https://pinterest.com")!,
                                          imageURL: URL(string: "https://pinterest.com")!, width: 1080, height: 1920,
                                          thumbnailURL: nil),
                                 status: .skippedShape, note: "Wrong shape: cropping would keep 37% of the image")]
        model.loadDemo(account: .loggedIn("you"), boards: demoBoards, board: demoBoards[0], wallpapers: wallpapers,
                       skipped: skipped, activity: .idle, lastResult: "3 added")
        return model
    }

    // MARK: Rendering

    private static func snap(_ view: some View, appearance: NSAppearance.Name, to file: URL) async {
        let root = view
            .background(Color(nsColor: .windowBackgroundColor))
        let hosting = NSHostingView(rootView: root)
        hosting.appearance = NSAppearance(named: appearance)
        let window = NSWindow(contentRect: .init(x: 0, y: 0, width: 800, height: 800),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: appearance)
        window.contentView = hosting
        // Let async thumbnails and layout settle, then size to fit.
        for _ in 0..<3 {
            hosting.layoutSubtreeIfNeeded()
            hosting.setFrameSize(hosting.fittingSize)
            window.setContentSize(hosting.fittingSize)
            try? await Task.sleep(for: .milliseconds(400))
        }
        guard let rep = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds) else { return }
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: file)
    }

    // MARK: Sample images

    /// Drawn on the fly, so screenshots contain no real pins.
    private static func makeSampleWallpapers() -> [Wallpaper] {
        let folder = FileManager.default.temporaryDirectory.appending(path: "pinstill-samples")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return (0..<6).map { index in
            let url = folder.appending(path: "sample-\(index).png")
            draw(Landscape(scene: index).frame(width: 960, height: 600), to: url)
            let record: PinRecord? = index == 3
                ? PinRecord(pin: Pin(id: "\(index)", title: "", pinURL: URL(string: "https://pinterest.com")!,
                                     imageURL: url, width: 500, height: 281, thumbnailURL: nil),
                            status: .done, note: "500×281, upscaled 4× + 2× (digital-art-4x) (still low-res)")
                : PinRecord(pin: Pin(id: "\(index)", title: "", pinURL: URL(string: "https://pinterest.com")!,
                                     imageURL: url, width: 1920, height: 1080, thumbnailURL: nil),
                            status: .done, note: "1920×1080, upscaled 2× (digital-art-4x)")
            return Wallpaper(url: url, modified: .now.addingTimeInterval(Double(-index * 600)), record: record)
        }
    }

    private static func draw(_ view: some View, scheme: ColorScheme = .light, scale: CGFloat = 1, to file: URL) {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        renderer.scale = scale
        guard let image = renderer.cgImage else { return }
        try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: file)
    }
}

/// GitHub's link preview, 1280×640.
private struct SocialCard: View {
    var body: some View {
        VStack(spacing: 44) {
            VStack(spacing: 10) {
                Text("Pinstill").font(.system(size: 64, weight: .semibold))
                Text("Pinterest boards, as Mac wallpapers").font(.system(size: 28)).foregroundStyle(.secondary)
            }
            BeforeAfter(wallpaperSize: "3024×1964").scaleEffect(1.35).frame(height: 300)
        }
        .frame(width: 1280, height: 640)
        .background(Color(red: 0.925, green: 0.898, blue: 0.855))
    }
}
