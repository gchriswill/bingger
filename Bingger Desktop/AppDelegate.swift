//
//  AppDelegate.swift
//  Bingger Desktop
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

import Cocoa

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Insert code here to initialize your application
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if flag {
            sender.windows.first?.orderFront(self)
        } else {
            sender.windows.first?.makeKeyAndOrderFront(self)
        }
        return true
    }
    
    @IBAction func openWindowMenuAction(_ sender: NSMenuItem) {
        if !(NSApplication.shared.windows.first?.isVisible ?? true) {
            NSApplication.shared.windows.first?.makeKeyAndOrderFront(self)
        }
    }
}

