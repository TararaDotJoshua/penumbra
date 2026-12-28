//
//  PenumbraHome.swift
//  Penumbra
//
//  Home screen: kernel session controls, kernel details, tools and log.
//

import SwiftUI
import UIKit
import Combine

@objc(PenumbraHomeHost)
final class PenumbraHomeHost: NSObject {
    @objc static func makeViewController() -> UIViewController {
        let host = UIHostingController(rootView: PenumbraHomeView())
        host.modalPresentationStyle = .fullScreen
        return host
    }
}

enum PenumbraL10n {
    static let isChinese: Bool = {
        let lang = (Locale.preferredLanguages.first ?? "en").lowercased()
        return lang.hasPrefix("zh")
    }()

    static func t(_ en: String, _ zh: String) -> String {
        isChinese ? zh : en
    }
}

final class PenumbraModel: ObservableObject {
    @Published var active = false
    @Published var busy = false
    @Published var supported = true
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
        supported = PenumbraManager.isVulnerableIOS()
        hasProfile = PenumbraManager.matchedProfile() != nil
        active = PenumbraManager.isActivated()
        kernelBase = PenumbraManager.kernelBaseText()
        kernelSlide = PenumbraManager.kernelSlideText()
        autoActivate = PenumbraManager.autoActivate()
    }

    func append(_ text: String) {
        for part in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(part)
            if !line.isEmpty { lines.append(line) }
        }
        if lines.count > 200 {
            lines.removeFirst(lines.count - 200)
        }
    }

    func clearLog() {
        lines.removeAll()
    }

    func activate() {
        guard !busy else { return }
        busy = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        append(PenumbraL10n.t("Activating kernel access…", "正在激活内核访问…"))
        PenumbraManager.activate(progress: { [weak self] line in
            DispatchQueue.main.async { self?.append(line) }
        }, completion: { [weak self] ok, message in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.busy = false
                if !message.isEmpty { self.append(message) }
                self.refresh()
                UINotificationFeedbackGenerator()
                    .notificationOccurred(ok ? .success : .error)
            }
        })
    }

    func applyTweaks() {
        guard active else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        PenumbraManager.applyInjection { [weak self] message in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if !message.isEmpty { self.append(message) }
                self.refresh()
            }
        }
    }

    func deactivate() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        PenumbraManager.deactivate()
        append(PenumbraL10n.t("Closing the session…", "正在关闭会话…"))
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            self.refresh()
            self.append(PenumbraL10n.t("Session closed.", "会话已关闭。"))
        }
    }

    func setAuto(_ on: Bool) {
        autoActivate = on
        PenumbraManager.setAutoActivate(on)
    }
}

struct PenumbraHomeView: View {
    @StateObject private var model = PenumbraModel()
    @State private var showToolbox = false
    @State private var legacyPresentation: PenumbraLegacyPresentation?

    var body: some View {
        NavigationStack {
            List {
                deviceSection
                sessionSection
                if model.active {
                    kernelSection
                }
                manageSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Penumbra")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        PenumbraLogView(model: model)
                    } label: {
                        Text(PenumbraL10n.t("Log", "日志"))
                    }
                }
            }
            .fullScreenCover(isPresented: $showToolbox) {
                PenumbraToolboxView()
            }
            .fullScreenCover(item: $legacyPresentation) { item in
                PenumbraToolHost(legacyController: item.controller)
            }
            .onAppear { model.refresh() }
            .onReceive(NotificationCenter.default.publisher(
                for: NSNotification.Name.PenumbraManagerAutoActivateDidFinish)) { note in
                if let message = note.userInfo?["message"] as? String, !message.isEmpty {
                    model.append(message)
                }
                model.refresh()
            }
        }
    }

    // MARK: Sections

    private var deviceSection: some View {
        Section {
            LabeledContent(PenumbraL10n.t("Device", "设备"), value: model.machine)
            LabeledContent(PenumbraL10n.t("iOS build", "系统版本"), value: model.build)
            LabeledContent(PenumbraL10n.t("Kernel access", "内核访问")) {
                Text(model.active
                     ? PenumbraL10n.t("Active", "已激活")
                     : PenumbraL10n.t("Inactive", "未激活"))
                    .foregroundStyle(model.active ? .green : .secondary)
            }
            if let note = compatibilityNote {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var sessionSection: some View {
        Section {
            Button {
                model.activate()
            } label: {
                HStack {
                    Label(model.active
                          ? PenumbraL10n.t("Activate Again", "重新激活")
                          : PenumbraL10n.t("Activate", "激活"),
                          systemImage: "bolt.shield")
                    Spacer()
                    if model.busy {
                        ProgressView()
                    }
                }
            }
            .disabled(model.busy || !model.supported || !model.hasProfile)

            Button {
                model.applyTweaks()
            } label: {
                Label(PenumbraL10n.t("Apply Tweaks", "应用已启用的插件"),
                      systemImage: "wand.and.stars")
            }
            .disabled(model.busy || !model.active)

            Button(role: .destructive) {
                model.deactivate()
            } label: {
                Label(PenumbraL10n.t("Close Session", "关闭会话"),
                      systemImage: "xmark.circle")
            }
            .disabled(model.busy)

            Toggle(PenumbraL10n.t("Activate on Launch", "启动时自动激活"),
                   isOn: Binding(get: { model.autoActivate },
                                 set: { model.setAuto($0) }))
        } header: {
            Text(PenumbraL10n.t("Session", "会话"))
        } footer: {
            Text(PenumbraL10n.t(
                "Kernel access lasts until you close the session or restart the device.",
                "内核访问持续到关闭会话或重启设备为止。"))
        }
    }

    private var kernelSection: some View {
        Section {
            LabeledContent(PenumbraL10n.t("Base", "内核基址"), value: model.kernelBase)
            LabeledContent(PenumbraL10n.t("Slide", "KASLR 偏移"), value: model.kernelSlide)
        } header: {
            Text(PenumbraL10n.t("Kernel", "内核"))
        }
    }

    private var manageSection: some View {
        Section {
            Button {
                showToolbox = true
            } label: {
                Label(PenumbraL10n.t("Tools", "工具"),
                      systemImage: "wrench.and.screwdriver")
            }

            Button {
                openTweaks()
            } label: {
                Label(PenumbraL10n.t("Tweaks & Packages", "插件与软件包"),
                      systemImage: "shippingbox")
            }
        } header: {
            Text(PenumbraL10n.t("Manage", "管理"))
        }
    }

    private var compatibilityNote: String? {
        if !model.supported {
            return PenumbraL10n.t(
                "This iOS version is not supported. Penumbra needs iOS 27.0–27.2.1.",
                "此系统版本不受支持，需要 iOS 27.0–27.2.1。")
        }
        if !model.hasProfile {
            return PenumbraL10n.t(
                "No kernel profile for \(model.machine) on build \(model.build).",
                "缺少 \(model.machine) / \(model.build) 的内核 profile。")
        }
        return nil
    }

    private func openTweaks() {
        guard let legacy = PenumbraToolboxBridge.legacyRootViewController() else {
            model.append(PenumbraL10n.t("The tweak panel is not available right now.",
                                        "当前无法打开插件界面。"))
            return
        }
        legacyPresentation = PenumbraLegacyPresentation(controller: legacy)
    }
}

struct PenumbraLogView: View {
    @ObservedObject var model: PenumbraModel

    var body: some View {
        ScrollViewReader { proxy in
            List {
                if model.lines.isEmpty {
                    Text(PenumbraL10n.t("No output yet.", "暂无输出。"))
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(model.lines.enumerated()), id: \.offset) { index, line in
                    Text(line)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(lineColor(line))
                        .textSelection(.enabled)
                        .id(index)
                }
            }
            .listStyle(.plain)
            .navigationTitle(PenumbraL10n.t("Log", "日志"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(PenumbraL10n.t("Clear", "清空")) {
                        model.clearLog()
                    }
                    .disabled(model.lines.isEmpty)
                }
            }
            .onChange(of: model.lines) { lines in
                guard let last = lines.indices.last else { return }
                proxy.scrollTo(last, anchor: .bottom)
            }
        }
    }

    private func lineColor(_ line: String) -> Color {
        let upper = line.uppercased()
        if line.hasPrefix("[-]") || upper.contains("FAIL") || upper.contains("ERROR") {
            return .red
        }
        if line.hasPrefix("[+]") || upper.contains("PASS") || upper.contains("READY") {
            return .green
        }
        return .primary
    }
}
