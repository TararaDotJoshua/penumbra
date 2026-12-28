//
//  PenumbraHome.swift
//  Penumbra — Quasi-Jailbreak control panel
//
//  unc0ver-style one-tap dial, a BIG T3-Code-style console as the centrepiece,
//  pixel-art wordmark/icons and a liquid-glass card language. All behaviour
//  stays in PenumbraManager / kexploit / embedded Terminus.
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
let penumbraCanvas = Color(red: 0.030, green: 0.036, blue: 0.055)
let penumbraCard = Color.white.opacity(0.06)
let penumbraHairline = Color.white.opacity(0.12)
let penumbraPanel = Color(red: 0.125, green: 0.135, blue: 0.16)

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

// MARK: - Pixel art primitives

struct PixelArt: View {
    let rows: [String]
    let palette: [Character: Color]

    var body: some View {
        Canvas { context, size in
            let w = CGFloat(rows.map { $0.count }.max() ?? 0)
            let h = CGFloat(rows.count)
            guard w > 0, h > 0 else { return }
            let cell = min(size.width / w, size.height / h)
            let ox = (size.width - cell * w) / 2
            let oy = (size.height - cell * h) / 2
            for (r, row) in rows.enumerated() {
                for (c, ch) in row.enumerated() {
                    guard let col = palette[ch] else { continue }
                    let rect = CGRect(x: ox + CGFloat(c) * cell,
                                      y: oy + CGFloat(r) * cell,
                                      width: cell + 0.35, height: cell + 0.35)
                    context.fill(Path(rect), with: .color(col))
                }
            }
        }
        .drawingGroup()
    }
}

/// 5×7 pixel font, rendered as crisp blocks. Used for the PENUMBRA wordmark.
enum PixelFont {
    static let glyphs: [Character: [String]] = [
        "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
        "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
        "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
        "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
        "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
        "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
        "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
        "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
        "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
        "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
        "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
        "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
        " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
    ]

    static func rows(_ text: String) -> [String] {
        var out = Array(repeating: "", count: 7)
        for (idx, ch) in text.uppercased().enumerated() {
            let g = glyphs[ch] ?? glyphs[" "]!
            for r in 0..<7 {
                if idx > 0 { out[r] += "." }
                out[r] += g[r]
            }
        }
        return out
    }
}

struct PixelText: View {
    let text: String
    let color: Color
    let pixel: CGFloat

    var body: some View {
        let r = PixelFont.rows(text)
        let cols = CGFloat(r.first?.count ?? 0)
        PixelArt(rows: r, palette: ["#": color, ".": color])
            .frame(width: cols * pixel, height: 7 * pixel)
    }
}

enum PixelIcon {
    /// T3-Code-style little pixel "oc" mark.
    static let oc: [String] = [
        "###.###",
        "#.#.#..",
        "#.#.#..",
        "#.#.#..",
        "###.###",
    ]
    static let logo: [String] = [
        "....######..",
        "..########..",
        ".#####......",
        ".####....+..",
        "#####.......",
        "#####.......",
        "#####.......",
        "#####.......",
        ".####....+..",
        ".#####......",
        "..########..",
        "....######..",
    ]
    static let home: [String] = [
        "...#...",
        "..###..",
        ".#####.",
        "#######",
        ".#####.",
        ".#.#.#.",
        ".#####.",
    ]
    static let tweaks: [String] = [
        "...#...",
        "..###..",
        "##...##",
        "...#...",
        "...#...",
        "##...##",
        "..###..",
    ]
    static let tools: [String] = [
        ".#.#.#.",
        "#######",
        ".#...#.",
        "###.###",
        ".#...#.",
        "#######",
        ".#.#.#.",
    ]
    static let umbra: [String] = [
        "...##..",
        "..#..#.",
        ".#....#",
        ".#.....",
        "..#...#",
        "...#.##",
        "....##.",
    ]
    static func palette(_ c: Color) -> [Character: Color] {
        ["#": c, "+": c.opacity(0.75), ".": c]
    }
}

// MARK: - Liquid glass

struct LiquidGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 26

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.12), Color.white.opacity(0.025), Color.clear],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.50), Color.white.opacity(0.10), Color.white.opacity(0.04)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.9
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.32), Color.clear],
                            startPoint: .top, endPoint: .center
                        ),
                        lineWidth: 1
                    )
                    .blur(radius: 0.6)
            )
            .shadow(color: .black.opacity(0.38), radius: 20, x: 0, y: 12)
    }
}

extension View {
    func liquidGlass(cornerRadius: CGFloat = 26) -> some View {
        modifier(LiquidGlassCard(cornerRadius: cornerRadius))
    }
}

// MARK: - Background (T3-Code-style blue dotted field)

struct PenumbraBackdrop: View {
    var body: some View {
        ZStack {
            penumbraCanvas.ignoresSafeArea()

            // Deep blue glow pooling along the bottom edge
            Ellipse()
                .fill(penumbraBlue.opacity(0.30))
                .frame(width: 520, height: 360)
                .blur(radius: 120)
                .offset(x: 0, y: 300)
            Ellipse()
                .fill(penumbraViolet.opacity(0.16))
                .frame(width: 420, height: 320)
                .blur(radius: 130)
                .offset(x: 120, y: -320)

            // Dotted pixel field, density modulated by soft lobes
            Canvas { context, size in
                let step: CGFloat = 8
                let dot: CGFloat = 2.4
                let ci = CGPoint(x: size.width * 0.5, y: size.height * 1.06)
                let cj = CGPoint(x: size.width * 0.82, y: size.height * 0.02)
                var y: CGFloat = 0
                while y < size.height {
                    var x: CGFloat = 0
                    while x < size.width {
                        let dx1 = (x - ci.x) / (size.width * 0.72)
                        let dy1 = (y - ci.y) / (size.height * 0.62)
                        let d1 = max(0, 1 - sqrt(dx1 * dx1 + dy1 * dy1))
                        let dx2 = (x - cj.x) / (size.width * 0.55)
                        let dy2 = (y - cj.y) / (size.height * 0.45)
                        let d2 = max(0, 1 - sqrt(dx2 * dx2 + dy2 * dy2))
                        let a = 0.035 + 0.46 * (d1 * d1) + 0.16 * (d2 * d2)
                        let tintBlue = min(1, 0.55 + 0.45 * d1)
                        let col = Color(red: 0.30 * tintBlue + 0.20 * (1 - tintBlue),
                                        green: 0.44 * tintBlue + 0.32 * (1 - tintBlue),
                                        blue: 0.98)
                            .opacity(a)
                        context.fill(Path(CGRect(x: x, y: y, width: dot, height: dot)), with: .color(col))
                        x += step
                    }
                    y += step
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Hero dial (unc0ver-style)

struct PenumbraHeroDial: View {
    let active: Bool
    let busy: Bool
    var diameter: CGFloat = 164
    var onTap: () -> Void

    var ringA: Color { active ? penumbraAccent : (busy ? penumbraTeal : penumbraBlue) }
    var ringB: Color { active ? penumbraTeal : (busy ? penumbraAccent : penumbraTeal) }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(ringA.opacity(active || busy ? 0.32 : 0.15))
                    .frame(width: diameter + 22, height: diameter + 22)
                    .blur(radius: 28)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: diameter, height: diameter)
                    .overlay(
                        Circle().stroke(
                            LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.06), .white.opacity(0.18)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                    )
                    .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: 12)

                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 8)
                    .frame(width: diameter - 20, height: diameter - 20)

                Circle()
                    .trim(from: 0, to: busy ? 0.72 : (active ? 1.0 : 0.24))
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: busy
                                ? [ringA.opacity(0.15), ringA, ringB, ringA.opacity(0.15)]
                                : [ringA, ringB, ringA]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(busy ? 360 : -90))
                    .frame(width: diameter - 20, height: diameter - 20)
                    .shadow(color: ringA.opacity(active || busy ? 0.65 : 0.25), radius: 12)
                    .animation(busy
                               ? .linear(duration: 1.1).repeatForever(autoreverses: false)
                               : .spring(response: 0.55, dampingFraction: 0.75),
                               value: busy)
                    .animation(.spring(response: 0.55, dampingFraction: 0.75), value: active)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: active
                                ? [penumbraAccent.opacity(0.30), Color(red: 0.08, green: 0.06, blue: 0.03)]
                                : [Color.white.opacity(0.09), Color(red: 0.04, green: 0.05, blue: 0.08)],
                            center: .topLeading, startRadius: 6, endRadius: diameter * 0.6
                        )
                    )
                    .frame(width: diameter - 42, height: diameter - 42)
                    .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 0.8))

                VStack(spacing: 7) {
                    PixelArt(rows: PixelIcon.logo,
                             palette: ["#": active ? penumbraAccent : Color.white.opacity(0.9),
                                       "+": penumbraTeal])
                        .frame(width: diameter * 0.30, height: diameter * 0.30)
                        .shadow(color: (active ? penumbraAccent : penumbraTeal).opacity(0.55), radius: 8)
                    Text(stateLabel)
                        .font(.system(size: 10.5, weight: .black, design: .monospaced))
                        .tracking(2.8)
                        .foregroundStyle(active ? penumbraAccent : Color.white.opacity(0.72))
                    Text(tapHint)
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .tracking(1.3)
                        .foregroundStyle(.white.opacity(0.38))
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(busy)
        .accessibilityLabel(PenumbraL10n.t("Activate", "一键启用"))
    }

    private var stateLabel: String {
        if busy { return PenumbraL10n.t("WORKING", "进行中") }
        return active ? PenumbraL10n.t("ACTIVATED", "已激活")
                      : PenumbraL10n.t("STANDBY", "待机")
    }

    private var tapHint: String {
        if busy { return "ANE · KRW" }
        return active ? PenumbraL10n.t("TAP TO RE-RUN", "点击重跑")
                      : PenumbraL10n.t("TAP TO ACTIVATE", "点击启用")
    }
}

// MARK: - Glass metric chip

struct PenumbraMetricChip: View {
    let label: String
    let value: String
    var mono: Bool = false
    var tint: Color = .white.opacity(0.55)

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                Rectangle().fill(tint).frame(width: 4.5, height: 4.5)
                Text(label.uppercased())
                    .font(.system(size: 8.5, weight: .black, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.42))
            }
            Text(value)
                .font(mono
                      ? .system(size: 11, weight: .semibold, design: .monospaced)
                      : .system(size: 12.5, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .liquidGlass(cornerRadius: 16)
    }
}

// MARK: - Glass pill button

struct PenumbraGlassButton: View {
    let title: String
    let pixel: [String]
    var tint: Color = .white.opacity(0.9)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                PixelArt(rows: pixel, palette: PixelIcon.palette(tint))
                    .frame(width: 13, height: 13)
                Text(title)
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .tracking(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .foregroundStyle(tint)
            .liquidGlass(cornerRadius: 16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Section label

struct PenumbraSectionLabel: View {
    let en: String
    let zh: String
    var tint: Color = penumbraAccent

    var body: some View {
        HStack(spacing: 7) {
            Rectangle().fill(tint).frame(width: 6, height: 6)
            Text(PenumbraL10n.t(en, zh))
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .tracking(2.4)
                .foregroundStyle(tint.opacity(0.9))
            Spacer()
        }
    }
}

// MARK: - Home view

struct PenumbraHomeView: View {
    @StateObject private var model = PenumbraModel()
    @State private var showToolbox = false
    @State private var showResearch = false
    @State private var legacyPresentation: PenumbraLegacyPresentation?
    @State private var cursorOn = true

    private let cursorTimer = Timer.publish(every: 0.55, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .bottom) {
            PenumbraBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    heroRow
                    console
                    metricStrip
                    Spacer(minLength: 90)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }

            dock
        }
        .preferredColorScheme(.dark)
        .onReceive(cursorTimer) { _ in
            if !model.busy { cursorOn.toggle() }
        }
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

    // MARK: header (pixel wordmark + status pill)

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                PixelText(text: "PENUMBRA", color: Color.white.opacity(0.94), pixel: 2.15)
                    .shadow(color: penumbraBlue.opacity(0.65), radius: 8)
                HStack(spacing: 6) {
                    PixelArt(rows: PixelIcon.oc, palette: PixelIcon.palette(penumbraTeal))
                        .frame(width: 17, height: 12)
                    Text(PenumbraL10n.t("QUASI-JAILBREAK · iOS 27", "准越狱 · iOS 27"))
                        .font(.system(size: 8.5, weight: .black, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.46))
                }
            }
            Spacer()
            statusChip
        }
        .padding(.top, 8)
    }

    private var statusChip: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(model.busy ? penumbraTeal : (model.active ? penumbraAccent : penumbraBlue.opacity(0.8)))
                .frame(width: 7, height: 7)
                .shadow(color: (model.active ? penumbraAccent : penumbraBlue).opacity(0.9), radius: 5)
            Text(model.busy ? "BUSY" : (model.active ? "LIVE" : "IDLE"))
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(.white.opacity(0.78))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .liquidGlass(cornerRadius: 14)
    }

    // MARK: hero row (dial + compact status/actions)

    private var heroRow: some View {
        HStack(alignment: .center, spacing: 12) {
            PenumbraHeroDial(active: model.active, busy: model.busy, diameter: 158) {
                model.activate()
            }
            VStack(alignment: .leading, spacing: 9) {
                Text(statusText)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(0.2)
                    .foregroundStyle(statusColor)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    PenumbraGlassButton(title: PenumbraL10n.t("INJECT", "注入"),
                                        pixel: PixelIcon.tweaks, tint: penumbraTeal) {
                        model.inject()
                    }
                    PenumbraGlassButton(title: PenumbraL10n.t("CLOSE", "关闭"),
                                        pixel: PixelIcon.home, tint: penumbraDanger) {
                        model.deactivate()
                    }
                }
                Button(action: { model.setAuto(!model.autoActivate) }) {
                    HStack(spacing: 7) {
                        PixelArt(rows: PixelIcon.umbra, palette: PixelIcon.palette(penumbraBlue))
                            .frame(width: 12, height: 12)
                        Text(PenumbraL10n.t("Auto on launch", "启动自动激活"))
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.72))
                        Spacer()
                        Rectangle()
                            .fill(model.autoActivate ? penumbraAccent : .white.opacity(0.35))
                            .frame(width: 7, height: 7)
                            .shadow(color: model.autoActivate ? penumbraAccent : .clear, radius: 4)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .liquidGlass(cornerRadius: 13)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var statusText: String {
        if model.busy {
            return PenumbraL10n.t("Initialising the ANE kernel primitive…",
                                  "正在初始化 ANE 内核原语…")
        }
        if model.active {
            return PenumbraL10n.t("Active · kernel R/W · semi-jailbreak (gone after reboot)",
                                  "已激活 · 内核 R/W · 半越狱（重启后失效）")
        }
        if !model.vulnerable {
            return PenumbraL10n.t("Unsupported system (fixed in iOS 27.3+)",
                                  "系统不受支持（iOS 27.3+ 已修复）")
        }
        if !model.hasProfile {
            return PenumbraL10n.t("No exact profile for this device / build",
                                  "缺少当前机型 / build 的精确 profile")
        }
        return PenumbraL10n.t("Tap the eclipse to activate", "点击日蚀图标开始启用")
    }

    private var statusColor: Color {
        if model.active { return penumbraAccent }
        if model.busy { return penumbraTeal }
        if !model.vulnerable { return penumbraDanger }
        if !model.hasProfile { return Color(red: 0.95, green: 0.66, blue: 0.34) }
        return .white.opacity(0.62)
    }

    // MARK: BIG console (T3-Code-style panel)

    private var console: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Console title bar
            HStack(spacing: 8) {
                PixelArt(rows: PixelIcon.oc, palette: PixelIcon.palette(Color.white.opacity(0.92)))
                    .frame(width: 21, height: 15)
                Text("CONSOLE")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(2.6)
                    .foregroundStyle(.white.opacity(0.72))
                Spacer()
                HStack(spacing: 5) {
                    Circle()
                        .fill(model.busy ? penumbraTeal : (model.active ? penumbraAccent : Color.white.opacity(0.3)))
                        .frame(width: 6, height: 6)
                    Text(model.busy ? "RUNNING" : (model.active ? "LIVE" : "READY"))
                        .font(.system(size: 8.5, weight: .black, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(.white.opacity(0.5))
                }
                Text("\(model.lines.count)")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.32))
                    .padding(.leading, 2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Rectangle()
                .fill(Color.white.opacity(0.07))
                .frame(height: 1)
                .padding(.horizontal, 12)

            // Log body — takes the bulk of the screen
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 4) {
                        if model.lines.isEmpty {
                            Text(PenumbraL10n.t("> awaiting activation — tap the eclipse above",
                                                "> 等待启用 —— 点击上方日蚀图标"))
                                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.36))
                        }
                        ForEach(Array(model.lines.enumerated()), id: \.offset) { index, line in
                            HStack(alignment: .top, spacing: 7) {
                                Rectangle()
                                    .fill(lineColor(line).opacity(0.9))
                                    .frame(width: 4, height: 4)
                                    .padding(.top, 5)
                                Text(line)
                                    .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                    .foregroundStyle(lineColor(line))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .id(index)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 338)
                .onChange(of: model.lines.count) { _ in
                    if let last = model.lines.indices.last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last, anchor: .bottom)
                        }
                    }
                }
            }

            // Prompt bar (T3-Code-style input pill)
            HStack(spacing: 9) {
                PixelArt(rows: ["##.......", ".##......", "..##.....", "...##....", "..##.....", ".##......", "##......."],
                         palette: PixelIcon.palette(penumbraBlue))
                    .frame(width: 12, height: 12)
                Text(promptTitle)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.78))
                    .lineLimit(1)
                Rectangle()
                    .fill(penumbraTeal)
                    .frame(width: 7, height: 14)
                    .opacity(model.busy ? 1 : (cursorOn ? 0.95 : 0.0))
                Spacer()
                PixelArt(rows: PixelIcon.oc,
                         palette: ["#": Color.white.opacity(0.92), ".": penumbraTeal.opacity(0.9)])
                    .frame(width: 19, height: 13)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.055))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
            )
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(penumbraPanel.opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.26), Color.white.opacity(0.06), Color.white.opacity(0.03)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    LinearGradient(colors: [Color.white.opacity(0.18), .clear], startPoint: .top, endPoint: .center),
                    lineWidth: 1
                )
                .blur(radius: 0.5)
        )
        .shadow(color: .black.opacity(0.5), radius: 26, x: 0, y: 14)
        .shadow(color: penumbraBlue.opacity(0.12), radius: 30, x: 0, y: 0)
    }

    private var promptTitle: String {
        if model.busy { return PenumbraL10n.t("working…", "进行中…") }
        if model.active { return PenumbraL10n.t("session live — tap eclipse to re-run", "会话已激活 — 点击日蚀重跑") }
        return PenumbraL10n.t("tap the eclipse to activate", "点击日蚀图标启用")
    }

    private func lineColor(_ line: String) -> Color {
        let up = line.uppercased()
        if up.contains("FAIL") || up.contains("ERROR") || up.contains("PANIC") { return penumbraDanger }
        if up.contains("PASS") || up.contains("READY") || up.contains("DONE") { return penumbraTeal }
        if line.contains("[PROBE]") || up.contains("SPTM") { return penumbraAccent.opacity(0.92) }
        return .white.opacity(0.74)
    }

    // MARK: metric strip

    private var metricStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                PenumbraMetricChip(label: PenumbraL10n.t("Device", "设备"),
                                   value: model.machine, tint: penumbraBlue)
                PenumbraMetricChip(label: "Build", value: model.build, tint: penumbraBlue)
                PenumbraMetricChip(label: "Profile",
                                   value: model.hasProfile
                                       ? PenumbraL10n.t("MATCHED", "命中")
                                       : PenumbraL10n.t("MISSING", "未命中"),
                                   tint: model.hasProfile ? penumbraTeal : penumbraDanger)
                PenumbraMetricChip(label: "Window",
                                   value: model.vulnerable ? "27.0–27.2.1" : PenumbraL10n.t("unsupported", "不支持"),
                                   tint: model.vulnerable ? penumbraTeal : penumbraDanger)
                PenumbraMetricChip(label: "kernel_base", value: model.kernelBase, mono: true, tint: penumbraViolet)
                PenumbraMetricChip(label: "kernel_slide", value: model.kernelSlide, mono: true, tint: penumbraViolet)
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: dock

    private var dock: some View {
        HStack(spacing: 6) {
            dockItem(title: PenumbraL10n.t("Home", "主页"), icon: PixelIcon.home,
                     tint: penumbraBlue, active: true) { }
            dockItem(title: PenumbraL10n.t("Tweaks", "插件"), icon: PixelIcon.tweaks,
                     tint: penumbraTeal, active: false) { openTweaks() }
            dockItem(title: PenumbraL10n.t("Tools", "工具"), icon: PixelIcon.tools,
                     tint: .white.opacity(0.85), active: false) { showToolbox = true }
            dockItem(title: "Umbra", icon: PixelIcon.umbra,
                     tint: penumbraViolet, active: false) { showResearch = true }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .liquidGlass(cornerRadius: 28)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private func dockItem(title: String, icon: [String], tint: Color, active: Bool,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                PixelArt(rows: icon, palette: PixelIcon.palette(active ? tint : tint.opacity(0.7)))
                    .frame(width: 18, height: 18)
                Text(title.uppercased())
                    .font(.system(size: 8, weight: .black, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(active ? tint : .white.opacity(0.55))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(active ? tint.opacity(0.14) : Color.clear)
            )
        }
        .buttonStyle(.plain)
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

// MARK: - Umbra (H7-UAT) read-only research console

struct PenumbraUmbraResearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var probeLines: [String] = []

    var body: some View {
        ZStack {
            PenumbraBackdrop()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    verdictCard
                    cards
                    probeCard
                    disclaimer
                }
                .padding(.horizontal, 18)
                .padding(.top, 20)
                .padding(.bottom, 36)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { loadProbeLines() }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            PixelArt(rows: PixelIcon.umbra, palette: PixelIcon.palette(penumbraViolet))
                .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 4) {
                PixelText(text: "UMBRA", color: penumbraViolet, pixel: 2.0)
                Text(PenumbraL10n.t("H7-UAT research console · read-only",
                                    "H7-UAT 研究控制台 · 只读"))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Button(action: { dismiss() }) {
                PixelArt(rows: ["##..##", ".##.##", "..###.", "..###.", ".##.##", "##..##"],
                         palette: PixelIcon.palette(.white.opacity(0.8)))
                    .frame(width: 16, height: 16)
                    .padding(11)
                    .liquidGlass(cornerRadius: 15)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 6)
    }

    private var verdictCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Rectangle().fill(penumbraDanger).frame(width: 6, height: 6)
                Text(PenumbraL10n.t("TIER-2 VERDICT", "TIER-2 结论"))
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(2.2)
                    .foregroundStyle(penumbraDanger)
            }
            Text("NO-GO · TXM / SPRR wall")
                .font(.system(size: 15, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white.opacity(0.92))
            Text(PenumbraL10n.t(
                "Trust-cache list and TXMAddressSpace pages are TXM-owned (FTE 0x2b/0x2c) and map through SPRR class 4/11 — read-only at EL1. Unsigned code, trustcache injection and root stay blocked.",
                "信任缓存列表与 TXMAddressSpace 页面归 TXM 所有（FTE 0x2b/0x2c），由 SPRR class 4/11 映射 —— EL1 只读。未签名代码、信任缓存注入与 root 仍被阻断。"))
                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .liquidGlass(cornerRadius: 22)
    }

    private var cards: some View {
        VStack(alignment: .leading, spacing: 10) {
            PenumbraSectionLabel(en: "H7-UAT", zh: "H7-UAT", tint: penumbraViolet)
            researchRow("HYPOTHESIS", "H7 · UNMAP→RETYPE TLB race (CPU + UAT/GMMU)")
            researchRow("27.2b3 FIX", "UAT Dekker gate + GMMU-TLBI verify (DT-inert on D47AP)")
            researchRow("STATUS", "Research-only · no public PoC · SAPT blocks stale reads")
            researchRow("QUASI-JB", "Tier-1 data-only only: tweaks, SBX, VFS/APFS, App Decrypt")
        }
    }

    private func researchRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.4))
            Text(value)
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .liquidGlass(cornerRadius: 18)
    }

    private var probeCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Rectangle().fill(penumbraTeal).frame(width: 6, height: 6)
                Text(PenumbraL10n.t("READ-ONLY PROBE LOG", "只读探测日志"))
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(penumbraTeal.opacity(0.9))
                Spacer()
                Button(action: { loadProbeLines() }) {
                    Text(PenumbraL10n.t("REFRESH", "刷新"))
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(penumbraTeal)
                }
                .buttonStyle(.plain)
            }
            if probeLines.isEmpty {
                Text(PenumbraL10n.t("No [PROBE] lines recorded yet.", "暂无 [PROBE] 日志。"))
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.35))
            }
            ForEach(Array(probeLines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                    .foregroundStyle(penumbraAccent.opacity(0.82))
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(14)
        .liquidGlass(cornerRadius: 22)
    }

    private var disclaimer: some View {
        Text(PenumbraL10n.t(
            "Umbra is the codename of the H7-UAT research track. This console only reads on-device logs; it never writes kernel memory.",
            "Umbra 是 H7-UAT 研究线的代号。本控制台仅读取设备日志，不写入内核内存。"))
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(.white.opacity(0.36))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func loadProbeLines() {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let url = docs.appendingPathComponent("live.log")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { probeLines = []; return }
        let hits = text.split(separator: "\n").map(String.init).filter {
            $0.contains("[PROBE]") || $0.contains("[TIER2]") || $0.contains("[ALIAS]") || $0.contains("[SCAN]")
        }
        probeLines = Array(hits.suffix(14)).map { line -> String in
            if line.hasPrefix("["), let close = line.firstIndex(of: "]") {
                return String(line[line.index(after: close)...]).trimmingCharacters(in: .whitespaces)
            }
            return line
        }
    }
}
