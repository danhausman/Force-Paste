Force Paste.app (macOS)
===============

Little AppleScript application for macOS which allows pasting text even when it’s not allowed (password dialogs etc). It uses virtual keyboard to type in the text from your clipboard. In other words, it tricks the program that asks for your input into thinking that you’re actually typing on your keyboard. See also [the blog post with discussion](https://dae.me/blog/1741/paste-text-even-when-prohibited-in-macos-password-dialogs-etc/).

[Project based on](https://github.com/EugeneDae/Force-Paste) and updated for swift.

### Install

1. [Download (ZIP, ≈18KB)](https://github.com/danhausman/Force-Paste/releases/download/1.0.2/Force.Paste.zip) app and drag it to `/Applications`.
 

2. Build and install\
(run xcode-select --install first if swiftc is not installed)\
```
chmod +x build-native.sh\
./build-native.sh\
mv "Force Paste.app" /Applications/\
```
4. Open System Settings, go to Privacy & Security, then Accessibility.
5. If an old Force Paste entry exists, select it and click – to remove it (stale signatures block the new binary).
6. Click + and add /Applications/Force Paste.app.
   

### Usage

Copy the text you want to paste, then open the app from the Dock to have it immediately pasted.

![How it works](https://raw.githubusercontent.com/EugeneDae/Force-Paste/master/about.jpg)


Pull requests are welcome.

### Copyrights
Icons by [Tango Project](http://tango.freedesktop.org/) and [Alexandre Moore](http://sa-ki.deviantart.com/).

License (for code): **WTFPL** ([Do What the Fuck You Want to](http://en.wikipedia.org/wiki/WTFPL)) or **MIT** if you like.
