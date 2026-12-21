import AppKit
import Foundation

final class Receiver: NSObject, NSApplicationDelegate {
    func application(_ application: NSApplication, open urls: [URL]) {
        defer { application.terminate(nil) }
        guard urls.count == 1, urls[0].scheme == "rex-codex-nvim" else { return }

        guard let executable = Bundle.main.url(forAuxiliaryExecutable: "codex-rex") else {
            showError("The Codex link helper is missing. Reinstall Rex Codex Link.")
            return
        }
        let child = Process()
        child.executableURL = executable
        child.arguments = ["--open-link", urls[0].absoluteString]
        let stderr = Pipe()
        child.standardError = stderr
        do {
            try child.run()
            let errors = stderr.fileHandleForReading.readDataToEndOfFile()
            child.waitUntilExit()
            if child.terminationStatus != 0 {
                showError(String(decoding: errors, as: UTF8.self))
            }
        } catch {
            showError(error.localizedDescription)
        }
    }

    private func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "Could not open the Codex file in Neovim"
        alert.informativeText = message
        alert.runModal()
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let receiver = Receiver()
app.delegate = receiver
app.run()
