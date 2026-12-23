import Foundation

/// Turns lid-closed sleep prevention on and off. The system setting is the source of truth.
final class Power {
    typealias Run = (_ tool: String, _ args: [String]) -> (status: Int32, output: String)

    private let run: Run
    private let defaults: UserDefaults
    private let keepDisplayOn: (Bool) -> Void
    private let marker = "wasOn"

    init(run: @escaping Run, defaults: UserDefaults, keepDisplayOn: @escaping (Bool) -> Void) {
        self.run = run
        self.defaults = defaults
        self.keepDisplayOn = keepDisplayOn
    }

    var isOn: Bool {
        run("/usr/bin/pmset", ["-g"]).output.split(separator: "\n").contains {
            $0.split(whereSeparator: \.isWhitespace) == ["SleepDisabled", "1"]
        }
    }

    /// Returns false if the setting could not be changed.
    func set(_ on: Bool) -> Bool {
        // These arguments must match the rule in setup.sh exactly.
        let result = run("/usr/bin/sudo", ["-n", "/usr/bin/pmset", "-a", "disablesleep", on ? "1" : "0"])
        sync()
        return result.status == 0
    }

    /// The marker is only still set at launch if the app died while on, so undo that.
    /// If something else turned the setting on, leave it alone and show it as on.
    func launch() {
        if defaults.bool(forKey: marker), isOn { _ = set(false) }
        sync()
    }

    @discardableResult
    func sync() -> Bool {
        let on = isOn
        defaults.set(on, forKey: marker)
        keepDisplayOn(on)
        return on
    }
}
