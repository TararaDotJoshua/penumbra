//
//  PenumbraHome.swift
//  Penumbra — Quasi-Jailbreak control panel
//
//  unc0ver-style home: one big glass "Activate" dial, pixel-art iconography,
//  liquid-glass cards and a live console. All behaviour stays in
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
let penumbraTeal = Color(red: 0.36, green: 0.90, blue: 0.84)
let penumbraViolet = Color(red: 0.62, green: 0.48, blue: 1.0)
let penumbraDanger = Color(red: 0.98, green: 0.45, blue: 0.44)
let penumbraCanvas = Color(red: 0.020, green: 0.026, blue: 0.048)
let penumbraCard = Color.white.opacity(0.06)
let penumbraHairline = Color.white.opacity(0.12)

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
        if lines.count > 140 { lines.removeFirst(lines.count - 140) }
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

// MARK: - Pixel art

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
                                      width: cell + 0.4, height: cell + 0.4)
                    context.fill(Path(rect), with: .color(col))
                }
            }
        }
        .drawingGroup()
    }
}

enum PixelIcon {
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

// MARK: - Background

struct PenumbraBackdrop: View {
    var body: some View {
        ZStack {
            penumbraCanvas.ignoresSafeArea()

            // Liquid-glass colour orbs
            Circle()
                .fill(penumbraAccent.opacity(0.30))
                .frame(width: 380, height: 380)
                .blur(radius: 110)
                .offset(x: -130, y: -300)
            Circle()
                .fill(penumbraViolet.opacity(0.26))
                .frame(width: 360, height: 360)
                .blur(radius: 120)
                .offset(x: 150, y: -140)
            Circle()
                .fill(penumbraTeal.opacity(0.18))
                .frame(width: 420, height: 420)
                .blur(radius: 130)
                .offset(x: -60, y: 360)

            // Faint pixel grid
            Canvas { context, size in
                let step: CGFloat = 22
                let dot: CGFloat = 1.2
                var y: CGFloat = 0
                while y < size.height {
                    var x: CGFloat = 0
                    while x < size.width {
                        let r = CGRect(x: x, y: y, width: dot, height: dot)
                        context.fill(Path(r), with: .color(.white.opacity(0.055)))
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
    var onTap: () -> Void

    var ringA: Color { active ? penumbraAccent : (busy ? penumbraTeal : penumbraViolet) }
    var ringB: Color { active ? penumbraTeal : (busy ? penumbraAccent : penumbraAccent) }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Outer glow
                Circle()
                    .fill(ringA.opacity(active || busy ? 0.32 : 0.14))
                    .frame(width: 244, height: 244)
                    .blur(radius: 34)

                // Glass plate
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 226, height: 226)
                    .overlay(
                        Circle().stroke(
                            LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.06), .white.opacity(0.18)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                    )
                    .shadow(color: .black.opacity(0.45), radius: 24, x: 0, y: 16)

                // Track
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 9)
                    .frame(width: 200, height: 200)

                // Progress ring
                Circle()
                    .trim(from: 0, to: busy ? 0.72 : (active ? 1.0 : 0.24))
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: busy
                                ? [ringA.opacity(0.15), ringA, ringB, ringA.opacity(0.15)]
                                : [ringA, ringB, ringA]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(busy ? 360 : -90))
                    .frame(width: 200, height: 200)
                    .shadow(color: ringA.opacity(active || busy ? 0.65 : 0.25), radius: 14)
                    .animation(busy
                               ? .linear(duration: 1.1).repeatForever(autoreverses: false)
                               : .spring(response: 0.55, dampingFraction: 0.75),
                               value: busy)
                    .animation(.spring(response: 0.55, dampingFraction: 0.75), value: active)

                // Inner core
                Circle()
                    .fill(
                        RadialGradient(
                            colors: active
                                ? [penumbraAccent.opacity(0.30), Color(red: 0.08, green: 0.06, blue: 0.03)]
                                : [Color.white.opacity(0.09), Color(red: 0.04, green: 0.045, blue: 0.07)],
                            center: .topLeading, startRadius: 8, endRadius: 120
                        )
                    )
                    .frame(width: 170, height: 170)
                    .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 0.8))

                VStack(spacing: 10) {
                    PixelArt(rows: PixelIcon.logo,
                             palette: ["#": active ? penumbraAccent : Color.white.opacity(0.85),
                                       "+": penumbraTeal])
                        .frame(width: 54, height: 54)
                        .shadow(color: (active ? penumbraAccent : penumbraTeal).opacity(0.55), radius: 10)
                    Text(stateLabel)
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .tracking(3.5)
                        .foregroundStyle(active ? penumbraAccent : Color.white.opacity(0.65))
                    Text(tapHint)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(1.6)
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
        return active ? PenumbraL10n.t("TAP TO RE-RUN", "点击重新运行")
                      : PenumbraL10n.t("TAP TO ACTIVATE", "点击启用")
    }
}

// MARK: - Glass metric tile

struct PenumbraMetricTile: View {
    let label: String
    let value: String
    var mono: Bool = false
    var tint: Color = .white.opacity(0.55)

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Rectangle().fill(tint).frame(width: 5, height: 5)
                Text(label.uppercased())
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .tracking(1.6)
                    .foregroundStyle(.white.opacity(0.42))
            }
            Text(value)
                .font(mono
                      ? .system(size: 12, weight: .semibold, design: .monospaced)
                      : .system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .liquidGlass(cornerRadius: 20)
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
            HStack(spacing: 8) {
                PixelArt(rows: pixel, palette: PixelIcon.palette(tint))
                    .frame(width: 15, height: 15)
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(0.6)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .foregroundStyle(tint)
            .liquidGlass(cornerRadius: 18)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Section header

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
    @State private var appeared = false

    var body: some View {
        ZStack(alignment: .bottom) {
            PenumbraBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    PenumbraHeroDial(active: model.active, busy: model.busy) {
                        model.activate()
                    }
                    .padding(.top, 4)
                    statusLine
                    metrics
                    actions
                    console
                    Spacer(minLength: 92)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
            }

            dock
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { appeared = true }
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

    // MARK: header

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 50, height: 50)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .stroke(Color.white.opacity(0.30), lineWidth: 0.8)
                    )
                    .shadow(color: penumbraAccent.opacity(0.35), radius: 12, x: 0, y: 4)
                PixelArt(rows: PixelIcon.logo,
                         palette: ["#": penumbraAccent, "+": penumbraTeal])
                    .frame(width: 30, height: 30)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("PENUMBRA")
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .tracking(4.5)
                    .foregroundStyle(
                        LinearGradient(colors: [.white, penumbraAccent],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                Text(PenumbraL10n.t("QUASI-JAILBREAK · iOS 27", "准越狱 · iOS 27"))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .tracking(1.8)
                    .foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            statusChip
        }
        .padding(.top, 6)
    }

    private var statusChip: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(model.busy ? penumbraTeal : (model.active ? penumbraAccent : Color.white.opacity(0.35)))
                .frame(width: 7, height: 7)
                .shadow(color: (model.active ? penumbraAccent : penumbraTeal).opacity(0.8), radius: 4)
            Text(model.busy ? "BUSY" : (model.active ? "LIVE" : "IDLE"))
                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .liquidGlass(cornerRadius: 14)
    }

    // MARK: status

    private var statusLine: some View {
        Text(statusText)
            .font(.system(size: 13, weight: .semibold, design: .monospaced))
            .tracking(0.3)
            .foregroundStyle(statusColor)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 6)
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
        if !model.hasProfile { return penumbraGold }
        return .white.opacity(0.58)
    }

    private let penumbraGold = Color(red: 0.95, green: 0.66, blue: 0.34)

    // MARK: metrics

    private var metrics: some View {
        VStack(alignment: .leading, spacing: 10) {
            PenumbraSectionLabel(en: "SYSTEM", zh: "系统")
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
            ], spacing: 10) {
                PenumbraMetricTile(label: PenumbraL10n.t("Device", "设备"),
                                   value: model.machine)
                PenumbraMetricTile(label: "Build", value: model.build)
                PenumbraMetricTile(label: "Profile",
                                   value: model.hasProfile
                                       ? PenumbraL10n.t("MATCHED", "命中")
                                       : PenumbraL10n.t("MISSING", "未命中"),
                                   tint: model.hasProfile ? penumbraTeal : penumbraDanger)
                PenumbraMetricTile(label: PenumbraL10n.t("Window", "窗口"),
                                   value: model.vulnerable ? "27.0–27.2.1"
                                       : PenumbraL10n.t("unsupported", "不支持"),
                                   tint: model.vulnerable ? penumbraTeal : penumbraDanger)
                PenumbraMetricTile(label: "kernel_base", value: model.kernelBase, mono: true)
                PenumbraMetricTile(label: "kernel_slide", value: model.kernelSlide, mono: true)
            }
        }
    }

    // MARK: actions

    private var actions: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                PenumbraGlassButton(title: PenumbraL10n.t("INJECT", "应用注入"),
                                    pixel: PixelIcon.tweaks, tint: penumbraTeal) {
                    model.inject()
                }
                PenumbraGlassButton(title: PenumbraL10n.t("CLOSE", "关闭会话"),
                                    pixel: PixelIcon.home, tint: penumbraDanger) {
                    model.deactivate()
                }
            }
            HStack(spacing: 10) {
                PixelArt(rows: PixelIcon.umbra, palette: PixelIcon.palette(penumbraViolet))
                    .frame(width: 14, height: 14)
                Text(PenumbraL10n.t("Auto-activate on launch", "启动时自动激活"))
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.72))
                Spacer()
                Toggle("", isOn: Binding(get: { model.autoActivate },
                                         set: { model.setAuto($0) }))
                    .labelsHidden()
                    .tint(penumbraAccent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .liquidGlass(cornerRadius: 18)
        }
    }

    // MARK: console

    private var console: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 7) {
                Rectangle().fill(penumbraAccent).frame(width: 6, height: 6)
                Text(PenumbraL10n.t("CONSOLE", "控制台"))
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(2.4)
                    .foregroundStyle(penumbraAccent.opacity(0.9))
                Spacer()
                Text("\(model.lines.count)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.35))
            }
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 3) {
                        if model.lines.isEmpty {
                            Text(PenumbraL10n.t("> awaiting activation", "> 等待启用"))
                                .font(.system(size: 10.5, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.32))
                        }
                        ForEach(Array(model.lines.enumerated()), id: \.offset) { index, line in
                            Text(line)
                                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(lineColor(line))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id(index)
                        }
                    }
                    .padding(.trailing, 3)
                }
                .frame(height: 150)
                .onChange(of: model.lines.count) { _ in
                    if let last = model.lines.indices.last {
                        proxy.scrollTo(last, anchor: .bottom)
                    }
                }
            }
        }
        .padding(14)
        .liquidGlass(cornerRadius: 22)
    }

    private func lineColor(_ line: String) -> Color {
        let up = line.uppercased()
        if up.contains("FAIL") || up.contains("ERROR") || up.contains("PANIC") { return penumbraDanger }
        if up.contains("PASS") || up.contains("READY") || up.contains("DONE") { return penumbraTeal }
        if line.contains("[PROBE]") || up.contains("SPTM") { return penumbraAccent.opacity(0.92) }
        return .white.opacity(0.72)
    }

    // MARK: dock

    private var dock: some View {
        HStack(spacing: 6) {
            dockItem(title: PenumbraL10n.t("Home", "主页"), icon: PixelIcon.home,
                     tint: penumbraAccent, active: true) { }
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
        .padding(.horizontal, 18)
        .padding(.bottom, 10)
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
            VStack(alignment: .leading, spacing: 3) {
                Text("UMBRA")
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .tracking(4.5)
                    .foregroundStyle(penumbraViolet)
                Text(PenumbraL10n.t("H7-UAT research console · read-only",
                                    "H7-UAT 研究控制台 · 只读"))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .tracking(1.4)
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
            // strip leading timestamp "[HH:MM:SS.mmm] " for compactness
            if line.hasPrefix("["), let close = line.firstIndex(of: "]") {
                return String(line[line.index(after: close)...]).trimmingCharacters(in: .whitespaces)
            }
            return line
        }
    }
}
