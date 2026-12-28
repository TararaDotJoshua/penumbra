//
//  PenumbraHome.swift
//  Penumbra — Quasi-Jailbreak control panel
//
//  A liquid-glass console and controls over a dithered pixel field, with
//  pixel art drawn in code. All behaviour stays in
//  PenumbraManager / kexploit / embedded Terminus.
//

import SwiftUI
import UIKit
import Combine

@objc(PenumbraHomeHost)
final class PenumbraHomeHost: NSObject {
    @objc static func makeViewController() -> UIViewController {
        let host = UIHostingController(rootView: PenumbraHomeView())
        host.view.backgroundColor = UIColor.black
        host.modalPresentationStyle = .fullScreen
        return host
    }
}

// MARK: - Copy (English / Simplified Chinese only)

enum PenumbraL10n {
    static let isChinese: Bool = {
        let lang = (Locale.preferredLanguages.first ?? "en").lowercased()
        return lang.hasPrefix("zh")
    }()
    static func t(_ en: String, _ zh: String) -> String {
        isChinese ? zh : en
    }
}

// MARK: - Palette

let penumbraAccent = Color(red: 0.98, green: 0.74, blue: 0.33)
let penumbraBlue = Color(red: 0.47, green: 0.62, blue: 1.0)
let penumbraTeal = Color(red: 0.36, green: 0.90, blue: 0.84)
let penumbraViolet = Color(red: 0.62, green: 0.48, blue: 1.0)
let penumbraDanger = Color(red: 0.98, green: 0.45, blue: 0.44)
let penumbraCanvas = Color(red: 0.031, green: 0.035, blue: 0.055)  // #08090E
let penumbraCard = Color.white.opacity(0.06)
let penumbraHairline = Color.white.opacity(0.12)
let penumbraPanel = Color(red: 0.125, green: 0.133, blue: 0.165)  // #20222A

// MARK: - Model

final class PenumbraModel: ObservableObject {
    @Published var active = false
    @Published var busy = false
    @Published var vulnerable = true
    @Published var machine = "—"
    @Published var build = "—"
    @Published var hasProfile = false
    @Published var kernelBase = "—"
    @Published var kernelSlide = "—"
    @Published var autoActivate = false
    @Published var lines: [String] = []

    init() {
        refresh()
    }

    func refresh() {
        machine = PenumbraManager.machineIdentifier()
        build = PenumbraManager.osBuild()
        vulnerable = PenumbraManager.isVulnerableIOS()
        hasProfile = PenumbraManager.matchedProfile() != nil
        active = PenumbraManager.isActivated()
        kernelBase = PenumbraManager.kernelBaseText()
        kernelSlide = PenumbraManager.kernelSlideText()
        autoActivate = PenumbraManager.autoActivate()
    }

    func append(_ text: String) {
        for part in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let s = String(part)
            if !s.isEmpty { lines.append(s) }
        }
        if lines.count > 200 { lines.removeFirst(lines.count - 200) }
    }

    func activate() {
        guard !busy else { return }
        busy = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        append(PenumbraL10n.t("Requesting kernel access…", "正在请求内核访问…"))
        PenumbraManager.activate(progress: { [weak self] line in
            DispatchQueue.main.async { self?.append(line) }
        }, completion: { [weak self] ok, message in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.busy = false
                self.append(message)
                self.refresh()
                if ok {
                    self.append(PenumbraL10n.t("Kernel access ready.", "内核访问已就绪。"))
                }
                UINotificationFeedbackGenerator()
                    .notificationOccurred(ok ? .success : .error)
            }
        })
    }

    func inject() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        PenumbraManager.applyInjection(completion: { [weak self] message in
            DispatchQueue.main.async { self?.append(message) }
        })
    }

    func deactivate() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        PenumbraManager.deactivate()
        append(PenumbraL10n.t("Closing the semi-jailbreak session…",
                              "正在关闭半越狱会话…"))
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            self.refresh()
            self.append(PenumbraL10n.t(
                "Session closed. Reboot to fully restore.",
                "已关闭（如需完全恢复请重启设备）。"))
        }
    }

    func setAuto(_ on: Bool) {
        autoActivate = on
        PenumbraManager.setAutoActivate(on)
    }
}

// MARK: - Type

/// Monospaced text that follows Dynamic Type from a design size.
private struct PenumbraMono: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(_ size: CGFloat, _ weight: Font.Weight) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: .footnote)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight, design: .monospaced))
    }
}

private extension View {
    func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> some View {
        modifier(PenumbraMono(size, weight))
    }
}

// MARK: - Pixel art primitives

/// Draws rows of characters as hard-edged blocks. Characters missing from
/// `palette` (normally ".") stay transparent.
struct PixelArt: View {
    let rows: [String]
    let palette: [Character: Color]
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        Canvas { context, size in
            let w = CGFloat(rows.map(\.count).max() ?? 0)
            let h = CGFloat(rows.count)
            guard w > 0, h > 0 else { return }
            // Whole device pixels per cell: every block has the same size and
            // no edge is blended.
            let px = max(displayScale, 1)
            let fit = min(size.width / w, size.height / h)
            let cell = max(1, (fit * px).rounded(.down)) / px
            let ox = (((size.width - cell * w) / 2) * px).rounded() / px
            let oy = (((size.height - cell * h) / 2) * px).rounded() / px

            var paths: [Character: Path] = [:]
            for (r, row) in rows.enumerated() {
                for (c, ch) in row.enumerated() where palette[ch] != nil {
                    paths[ch, default: Path()].addRect(
                        CGRect(x: ox + CGFloat(c) * cell, y: oy + CGFloat(r) * cell,
                               width: cell, height: cell))
                }
            }
            for (ch, path) in paths {
                guard let color = palette[ch] else { continue }
                context.fill(path, with: .color(color), style: FillStyle(antialiased: false))
            }
        }
        .accessibilityHidden(true)
    }
}

/// 5×7 pixel font, limited to the letters the wordmarks need.
enum PixelFont {
    static let glyphs: [Character: [String]] = [
        "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
        "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
        "N": ["#...#", "##..#", "##..#", "#.#.#", "#..##", "#..##", "#...#"],
        "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
        "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
        "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
        "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
        "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
        "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
        " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
    ]

    static func rows(_ text: String) -> [String] {
        let letters = text.uppercased().map { glyphs[$0] ?? glyphs[" "]! }
        return (0..<7).map { r in letters.map { $0[r] }.joined(separator: ".") }
    }
}

struct PixelText: View {
    let text: String
    let color: Color
    let pixel: CGFloat

    var body: some View {
        let rows = PixelFont.rows(text)
        PixelArt(rows: rows, palette: ["#": color])
            .frame(width: CGFloat(rows[0].count) * pixel, height: 7 * pixel)
    }
}

enum PixelIcon {
    /// T3-Code-style "oc" mark.
    static let oc = [
        "###.###",
        "#.#.#..",
        "#.#.#..",
        "#.#.#..",
        "###.###",
    ]
    static let home = [
        "....#....",
        "...###...",
        "..#####..",
        ".#######.",
        "#########",
        ".#######.",
        ".###.###.",
        ".###.###.",
        ".###.###.",
    ]
    static let tweaks = [
        ".##......",
        "#########",
        ".##......",
        ".....##..",
        "#########",
        ".....##..",
        "..##.....",
        "#########",
        "..##.....",
    ]
    static let tools = [
        ".....##..",
        "....##...",
        "....##..#",
        "....#####",
        "...#####.",
        "..###....",
        ".###.....",
        "###......",
        ".#.......",
    ]
    static let umbra = [
        "..#####..",
        ".####..#.",
        "####....#",
        "###.....#",
        "###.....#",
        "###.....#",
        "####....#",
        ".####..#.",
        "..#####..",
    ]
    static let bolt = [
        "....##.",
        "...##..",
        "..##...",
        ".#####.",
        "...##..",
        "..##...",
        ".##....",
    ]
    static let cross = [
        "##...##",
        "###.###",
        ".#####.",
        "..###..",
        ".#####.",
        "###.###",
        "##...##",
    ]
    static func palette(_ c: Color) -> [Character: Color] { ["#": c] }
}

// MARK: - Ordered dither

/// 8×8 Bayer thresholds for the backdrop.
private enum Dither {
    static let bayer: [Double] = {
        let m = [
             0, 32,  8, 40,  2, 34, 10, 42,
            48, 16, 56, 24, 50, 18, 58, 26,
            12, 44,  4, 36, 14, 46,  6, 38,
            60, 28, 52, 20, 62, 30, 54, 22,
             3, 35, 11, 43,  1, 33,  9, 41,
            51, 19, 59, 27, 49, 17, 57, 25,
            15, 47,  7, 39, 13, 45,  5, 37,
            63, 31, 55, 23, 61, 29, 53, 21,
        ]
        return m.map { (Double($0) + 0.5) / 64 }
    }()

    /// Quantises `value` (in tone steps) to a whole tone for this cell.
    static func level(_ value: Double, x: Int, y: Int, max top: Int) -> Int {
        min(top, Int(value + bayer[(y & 7) * 8 + (x & 7)]))
    }
}

// MARK: - Liquid glass

/// System Liquid Glass on iOS 26+, a frosted material with specular edges below.
struct LiquidGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 26
    var tint: Color?
    var interactive = false
    var clear = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, *) {
            content.glassEffect((clear ? Glass.clear : Glass.regular)
                .tint(tint).interactive(interactive), in: shape)
        } else {
            content
                .background {
                    ZStack {
                        shape.fill(.ultraThinMaterial)
                        if let tint { shape.fill(tint) }
                        shape.fill(LinearGradient(
                            colors: [.white.opacity(0.10), .white.opacity(0.02), .clear],
                            startPoint: .topLeading, endPoint: .bottomTrailing))
                    }
                    .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 8)
                }
                .overlay {
                    shape
                        .strokeBorder(LinearGradient(
                            colors: [.white.opacity(0.50), .white.opacity(0.12), .white.opacity(0.04)],
                            startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 0.8)
                        .allowsHitTesting(false)
                }
        }
    }
}

extension View {
    func liquidGlass(cornerRadius: CGFloat = 26, tint: Color? = nil,
                     interactive: Bool = false, clear: Bool = false) -> some View {
        modifier(LiquidGlassCard(cornerRadius: cornerRadius, tint: tint,
                                 interactive: interactive, clear: clear))
    }

    /// Clear glass, darkened just enough for log text. The dither shows through.
    fileprivate func consoleGlass() -> some View {
        liquidGlass(cornerRadius: 30, tint: penumbraCanvas.opacity(0.45), clear: true)
    }
}

/// Shared press feedback for every custom control.
private struct PenumbraPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .brightness(configuration.isPressed ? 0.06 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7),
                       value: configuration.isPressed)
    }
}

// MARK: - Background (T3-Code-style dithered field)

struct PenumbraBackdrop: View {
    enum Hue: String { case blue, violet }
    var hue: Hue = .blue

    private static let cell: CGFloat = 3

    var body: some View {
        GeometryReader { geo in
            let cols = Int((geo.size.width / Self.cell).rounded(.up))
            let rows = Int((geo.size.height / Self.cell).rounded(.up))
            if let field = PenumbraDitherField.image(cols: cols, rows: rows, hue: hue) {
                Image(decorative: field, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: CGFloat(cols) * Self.cell, height: CGFloat(rows) * Self.cell)
            }
        }
        .background(penumbraCanvas)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Computes the field once per size at one texel per cell. The GPU scales it
/// up, so a redraw costs one textured quad instead of ~37k rect fills.
private enum PenumbraDitherField {
    private static let cache = NSCache<NSString, CGImage>()

    static func image(cols: Int, rows: Int, hue: PenumbraBackdrop.Hue) -> CGImage? {
        guard cols > 0, rows > 0 else { return nil }
        let key = "\(cols)x\(rows)-\(hue.rawValue)" as NSString
        if let hit = cache.object(forKey: key) { return hit }

        let tones: [(UInt8, UInt8, UInt8)] = hue == .blue
            ? [(8, 9, 14), (13, 19, 36), (20, 33, 71), (31, 53, 114), (44, 76, 160)]
            : [(8, 9, 14), (17, 15, 34), (32, 26, 68), (52, 41, 110), (74, 58, 154)]
        let top = tones.count - 1

        func lobe(_ x: Double, _ y: Double, cx: Double, cy: Double, rx: Double, ry: Double) -> Double {
            let dx = (x - cx) / rx, dy = (y - cy) / ry
            let t = max(0, 1 - (dx * dx + dy * dy).squareRoot())
            return t * t * (3 - 2 * t)
        }

        var bytes = [UInt8](repeating: 255, count: cols * rows * 4)
        for y in 0..<rows {
            let v = (Double(y) + 0.5) / Double(rows)
            for x in 0..<cols {
                let u = (Double(x) + 0.5) / Double(cols)
                let glow = 0.09
                    + 0.95 * lobe(u, v, cx: 0.5, cy: 1.02, rx: 1.05, ry: 0.72)
                    + 0.60 * lobe(u, v, cx: 0.96, cy: 0.0, rx: 1.05, ry: 0.40)
                let tone = tones[Dither.level(glow * Double(top), x: x, y: y, max: top)]
                let i = (y * cols + x) * 4
                bytes[i] = tone.0
                bytes[i + 1] = tone.1
                bytes[i + 2] = tone.2
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let image = CGImage(
                width: cols, height: rows, bitsPerComponent: 8, bitsPerPixel: 32,
                bytesPerRow: cols * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                provider: provider, decode: nil, shouldInterpolate: false,
                intent: .defaultIntent)
        else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}

// MARK: - Glass button

struct PenumbraGlassButton: View {
    let title: String
    let pixel: [String]
    var tint: Color = .white
    var prominent = false
    var working = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if working {
                    ProgressView().tint(tint)
                } else {
                    PixelArt(rows: pixel, palette: PixelIcon.palette(tint))
                        .frame(width: prominent ? 18 : 14, height: prominent ? 18 : 14)
                }
                Text(title)
                    .font(prominent ? .headline : .subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: prominent ? 56 : 48)
            .liquidGlass(cornerRadius: prominent ? 28 : 24,
                         tint: prominent ? tint.opacity(0.28) : nil, interactive: true)
            .opacity(isEnabled || working ? 1 : 0.45)
        }
        .buttonStyle(PenumbraPressStyle())
    }
}

// MARK: - Console pieces

/// Severity colour for a log line. Covers the English probe output and the
/// Chinese progress lines PenumbraManager emits.
private func penumbraLineColor(_ line: String) -> Color {
    let up = line.uppercased()
    func has(_ words: [String]) -> Bool { words.contains { up.contains($0) } }
    if line.hasPrefix("[-]") || has(["FAIL", "ERROR", "PANIC", "失败"]) { return penumbraDanger }
    if line.hasPrefix("[+]") || has(["PASS", "READY", "DONE", "就绪"]) { return penumbraTeal }
    if has(["[PROBE]", "[TIER2]", "SPTM"]) { return penumbraAccent }
    return .white.opacity(0.74)
}

private struct PenumbraLogRow: View {
    let line: String
    var size: CGFloat = 11.5

    var body: some View {
        let color = penumbraLineColor(line)
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Rectangle()
                .fill(color)
                .frame(width: 4, height: 4)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 2 }
            Text(line)
                .mono(size)
                .foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Home view

struct PenumbraHomeView: View {
    @StateObject private var model = PenumbraModel()
    @State private var showToolbox = false
    @State private var showResearch = false
    @State private var legacyPresentation: PenumbraLegacyPresentation?

    var body: some View {
        GeometryReader { geo in
            // Fits one screen, with the console taking all slack. Small
            // screens and larger type scroll instead.
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    console.frame(minHeight: 300, maxHeight: .infinity)
                    controls
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 14)
                .frame(minHeight: geo.size.height)
            }
            .penumbraBounceOnlyIfNeeded()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { dock }
        .background { PenumbraBackdrop() }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showToolbox) {
            PenumbraToolboxView()
        }
        .fullScreenCover(isPresented: $showResearch) {
            PenumbraUmbraResearchView()
        }
        .fullScreenCover(item: $legacyPresentation) { item in
            PenumbraToolHost(legacyController: item.controller)
        }
        .onReceive(NotificationCenter.default.publisher(
            for: NSNotification.Name.PenumbraManagerAutoActivateDidFinish)) { note in
            if let message = note.userInfo?["message"] as? String, !message.isEmpty {
                model.append(message)
            }
            model.refresh()
        }
    }

    // MARK: header

    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 9) {
                PixelText(text: "PENUMBRA", color: .white, pixel: 4)
                    .shadow(color: penumbraBlue.opacity(0.75), radius: 9)
                HStack(spacing: 7) {
                    PixelArt(rows: PixelIcon.oc, palette: PixelIcon.palette(penumbraTeal))
                        .frame(width: 14, height: 10)
                    Text(PenumbraL10n.t("QUASI-JAILBREAK · iOS 27", "准越狱 · iOS 27"))
                        .mono(10, .semibold)
                        .foregroundStyle(.white.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(PenumbraL10n.t("Penumbra, quasi-jailbreak for iOS 27",
                                               "Penumbra，iOS 27 准越狱"))
            .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
        }
    }

    // MARK: controls

    private var controls: some View {
        VStack(spacing: 10) {
            PenumbraGlassButton(title: activateTitle, pixel: PixelIcon.umbra,
                                tint: penumbraAccent, prominent: true, working: model.busy) {
                model.activate()
            }
            HStack(spacing: 10) {
                PenumbraGlassButton(title: PenumbraL10n.t("Inject", "注入"),
                                    pixel: PixelIcon.bolt, tint: penumbraTeal) {
                    model.inject()
                }
                .accessibilityLabel(PenumbraL10n.t("Inject tweaks", "注入插件"))
                PenumbraGlassButton(title: PenumbraL10n.t("Close", "关闭"),
                                    pixel: PixelIcon.cross, tint: penumbraDanger) {
                    model.deactivate()
                }
                .accessibilityLabel(PenumbraL10n.t("Close session", "关闭会话"))
            }
            Toggle(isOn: Binding(get: { model.autoActivate }, set: { model.setAuto($0) })) {
                Text(PenumbraL10n.t("Activate on launch", "启动时自动激活"))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
            }
            .tint(penumbraAccent)
            .padding(.horizontal, 18)
            .frame(minHeight: 48)
            .liquidGlass(cornerRadius: 24)
        }
        // Nothing here may race the kernel chain while it is running.
        .disabled(model.busy)
    }

    private var activateTitle: String {
        if model.busy { return PenumbraL10n.t("Activating…", "正在激活…") }
        return model.active ? PenumbraL10n.t("Activate again", "重新激活")
                            : PenumbraL10n.t("Activate", "激活")
    }

    // MARK: console

    private var console: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(PenumbraL10n.t("Console", "控制台"))
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
            consoleLog
        }
        .consoleGlass()
    }

    /// The only place the home screen explains why activation cannot work.
    private var emptyLog: String {
        if !model.vulnerable {
            return PenumbraL10n.t("This iOS version is not supported. Needs 27.0–27.2.1.",
                                  "系统版本不受支持，需要 27.0–27.2.1。")
        }
        if !model.hasProfile {
            return PenumbraL10n.t("No profile for \(model.machine) on \(model.build).",
                                  "缺少 \(model.machine) / \(model.build) 的 profile。")
        }
        return PenumbraL10n.t("No output yet.", "暂无输出。")
    }

    private var consoleLog: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 5) {
                    if model.lines.isEmpty {
                        Text(emptyLog)
                            .mono(11.5)
                            .foregroundStyle(.white.opacity(0.66))
                    }
                    ForEach(Array(model.lines.enumerated()), id: \.offset) { index, line in
                        PenumbraLogRow(line: line).id(index)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: .infinity)
            // Watch the lines, not the count: the count stops changing at the
            // model's 200-line cap.
            .onChange(of: model.lines) { lines in
                guard let last = lines.indices.last else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo(last, anchor: .bottom)
                }
            }
        }
    }

    // MARK: dock

    private var dock: some View {
        HStack(spacing: 4) {
            dockItem(PenumbraL10n.t("Home", "主页"), icon: PixelIcon.home,
                     tint: penumbraBlue, selected: true) { }
            dockItem(PenumbraL10n.t("Tweaks", "插件"), icon: PixelIcon.tweaks,
                     tint: penumbraTeal) { openTweaks() }
            dockItem(PenumbraL10n.t("Tools", "工具"), icon: PixelIcon.tools,
                     tint: .white) { showToolbox = true }
            dockItem("Umbra", icon: PixelIcon.umbra,
                     tint: penumbraViolet) { showResearch = true }
        }
        .padding(6)
        .liquidGlass(cornerRadius: 28)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func dockItem(_ title: String, icon: [String], tint: Color, selected: Bool = false,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                PixelArt(rows: icon, palette: PixelIcon.palette(tint.opacity(selected ? 1 : 0.82)))
                    .frame(width: 18, height: 18)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(selected ? 0.95 : 0.66))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(tint.opacity(0.20))
                }
            }
        }
        .buttonStyle(PenumbraPressStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func openTweaks() {
        guard let legacy = PenumbraToolboxBridge.legacyRootViewController() else {
            model.append(PenumbraL10n.t("Legacy tweak UI is not available in this scene.",
                                        "当前场景无法打开旧版插件界面。"))
            return
        }
        legacyPresentation = PenumbraLegacyPresentation(controller: legacy)
    }
}

private extension View {
    /// Keeps a page that already fits from rubber-banding (iOS 16.4+).
    @ViewBuilder func penumbraBounceOnlyIfNeeded() -> some View {
        if #available(iOS 16.4, *) {
            scrollBounceBehavior(.basedOnSize)
        } else {
            self
        }
    }
}

// MARK: - Umbra (H7-UAT) read-only research console

struct PenumbraUmbraResearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var probeLines: [String] = []

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                header
                verdictCard
                hypothesisCard
                probeCard
                disclaimer
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background { PenumbraBackdrop(hue: .violet) }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .preferredColorScheme(.dark)
        .onAppear { loadProbeLines() }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 9) {
                PixelText(text: "UMBRA", color: .white, pixel: 4)
                    .shadow(color: penumbraViolet.opacity(0.9), radius: 9)
                HStack(spacing: 7) {
                    PixelArt(rows: PixelIcon.umbra, palette: PixelIcon.palette(penumbraViolet))
                        .frame(width: 12, height: 12)
                    Text(PenumbraL10n.t("H7-UAT RESEARCH · READ-ONLY", "H7-UAT 研究 · 只读"))
                        .mono(10, .semibold)
                        .foregroundStyle(.white.opacity(0.62))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(PenumbraL10n.t("Umbra, H7-UAT research, read-only",
                                               "Umbra，H7-UAT 研究，只读"))
            .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button(action: { dismiss() }) {
                PixelArt(rows: PixelIcon.cross, palette: PixelIcon.palette(.white.opacity(0.85)))
                    .frame(width: 14, height: 14)
                    .frame(width: 44, height: 44)
                    .liquidGlass(cornerRadius: 15)
            }
            .buttonStyle(PenumbraPressStyle())
            .accessibilityLabel(PenumbraL10n.t("Close", "关闭"))
        }
    }

    private var verdictCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .bottom, spacing: 12) {
                PixelText(text: "NO-GO", color: penumbraDanger, pixel: 4)
                    .shadow(color: penumbraDanger.opacity(0.5), radius: 8)
                Text(PenumbraL10n.t("Tier-2", "Tier-2 结论"))
                    .mono(13, .bold)
                    .foregroundStyle(.white.opacity(0.70))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(PenumbraL10n.t("Tier-2 verdict: no-go", "Tier-2 结论：不可行"))
            Text(PenumbraL10n.t("TXM / SPRR wall", "TXM / SPRR 阻断"))
                .mono(15, .bold)
                .foregroundStyle(.white.opacity(0.94))
            Text(PenumbraL10n.t(
                "Trust-cache list and TXMAddressSpace pages are TXM-owned (FTE 0x2b/0x2c) and map through SPRR class 4/11 — read-only at EL1. Unsigned code, trustcache injection and root stay blocked.",
                "信任缓存列表与 TXMAddressSpace 页面归 TXM 所有（FTE 0x2b/0x2c），由 SPRR class 4/11 映射 —— EL1 只读。未签名代码、信任缓存注入与 root 仍被阻断。"))
                .mono(11.5)
                .lineSpacing(2)
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .liquidGlass(cornerRadius: 26, tint: penumbraDanger.opacity(0.12))
    }

    private var hypothesisCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("H7-UAT")
                .mono(13, .bold)
                .foregroundStyle(penumbraViolet)
                .padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
            researchRow(PenumbraL10n.t("Hypothesis", "假设"),
                        "H7 · UNMAP→RETYPE TLB race (CPU + UAT/GMMU)")
            divider
            researchRow(PenumbraL10n.t("27.2b3 fix", "27.2b3 修复"),
                        "UAT Dekker gate + GMMU-TLBI verify (DT-inert on D47AP)")
            divider
            researchRow(PenumbraL10n.t("Status", "状态"),
                        PenumbraL10n.t("Research-only · no public PoC · SAPT blocks stale reads",
                                       "仅研究 · 无公开 PoC · SAPT 阻断过期读取"))
            divider
            researchRow(PenumbraL10n.t("Quasi-JB", "准越狱"),
                        PenumbraL10n.t("Tier-1 data-only: tweaks, SBX, VFS/APFS, App Decrypt",
                                       "仅 Tier-1 数据层：插件、SBX、VFS/APFS、App 解密"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 6)
        .liquidGlass(cornerRadius: 26, tint: penumbraViolet.opacity(0.12))
    }

    private var divider: some View {
        Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
    }

    private func researchRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .mono(10.5, .semibold)
                .foregroundStyle(.white.opacity(0.58))
            Text(value)
                .mono(12, .medium)
                .foregroundStyle(.white.opacity(0.90))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }

    private var probeCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 9) {
                Text(PenumbraL10n.t("Probe log", "探测日志"))
                    .font(.headline)
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button(action: { loadProbeLines() }) {
                    Text(PenumbraL10n.t("Refresh", "刷新"))
                        .mono(11.5, .semibold)
                        .foregroundStyle(penumbraTeal)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                }
                .buttonStyle(PenumbraPressStyle())
            }
            .padding(.horizontal, 18)

            Rectangle().fill(.white.opacity(0.08)).frame(height: 1)

            VStack(alignment: .leading, spacing: 6) {
                if probeLines.isEmpty {
                    Text(PenumbraL10n.t("No probe lines recorded yet.", "暂无探测日志。"))
                        .mono(11)
                        .foregroundStyle(.white.opacity(0.52))
                }
                ForEach(Array(probeLines.enumerated()), id: \.offset) { _, line in
                    PenumbraLogRow(line: line, size: 10.5)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .consoleGlass()
    }

    private var disclaimer: some View {
        Text(PenumbraL10n.t(
            "Umbra is the codename of the H7-UAT research track. This console only reads on-device logs; it never writes kernel memory.",
            "Umbra 是 H7-UAT 研究线的代号。本控制台仅读取设备日志，不写入内核内存。"))
            .mono(10.5)
            .foregroundStyle(.white.opacity(0.66))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 4)
    }

    /// live.log can reach several MB, so read and filter it off the main thread.
    private func loadProbeLines() {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let url = docs.appendingPathComponent("live.log")
        DispatchQueue.global(qos: .userInitiated).async {
            let tags = ["[PROBE]", "[TIER2]", "[ALIAS]", "[SCAN]"]
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            let hits = text.split(separator: "\n").filter { line in
                tags.contains { line.contains($0) }
            }
            let tail = hits.suffix(14).map { line -> String in
                // Drop a leading "[timestamp]", but keep the line's own tag.
                if line.hasPrefix("["), !tags.contains(where: { line.hasPrefix($0) }),
                   let close = line.firstIndex(of: "]") {
                    return line[line.index(after: close)...].trimmingCharacters(in: .whitespaces)
                }
                return String(line)
            }
            DispatchQueue.main.async { probeLines = tail }
        }
    }
}
