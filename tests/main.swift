import Foundation

// Runs Power against a fake pmset, so the real sleep setting is never touched.
let suite = "LunaccinoTests"
var failures = 0
func check(_ ok: Bool, _ name: String) { print(ok ? "ok   " : "FAIL ", name); if !ok { failures += 1 } }

func scenario(system: Bool, wasOn: Bool = false, allowed: Bool = true,
              _ body: (Power, UserDefaults, () -> (system: Bool, display: Bool, calls: [[String]])) -> Void) {
    let defaults = UserDefaults(suiteName: suite)!
    defaults.removePersistentDomain(forName: suite)
    defaults.set(wasOn, forKey: "wasOn")
    var system = system, display = false, calls: [[String]] = []
    let power = Power(run: { tool, args in
        if tool == "/usr/bin/pmset" { return (0, " SleepDisabled\t\t\(system ? 1 : 0)\n displaysleep         10\n") }
        calls.append([tool] + args)
        guard allowed else { return (1, "") }
        system = args.last == "1"
        return (0, "")
    }, defaults: defaults, keepDisplayOn: { display = $0 })
    body(power, defaults, { (system, display, calls) })
    defaults.removePersistentDomain(forName: suite)
}

scenario(system: false) { p, d, s in
    p.launch()
    check(!p.isOn && !s().display && s().calls.isEmpty, "starts off and changes nothing")
    check(p.set(true) && s().system && s().display && d.bool(forKey: "wasOn"), "on: sleep disabled, display kept on")
    check(s().calls.last! == ["/usr/bin/sudo", "-n", "/usr/bin/pmset", "-a", "disablesleep", "1"], "on: exact allowed command")
    check(p.set(false) && !s().system && !s().display && !d.bool(forKey: "wasOn"), "off: everything undone")
    check(s().calls.last! == ["/usr/bin/sudo", "-n", "/usr/bin/pmset", "-a", "disablesleep", "0"], "off: exact allowed command")
}
scenario(system: true, wasOn: true) { p, _, s in
    p.launch(); check(!s().system && !s().display, "leftover from a crash is turned off at launch")
}
scenario(system: true) { p, _, s in
    p.launch(); check(s().system && s().display && s().calls.isEmpty, "setting turned on elsewhere is kept and shown as on")
}
scenario(system: false, wasOn: true) { p, d, _ in
    p.launch(); check(!d.bool(forKey: "wasOn"), "marker is cleared after a reboot")
}
scenario(system: false, allowed: false) { p, _, s in
    check(!p.set(true) && !s().display, "no permission: reports failure and stays off")
}
exit(failures == 0 ? 0 : 1)
