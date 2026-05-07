//
//  AppDelegate.swift
//  KnightTouchBar2000
//
//  Created by Anthony Da Mota on 08/11/2016.
//  Copyright © 2016 Anthony Da Mota. All rights reserved.
//

import Cocoa
import Darwin

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {

    var touchBarController: TouchBarController?
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let popover = NSPopover()

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        setupPopover()
        setupMenuBar()
        showTouchBar()
    }

    func setupPopover() {
        let vc = ViewController()
        popover.contentViewController = vc
        popover.behavior = .transient
    }

    func setupMenuBar() {
        if let button = statusItem.button {
            button.title = "💡"
            button.target = self
            button.action = #selector(togglePopover(_:))
        }
    }

    @objc func togglePopover(_ sender: Any?) {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(sender)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }

    @objc func showTouchBar() {
        if #available(OSX 10.12.2, *) {
            if touchBarController == nil {
                touchBarController = TouchBarController()
            }
            
            guard let touchBar = touchBarController?.makeTouchBar() else { return }
            let identifier = NSTouchBarItem.Identifier("knightRider")
            
            // Register with Control Strip
            let dfrLib = dlopen("/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation", RTLD_NOW)
            if let dfrLib = dfrLib {
                typealias SetPresenceType = @convention(c) (String, Bool) -> Void
                if let symbol = dlsym(dfrLib, "DFRElementSetControlStripPresenceForIdentifier") {
                    let setPresence = unsafeBitCast(symbol, to: SetPresenceType.self)
                    setPresence("knightRider", true)
                }
                dlclose(dfrLib)
            }

            let selectors = [
                "presentSystemModalTouchBar:systemTrayItemIdentifier:",
                "presentSystemModalFunctionBar:systemTrayItemIdentifier:"
            ]
            
            for selectorName in selectors {
                let selector = NSSelectorFromString(selectorName)
                if NSTouchBar.responds(to: selector) {
                    NSTouchBar.perform(selector, with: touchBar, with: identifier)
                    return
                }
            }
        }
    }

    @objc func hideTouchBar() {
        if #available(OSX 10.12.2, *) {
            let selectors = [
                "dismissSystemModalTouchBar:",
                "dismissSystemModalFunctionBar:"
            ]
            
            for selectorName in selectors {
                let selector = NSSelectorFromString(selectorName)
                if NSTouchBar.responds(to: selector) {
                    NSTouchBar.perform(selector, with: touchBarController?.makeTouchBar())
                    return
                }
            }
        }
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        hideTouchBar()
    }
}
