// display-watch: reports whether an external display is connected, or runs a
// command whenever the display configuration changes.
//
//   display-watch --class           print "external" or "builtin"
//   display-watch COMMAND [ARG...]  run COMMAND now and after every change
//
// chezmoi compiles this file to ~/.local/libexec/display-watch.

import AppKit
import CoreGraphics

func hasExternalDisplay() -> Bool {
    var count: UInt32 = 0
    guard CGGetOnlineDisplayList(0, nil, &count) == .success, count > 0 else { return false }
    var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
    guard CGGetOnlineDisplayList(count, &displays, &count) == .success else { return false }
    return displays.prefix(Int(count)).contains { CGDisplayIsBuiltin($0) == 0 }
}

@MainActor
final class Watcher {
    private let command: [String]
    private var running: Process?
    private var pending: Task<Void, Never>?

    init(command: [String]) {
        self.command = command
    }

    func run() {
        if let running, running.isRunning {
            schedule()
            return
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: command[0])
        process.arguments = Array(command.dropFirst())
        do {
            try process.run()
            running = process
        } catch {
            FileHandle.standardError.write(Data("display-watch: \(command[0]): \(error)\n".utf8))
        }
    }

    // Displays report several changes while they connect, so wait for them to settle.
    func schedule() {
        pending?.cancel()
        pending = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            self?.run()
        }
    }
}

@main
enum DisplayWatch {
    @MainActor
    static func main() {
        let arguments = Array(CommandLine.arguments.dropFirst())

        guard let first = arguments.first, first != "-h", first != "--help" else {
            FileHandle.standardError.write(Data("usage: display-watch --class | COMMAND [ARG...]\n".utf8))
            exit(64)
        }

        if first == "--class" {
            print(hasExternalDisplay() ? "external" : "builtin")
            exit(0)
        }

        // CGDisplayRegisterReconfigurationCallback never fires in a background
        // agent, but AppKit's screen notification does. The prohibited
        // activation policy keeps the process out of the Dock and the menu bar.
        let watcher = Watcher(command: arguments)
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated { watcher.schedule() }
        }

        watcher.run()
        app.run()
    }
}
