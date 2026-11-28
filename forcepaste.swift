import ApplicationServices
import Cocoa

let maxLength = 250

// Prompt for Accessibility access if not already granted
let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
guard AXIsProcessTrustedWithOptions(options) else {
    exit(0)
}

guard let text = NSPasteboard.general.string(forType: .string),
      !text.isEmpty,
      text.count <= maxLength else {
    exit(0)
}

let source = CGEventSource(stateID: .hidSystemState)

// Short pause so focus stays settled on the target input field
usleep(100_000)

func postKey(virtualKey: CGKeyCode, utf16: [UniChar]? = nil) {
    guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: true),
          let keyUp = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: false) else {
        return
    }
    if let chars = utf16 {
        keyDown.keyboardSetUnicodeString(stringLength: chars.count, unicodeString: chars)
        keyUp.keyboardSetUnicodeString(stringLength: chars.count, unicodeString: chars)
    }
    keyDown.post(tap: .cghidEventTap)
    keyUp.post(tap: .cghidEventTap)
    usleep(5_000)
}

for char in text {
    switch char {
    case "\n", "\r":
        postKey(virtualKey: 36) // Return
    case "\t":
        postKey(virtualKey: 48) // Tab
    default:
        let utf16 = Array(String(char).utf16)
        postKey(virtualKey: 0, utf16: utf16)
    }
}