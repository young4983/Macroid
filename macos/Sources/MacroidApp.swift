import AppKit
import ServiceManagement
import SwiftUI

@MainActor enum ApplicationIcon {
    // Load the shipped artwork directly; Launch Services may retain an icon from an older build.
    static let image: NSImage = {
        if let url = Bundle.main.url(forResource: "Macroid", withExtension: "icns"),
           let image = NSImage(contentsOf: url) { return image }
        return NSApplication.shared.applicationIconImage
    }()
}

@main struct MacroidApp: App {
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var model = AppModel.shared
    @StateObject private var language = LanguageSettings.shared
    var body: some Scene {
        Window("Macroid", id: "main") { MainView(model: model).environment(\.locale, L10n.locale) }.defaultSize(width: 392, height: 690)
            .windowStyle(.hiddenTitleBar).windowResizability(.contentSize)
            .commands {
                CommandGroup(replacing: .newItem) { }
                CommandMenu(L("设备")) {
                    Button(L("刷新设备")) { Task { await model.refresh() } }.keyboardShortcut("r", modifiers: .command)
                    Button(L("手机屏幕")) { model.open() }.disabled(!model.connected)
                    Button(L("断开连接")) { Task { await model.disconnect() } }.disabled(!model.connected)
                }
            }
        MenuBarExtra {
            StatusMenu(model: model).environment(\.locale, L10n.locale)
        } label: {
            Image(nsImage: StatusMenu.icon).accessibilityLabel("Macroid")
        }.menuBarExtraStyle(.menu)
        Settings {
            VStack(alignment: .leading, spacing: 16) {
                LanguagePicker()
                LoginItemToggle()
                Divider()
                Text(L("ADB 工具")).font(.headline)
                Text(L("优先使用你选择的 adb，其次使用应用内置版本。重新连接后生效。")).font(.callout).foregroundStyle(.secondary)
                HStack { Button(L("选择 adb…")) { model.chooseADB() }; Button(L("恢复内置版本")) { UserDefaults.standard.removeObject(forKey: "adbPath") } }
            }.padding(24).frame(width: 460).environment(\.locale, L10n.locale)
        }
    }
}

@MainActor private final class LoginItemSettings: ObservableObject {
    static let shared = LoginItemSettings()
    private let service = SMAppService.mainApp
    @Published private(set) var status = SMAppService.mainApp.status
    @Published private(set) var error: String?

    func refresh() { status = service.status }

    func setEnabled(_ enabled: Bool) {
        error = nil
        defer { refresh() }
        do {
            if enabled { try service.register() }
            else { try service.unregister() }
        } catch { self.error = error.localizedDescription }
    }
}

struct LoginItemToggle: View {
    @ObservedObject private var settings = LoginItemSettings.shared

    var body: some View {
        Toggle(L("登录时启动 Macroid"), isOn: Binding(
            get: { settings.status == .enabled || settings.status == .requiresApproval },
            set: { settings.setEnabled($0) }
        ))
        if settings.status == .requiresApproval {
            Button(L("打开系统登录项设置…")) { SMAppService.openSystemSettingsLoginItems() }
            Text(L("请在系统设置的登录项中允许 Macroid 启动。"))
                .font(.caption).foregroundStyle(.secondary)
        }
        if let error = settings.error {
            Text(L("无法更新登录项：%1$@", error))
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    private var deviceRefreshTask: Task<Void, Never>?
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.applicationIconImage = ApplicationIcon.image
        // Device discovery must outlive the main panel so the menu remains useful after closing it.
        deviceRefreshTask = Task {
            await AppModel.shared.refresh()
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 3_000_000_000) } catch { break }
                await AppModel.shared.refresh(silent: true)
            }
        }
        IntegrationHarness.runIfRequested()
    }
    func applicationDidBecomeActive(_ notification: Notification) { LoginItemSettings.shared.refresh() }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func applicationWillTerminate(_ notification: Notification) { deviceRefreshTask?.cancel() }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard AppModel.shared.connected || AppModel.shared.connecting else { return .terminateNow }
        Task { await AppModel.shared.disconnect(); sender.reply(toApplicationShouldTerminate: true) }
        return .terminateLater
    }
}
