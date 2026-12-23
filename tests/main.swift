import Foundation

// Runs Power against a fake pmset, so the real sleep setting is never touched.
var failures = 0
func check(_ ok: Bool, _ name: String) { print(ok ? "ok   " : "FAIL ", name); if !ok { failures += 1 } }

func scenario(system: Bool, allowed: Bool = true,
              _ body: (Power, () -> (system: Bool, display: Bool, calls: [[String]])) -> Void) {
    var system = system, display = false, calls: [[String]] = []
    let power = Power(run: { tool, args in
        if tool == "/usr/bin/pmset" { return (0, " SleepDisabled\t\t\(system ? 1 : 0)\n displaysleep         10\n") }
        calls.append([tool] + args)
        guard allowed else { return (1, "") }
        system = args.last == "1"
        return (0, "")
    }, keepDisplayOn: { display = $0 })
    body(power, { (system, display, calls) })
}

scenario(system: false) { p, s in
    p.launch()
    check(s().system && s().display, "launch (such as after a restart) turns it on")
}
scenario(system: true) { p, s in
    p.launch(); check(s().system && s().display, "launch when already on stays on")
}
scenario(system: false) { p, s in
    check(p.set(true) && s().system && s().display, "on: sleep disabled, display kept on")
    check(s().calls.last! == ["/usr/bin/sudo", "-n", "/usr/bin/pmset", "-a", "disablesleep", "1"], "on: exact allowed command")
    check(p.set(false) && !s().system && !s().display, "off: everything undone")
    check(s().calls.last! == ["/usr/bin/sudo", "-n", "/usr/bin/pmset", "-a", "disablesleep", "0"], "off: exact allowed command")
    p.sync(); check(!s().system && !s().display, "off: stays off while running")
}
scenario(system: false, allowed: false) { p, s in
    p.launch(); check(!p.isOn && !s().display, "launch without permission stays off")
    check(!p.set(true) && !s().display, "no permission: reports failure and stays off")
}
exit(failures == 0 ? 0 : 1)
