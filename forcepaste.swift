import ApplicationServices
import Carbon.HIToolbox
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

// Map printable US-ASCII characters to (physical keycode, requires Shift)
let asciiKeyMap: [Character: (Int, Bool)] = [
    "a": (kVK_ANSI_A, false), "A": (kVK_ANSI_A, true),
    "b": (kVK_ANSI_B, false), "B": (kVK_ANSI_B, true),
    "c": (kVK_ANSI_C, false), "C": (kVK_ANSI_C, true),
    "d": (kVK_ANSI_D, false), "D": (kVK_ANSI_D, true),
    "e": (kVK_ANSI_E, false), "E": (kVK_ANSI_E, true),
    "f": (kVK_ANSI_F, false), "F": (kVK_ANSI_F, true),
    "g": (kVK_ANSI_G, false), "G": (kVK_ANSI_G, true),
    "h": (kVK_ANSI_H, false), "H": (kVK_ANSI_H, true),
    "i": (kVK_ANSI_I, false), "I": (kVK_ANSI_I, true),
    "j": (kVK_ANSI_J, false), "J": (kVK_ANSI_J, true),
    "k": (kVK_ANSI_K, false), "K": (kVK_ANSI_K, true),
    "l": (kVK_ANSI_L, false), "L": (kVK_ANSI_L, true),
    "m": (kVK_ANSI_M, false), "M": (kVK_ANSI_M, true),
    "n": (kVK_ANSI_N, false), "N": (kVK_ANSI_N, true),
    "o": (kVK_ANSI_O, false), "O": (kVK_ANSI_O, true),
    "p": (kVK_ANSI_P, false), "P": (kVK_ANSI_P, true),
    "q": (kVK_ANSI_Q, false), "Q": (kVK_ANSI_Q, true),
    "r": (kVK_ANSI_R, false), "R": (kVK_ANSI_R, true),
    "s": (kVK_ANSI_S, false), "S": (kVK_ANSI_S, true),
    "t": (kVK_ANSI_T, false), "T": (kVK_ANSI_T, true),
    "u": (kVK_ANSI_U, false), "U": (kVK_ANSI_U, true),
    "v": (kVK_ANSI_V, false), "V": (kVK_ANSI_V, true),
    "w": (kVK_ANSI_W, false), "W": (kVK_ANSI_W, true),
    "x": (kVK_ANSI_X, false), "X": (kVK_ANSI_X, true),
    "y": (kVK_ANSI_Y, false), "Y": (kVK_ANSI_Y, true),
    "z": (kVK_ANSI_Z, false), "Z": (kVK_ANSI_Z, true),

    "1": (kVK_ANSI_1, false), "!": (kVK_ANSI_1, true),
    "2": (kVK_ANSI_2, false), "@": (kVK_ANSI_2, true),
    "3": (kVK_ANSI_3, false), "#": (kVK_ANSI_3, true),
    "4": (kVK_ANSI_4, false), "$": (kVK_ANSI_4, true),
    "5": (kVK_ANSI_5, false), "%": (kVK_ANSI_5, true),
    "6": (kVK_ANSI_6, false), "^": (kVK_ANSI_6, true),
    "7": (kVK_ANSI_7, false), "&": (kVK_ANSI_7, true),
    "8": (kVK_ANSI_8, false), "*": (kVK_ANSI_8, true),
    "9": (kVK_ANSI_9, false), "(": (kVK_ANSI_9, true),
    "0": (kVK_ANSI_0, false), ")": (kVK_ANSI_0, true),

    "-": (kVK_ANSI_Minus, false), "_": (kVK_ANSI_Minus, true),
    "=": (kVK_ANSI_Equal, false), "+": (kVK_ANSI_Equal, true),
    "[": (kVK_ANSI_LeftBracket, false), "{": (kVK_ANSI_LeftBracket, true),
    "]": (kVK_ANSI_RightBracket, false), "}": (kVK_ANSI_RightBracket, true),
    "\\": (kVK_ANSI_Backslash, false), "|": (kVK_ANSI_Backslash, true),
    ";": (kVK_ANSI_Semicolon, false), ":": (kVK_ANSI_Semicolon, true),
    "'": (kVK_ANSI_Quote, false), "\"": (kVK_ANSI_Quote, true),
    ",": (kVK_ANSI_Comma, false), "<": (kVK_ANSI_Comma, true),
    ".": (kVK_ANSI_Period, false), ">": (kVK_ANSI_Period, true),
    "/": (kVK_ANSI_Slash, false), "?": (kVK_ANSI_Slash, true),
    "`": (kVK_ANSI_Grave, false), "~": (kVK_ANSI_Grave, true),
    " ": (kVK_Space, false)
]

// Short pause so focus stays settled on the target input field
usleep(100_000)

func postKey(virtualKey: CGKeyCode, shift: Bool = false, utf16: [UniChar]? = nil) {
    let flags: CGEventFlags = shift ? .maskShift : []

    if shift {
        let shiftDown = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: true)
        shiftDown?.flags = .maskShift
        shiftDown?.post(tap: .cghidEventTap)
        usleep(3_000)
    }

    if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: true),
       let keyUp = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: false) {
        keyDown.flags = flags
        keyUp.flags = flags

        if let chars = utf16 {
            keyDown.keyboardSetUnicodeString(stringLength: chars.count, unicodeString: chars)
            keyUp.keyboardSetUnicodeString(stringLength: chars.count, unicodeString: chars)
        }

        keyDown.post(tap: .cghidEventTap)
        usleep(3_000)
        keyUp.post(tap: .cghidEventTap)
    }

    if shift {
        usleep(3_000)
        let shiftUp = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_Shift), keyDown: false)
        shiftUp?.flags = []
        shiftUp?.post(tap: .cghidEventTap)
    }

    // 15ms pacing prevents RealVNC from dropping or reordering rapid key events
    usleep(15_000)
}

for char in text {
    switch char {
    case "\n", "\r", "\r\n":
        postKey(virtualKey: CGKeyCode(kVK_Return))
    case "\t":
        postKey(virtualKey: CGKeyCode(kVK_Tab))
    default:
        let utf16 = Array(String(char).utf16)
        if let (keyCode, needsShift) = asciiKeyMap[char] {
            postKey(virtualKey: CGKeyCode(keyCode), shift: needsShift, utf16: utf16)
        } else {
            // Fallback for non-ASCII Unicode characters in local macOS apps
            postKey(virtualKey: CGKeyCode(kVK_Space), utf16: utf16)
        }
    }
}