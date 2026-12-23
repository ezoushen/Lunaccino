import AppKit
import IOKit.ps
import IOKit.pwr_mgt
import ServiceManagement

func runTool(_ tool: String, _ args: [String]) -> (status: Int32, output: String) {
    let process = Process(), pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: tool)
    process.arguments = args
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    process.standardInput = FileHandle.nullDevice
    do { try process.run() } catch { return (-1, "") }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus, String(decoding: data, as: UTF8.self))
}

var displayAssertion = IOPMAssertionID(0)
func keepDisplayOn(_ on: Bool) {
    if on, displayAssertion == 0 {
        IOPMAssertionCreateWithName(kIOPMAssertPreventUserIdleDisplaySleep as CFString,
                                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                    "Lunaccino is on" as CFString, &displayAssertion)
    } else if !on, displayAssertion != 0 {
        IOPMAssertionRelease(displayAssertion)
        displayAssertion = 0
    }
}

func isOnAC() -> Bool {
    IOPSGetProvidingPowerSourceType(nil)?.takeUnretainedValue() as String? == kIOPMACPowerKey
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let power = Power(run: runTool, keepDisplayOn: keepDisplayOn)
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let toggleItem = NSMenuItem(title: "Keep awake with lid closed", action: #selector(toggle), keyEquivalent: "")
    let loginItem = NSMenuItem(title: "Open at login", action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        toggleItem.target = self
        menu.addItem(toggleItem)
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Lunaccino", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        refresh()
        let source = IOPSNotificationCreateRunLoopSource({ _ in delegate.refresh() }, nil).takeRetainedValue()
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in self?.refresh() }
    }

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    func refresh() {
        power.follow(onAC: isOnAC())
        let on = power.sync()
        toggleItem.state = on ? .on : .off
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        item.button?.image = NSImage(systemSymbolName: on ? "cup.and.saucer.fill" : "moon.zzz",
                                     accessibilityDescription: on ? "Lunaccino is on" : "Lunaccino is off")
    }

    @objc func toggle() {
        let on = !power.isOn
        if !set(on) { warn("Couldn't turn Lunaccino \(on ? "on" : "off").", "Lunaccino needs an administrator's permission.") }
        refresh()
    }

    /// If permission is missing, macOS asks for the password itself. Lunaccino never sees it.
    func set(_ on: Bool) -> Bool {
        if power.set(on) { return true }
        let script = """
            on run argv
            do shell script "SUDO_USER=" & quoted form of item 1 of argv & " /bin/bash " & quoted form of item 2 of argv ¬
            with prompt "Lunaccino needs permission to change the sleep setting." with administrator privileges
            end run
            """
        let setup = Bundle.main.path(forResource: "setup", ofType: "sh")!
        return runTool("/usr/bin/osascript", ["-e", script, NSUserName(), setup]).status == 0 && power.set(on)
    }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch { warn("Couldn't change Open at login.", error.localizedDescription) }
        refresh()
    }

    func applicationWillTerminate(_ notification: Notification) {
        if power.isOn, !set(false) {
            warn("Your Mac still can't sleep.", "Run this in Terminal: sudo pmset -a disablesleep 0")
        }
    }

    func warn(_ title: String, _ detail: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
