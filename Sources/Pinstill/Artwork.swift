import SwiftUI

/// Flat landscapes in the style of the app icon. Used where a wallpaper has to be shown before
/// there are any: setup, and the README's screenshots.
struct Landscape: View {
    /// 0 is the icon's own evening scene.
    var scene = 0

    private struct Palette {
        let sky, sun, far, near: Color
        let sunAt: UnitPoint
        let peaks: Bool
    }

    private static func rgb(_ hex: UInt32) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    private static let palettes: [Palette] = [
        Palette(sky: rgb(0xF2BA96), sun: rgb(0xFAE2BE), far: rgb(0x7D688C), near: rgb(0x443A52), sunAt: .init(x: 0.7, y: 0.42), peaks: true),
        Palette(sky: rgb(0x9CC4CC), sun: rgb(0xF4F1E4), far: rgb(0x4E8294), near: rgb(0x23485A), sunAt: .init(x: 0.26, y: 0.3), peaks: false),
        Palette(sky: rgb(0x262B4A), sun: rgb(0xEDE6CF), far: rgb(0x4A4E7C), near: rgb(0x171A30), sunAt: .init(x: 0.78, y: 0.24), peaks: true),
        Palette(sky: rgb(0xE9DDB8), sun: rgb(0xE58B5B), far: rgb(0x8FA37A), near: rgb(0x47614B), sunAt: .init(x: 0.45, y: 0.4), peaks: false),
        Palette(sky: rgb(0xD8898A), sun: rgb(0xF8D5B4), far: rgb(0x96506B), near: rgb(0x4B2944), sunAt: .init(x: 0.54, y: 0.36), peaks: true),
        Palette(sky: rgb(0xC9D6DF), sun: rgb(0xFFFFFF), far: rgb(0x8796AB), near: rgb(0x465268), sunAt: .init(x: 0.64, y: 0.26), peaks: true),
    ]

    var body: some View {
        let palette = Self.palettes[scene % Self.palettes.count]
        Canvas { context, size in
            func point(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x * size.width, y: y * size.height) }
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.sky))

            let r = size.height * 0.14
            let sun = point(palette.sunAt.x, palette.sunAt.y)
            context.fill(Path(ellipseIn: CGRect(x: sun.x - r, y: sun.y - r, width: 2 * r, height: 2 * r)), with: .color(palette.sun))

            var far = Path()
            if palette.peaks {
                far.addLines([point(0, 0.62), point(0.32, 0.3), point(0.55, 0.56), point(0.73, 0.4), point(1, 0.68)])
            } else {
                far.move(to: point(0, 0.55))
                far.addCurve(to: point(1, 0.5), control1: point(0.3, 0.35), control2: point(0.6, 0.75))
            }
            far.addLine(to: point(1, 1))
            far.addLine(to: point(0, 1))
            context.fill(far, with: .color(palette.far))

            var near = Path()
            near.move(to: point(0, 0.8))
            near.addCurve(to: point(1, 0.74), control1: point(0.33, 0.55), control2: point(0.55, 0.98))
            near.addLine(to: point(1, 1))
            near.addLine(to: point(0, 1))
            context.fill(near, with: .color(palette.near))
        }
    }
}

/// What Pinstill does, in one picture: a small pin, and the same image filling a Mac's screen.
struct BeforeAfter: View {
    let wallpaperSize: String

    var body: some View {
        HStack(spacing: 22) {
            VStack(spacing: 10) {
                Landscape()
                    .frame(width: 96, height: 96)
                    .padding(6)
                    .background(Color(red: 0.99, green: 0.98, blue: 0.965))
                    .overlay(Rectangle().strokeBorder(.black.opacity(0.12)))
                    .overlay(alignment: .top) { PinDot(size: 15).offset(y: -7) }
                    .rotationEffect(.degrees(-4))
                Text("Your pin").meta().foregroundStyle(.secondary)
            }
            Image(systemName: "arrow.right")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.secondary)
            VStack(spacing: 10) {
                mac
                Text("Your desktop, \(wallpaperSize)").meta().foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A small pin becomes a wallpaper that fills the screen")
    }

    private var mac: some View {
        VStack(spacing: 0) {
            Landscape()
                .overlay(alignment: .top) {
                    Rectangle().fill(.white.opacity(0.35)).frame(height: 9)
                }
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                .padding(7)
                .background(Color(white: 0.13), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .frame(width: 288, height: 188)
            Capsule().fill(Color(white: 0.62)).frame(width: 336, height: 9)
        }
    }
}
