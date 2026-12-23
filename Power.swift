import Foundation

/// Turns lid-closed sleep prevention on and off. The system setting is the source of truth.
final class Power {
    typealias Run = (_ tool: String, _ args: [String]) -> (status: Int32, output: String)

    private let run: Run
    private let keepDisplayOn: (Bool) -> Void
    private var wasOnAC: Bool?

    init(run: @escaping Run, keepDisplayOn: @escaping (Bool) -> Void) {
        self.run = run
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

    /// On when plugged in, off on battery. Acts only at launch and when the power source changes,
    /// so a manual switch lasts until the next plug or unplug.
    func follow(onAC: Bool) {
        guard onAC != wasOnAC else { return }
        wasOnAC = onAC
        _ = set(onAC)
    }

    @discardableResult
    func sync() -> Bool {
        let on = isOn
        keepDisplayOn(on)
        return on
    }
}
