import PinstillCore
import SwiftUI

/// First run: what it does, login, board, and then the user's own wallpapers appearing.
/// Everything chosen here is also in Settings, so nothing is final.
struct SetupView: View {
    enum Step: Int, CaseIterable {
        case welcome, pinterest, board, done
    }

    let onFinish: () -> Void
    @Environment(AppModel.self) private var model
    @State var step: Step = .welcome
    @State private var useAsDesktopWallpaper = true
    @State private var loginPageLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            progress.padding(.bottom, 20)

            Group {
                switch step {
                case .welcome: welcome
                case .pinterest: pinterest
                case .board: board
                case .done: done
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            if let error = model.errorMessage {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            footer.padding(.top, 16)
        }
        .padding(.horizontal, 40)
        .padding(.top, 28)
        .padding(.bottom, 22)
        .frame(width: 600, height: 620)
        .onChange(of: model.account.username) { old, new in
            if step == .pinterest, old == nil, new != nil { move(1) }
        }
        .onChange(of: model.pendingImport == nil) { _, answered in
            if step == .board, answered, model.hasBoards { move(1) }
        }
    }

    /// One pin per step: pinned for done and current, an empty hole for what's left.
    private var progress: some View {
        HStack(spacing: 8) {
            ForEach(Step.allCases, id: \.self) { s in
                PinDot(size: 9, filled: s.rawValue <= step.rawValue)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step.rawValue + 1) of \(Step.allCases.count)")
    }

    private func heading(_ title: String, _ subtitle: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 22, weight: .semibold))
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, 20)
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading("Small pin in, sharp wallpaper out",
                    "Save pins to a Pinterest board. Pinstill crops them to this Mac's screen, sharpens the small ones and puts them on your desktop.")
            Spacer(minLength: 0)
            BeforeAfter(wallpaperSize: "\(model.target.width)×\(model.target.height)")
                .frame(maxWidth: .infinity)
            Spacer(minLength: 0)
            Text("Pinstill isn't made by Pinterest. It reads your board through their website, so a change on their end can stop syncing until Pinstill is updated.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pinterest: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let username = model.account.username {
                heading("You're logged in", "As \(username). The login stays in Pinstill's own storage on this Mac.")
            } else {
                heading("Log in to Pinterest",
                        "This is pinterest.com itself, so your password never reaches Pinstill. Secret boards and private profiles work.")
                WebViewHost(webView: model.session.webView)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Theme.hairline))
                    .overlay { if loginPageLoading { ProgressView().controlSize(.small) } }
                    .onReceive(model.session.webView.publisher(for: \.isLoading)) { loginPageLoading = $0 }
                    .loginWatcher { }
                Text("If the Google button does nothing, log in with your email or the QR code instead.")
                    .meta(size: 11)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            }
        }
    }

    private var board: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading("Pick a board", "Only pins on this board become wallpapers. A new secret board just for this works well.")
            if let pending = model.pendingImport {
                ImportPrompt(pins: pending)
            } else if model.boards.isEmpty {
                HStack(spacing: 10) {
                    if model.boardsLoaded {
                        Text("You don't have any boards yet.").foregroundStyle(.secondary)
                        Link("Make one on Pinterest", destination: PinterestSession.home)
                    } else {
                        ProgressView().controlSize(.small)
                        Text("Loading your boards").foregroundStyle(.secondary)
                    }
                    Button("Reload") { Task { await model.loadBoards() } }.buttonStyle(.link)
                }
            } else {
                BoardList(maxHeight: 290)
                if model.isBusy {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("Looking at the board").foregroundStyle(.secondary)
                    }
                    .padding(.top, 18)
                } else {
                    folder.padding(.top, 18)
                }
            }
        }
    }

    /// Chosen before the import starts, because the import writes into it.
    private var folder: some View {
        HStack(spacing: 6) {
            Text("Wallpapers are saved in \(model.outputFolder.path(percentEncoded: false).replacingOccurrences(of: NSHomeDirectory(), with: "~"))")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
            Button("Change…") { model.chooseFolder() }.buttonStyle(.link)
        }
        .font(.callout)
    }

    private var done: some View {
        @Bindable var model = model
        return VStack(alignment: .leading, spacing: 0) {
            heading(model.isBusy ? "Your wallpapers are on their way" : "You're set",
                    "Pinstill lives in the menu bar, at the top right of your screen. After saving pins, click \(Image(systemName: "photo.on.rectangle.angled")) and it picks them up.")
            VStack(alignment: .leading, spacing: 18) {
                results
                if model.upscaler == nil {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Make small pins sharp").font(.system(size: 13, weight: .semibold))
                        Text("Upscayl, a free app, enlarges them with AI. It's a download of about 370 MB. Pinstill remakes these wallpapers once it's in.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        UpscaylInstallControl(redoAfterwards: true)
                    }
                    .task {
                        // Someone installing it by hand shouldn't have to come back and press anything.
                        while !Task.isCancelled, model.upscaler == nil {
                            try? await Task.sleep(for: .seconds(2))
                            guard model.upscaylInstall == .idle, model.upscaler == nil else { continue }
                            model.refreshUpscaler()
                            // Its own task: finding Upscayl removes this view, which cancels this one.
                            if model.upscaler != nil { Task { await model.reprocessWhenIdle() } }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    if hasResults { Toggle("Rotate them on my desktop", isOn: $useAsDesktopWallpaper) }
                    Toggle("Open Pinstill when I log in", isOn: $model.launchAtLogin)
                }
                .toggleStyle(.checkbox)
            }
        }
    }

    /// Without any, rotating would point the desktop at an empty folder.
    private var hasResults: Bool { model.isBusy || !model.wallpapers.isEmpty }

    /// The first wallpapers as they're made, or what to do when there are none.
    @ViewBuilder
    private var results: some View {
        if !hasResults {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(model.leftOutReasons, id: \.self) { Text($0) }
                if !model.shapeSkippedPins.isEmpty {
                    Button("Crop skipped pins anyway") { Task { await model.useAnyway(model.shapeSkippedPins) } }
                        .buttonStyle(.link)
                        .foregroundStyle(Color.accentColor)
                }
                Text("Save a pin to \(model.links.count == 1 ? model.links[0].board.name : "your board") and it shows up here next time.\(model.leftOutReasons.isEmpty ? " \(model.bestShape) pins work best." : "")")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                StatusLine()
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                    ForEach(0..<(model.upscaler == nil ? 3 : 6), id: \.self) { index in
                        Group {
                            if index < model.wallpapers.count {
                                WallpaperThumbnail(wallpaper: model.wallpapers[index])
                            } else {
                                Rectangle().fill(model.isBusy ? Theme.mat : .clear)
                            }
                        }
                        .aspectRatio(16 / 10, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                }
            }
        }
    }

    // MARK: Footer

    private var footer: some View {
        HStack {
            if step == .welcome {
                Button("Skip for now") { onFinish() }
                    .buttonStyle(.link)
                    .foregroundStyle(.secondary)
            } else if step != .done {
                Button("Back") { move(-1) }
            }
            Spacer()
            Button(primaryTitle) { primaryAction() }
                .buttonStyle(.pin)
                .keyboardShortcut(.defaultAction)
                .disabled(!canContinue)
        }
    }

    private var primaryTitle: String {
        switch step {
        case .welcome: "Get started"
        case .done: "Done"
        default: "Continue"
        }
    }

    private var canContinue: Bool {
        switch step {
        case .pinterest: model.account.username != nil
        case .board: model.hasBoards && model.pendingImport == nil
        default: true
        }
    }

    private func primaryAction() {
        guard step == .done else { return move(1) }
        if useAsDesktopWallpaper, hasResults { model.useFolderAsDesktopWallpaper() }
        model.hasCompletedSetup = true
        onFinish()
    }

    private func move(_ delta: Int) {
        guard let next = Step(rawValue: step.rawValue + delta) else { return }
        withAnimation(.easeInOut(duration: 0.2)) { step = next }
        if next == .pinterest { Task { await model.checkAccount() } }
        if next == .board {
            Task {
                await model.checkAccount()
                await model.resumePendingImport()
            }
        }
    }
}
