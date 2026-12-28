//
//  PenumbraToolbox.swift
//  Penumbra
//
//  Tool list. Each row opens the existing UIKit screen through
//  PenumbraToolboxBridge.
//

import SwiftUI
import UIKit

enum PenumbraTool: String, CaseIterable, Identifiable {
    case files
    case processes
    case cleaner
    case sysinfo
    case daemons

    var id: String { rawValue }

    var title: String {
        switch self {
        case .files:     return PenumbraL10n.t("File Browser", "文件浏览器")
        case .processes: return PenumbraL10n.t("Process Viewer", "进程查看器")
        case .cleaner:   return PenumbraL10n.t("System Cleanup", "系统清理")
        case .sysinfo:   return PenumbraL10n.t("System Info", "系统信息")
        case .daemons:   return PenumbraL10n.t("Daemon Manager", "守护进程管理")
        }
    }

    var symbol: String {
        switch self {
        case .files:     return "folder"
        case .processes: return "list.bullet.rectangle"
        case .cleaner:   return "trash"
        case .sysinfo:   return "info.circle"
        case .daemons:   return "gearshape.2"
        }
    }
}

struct PenumbraLegacyPresentation: Identifiable {
    let id = UUID()
    let controller: UIViewController
}

struct PenumbraToolboxView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var presentedTool: PenumbraTool?
    @State private var legacyPresentation: PenumbraLegacyPresentation?
    @State private var legacyAvailable = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(PenumbraTool.allCases) { tool in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            presentedTool = tool
                        } label: {
                            Label(tool.title, systemImage: tool.symbol)
                        }
                        .foregroundStyle(.primary)
                    }
                } header: {
                    Text(PenumbraL10n.t("Tools", "工具"))
                } footer: {
                    Text(PenumbraL10n.t(
                        "Some tools need an active kernel session. Process Viewer works without one.",
                        "部分工具需要先激活内核会话；进程查看器无需激活即可使用。"))
                }

                if legacyAvailable {
                    Section {
                        Button {
                            openLegacy()
                        } label: {
                            Label(PenumbraL10n.t("Tweaks, Packages & Settings",
                                                  "插件、软件包与设置"),
                                  systemImage: "slider.horizontal.3")
                        }
                        .foregroundStyle(.primary)
                    } footer: {
                        Text(PenumbraL10n.t(
                            "Opens the Cyanide package and tweak screens.",
                            "打开 Cyanide 的软件包与插件界面。"))
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(PenumbraL10n.t("Tools", "工具"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(PenumbraL10n.t("Done", "完成")) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                legacyAvailable = PenumbraToolboxBridge.legacyRootViewController() != nil
            }
            .fullScreenCover(item: $presentedTool) { tool in
                PenumbraToolCover(tool: tool)
            }
            .fullScreenCover(item: $legacyPresentation) { item in
                PenumbraToolHost(legacyController: item.controller)
            }
        }
    }

    private func openLegacy() {
        guard let legacy = PenumbraToolboxBridge.legacyRootViewController() else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        legacyPresentation = PenumbraLegacyPresentation(controller: legacy)
    }
}

/// Hosts a tool screen with a Done bar drawn by SwiftUI below it.
///
/// The bar lives outside the UIKit hierarchy, so a tool screen that rewrites
/// its navigation items cannot remove the way out.
struct PenumbraToolCover: View {
    let tool: PenumbraTool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            PenumbraToolHost(tool: tool)
            Divider()
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                dismiss()
            } label: {
                Text(PenumbraL10n.t("Done", "完成"))
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }
}

/// Presents a tool screen (or the legacy tab UI) inside a navigation
/// controller. The tool's own pushes keep working because it is the root of
/// this navigation stack.
struct PenumbraToolHost: UIViewControllerRepresentable {
    let tool: PenumbraTool?
    let legacyController: UIViewController?

    init(tool: PenumbraTool) {
        self.tool = tool
        self.legacyController = nil
    }

    init(legacyController: UIViewController) {
        self.tool = nil
        self.legacyController = legacyController
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let root: UIViewController?
        if let tool = tool {
            root = PenumbraToolboxBridge.makeToolViewController(forIdentifier: tool.rawValue)
        } else {
            root = legacyController
        }
        guard let root = root else { return UIViewController() }

        if legacyController != nil {
            root.title = PenumbraL10n.t("Tweaks & Packages", "插件与软件包")
        }

        let nav = UINavigationController(rootViewController: root)
        if legacyController != nil {
            // The legacy tab UI brings its own tab bar and per-tab navigation
            // bars, so hide this outer bar instead of stacking two of them.
            nav.setNavigationBarHidden(true, animated: false)
        }

        root.loadViewIfNeeded()
        if legacyController != nil {
            // MainTabBarController installs a Done button on each tab's
            // navigation bar instead of relying on the outer one.
            PenumbraToolboxBridge.setCloseToolboxHandler({ [weak nav] in
                nav?.dismiss(animated: true)
            }, onLegacyRootViewController: root)
        }
        return nav
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
