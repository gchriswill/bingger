//
//  BinggerWindowController.swift
//  Bingger Desktop
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

import Cocoa

class BinggerWindowController: NSWindowController, NSWindowDelegate {
    
    @IBOutlet var startStopItem: NSButton!
    @IBOutlet var modeItem: NSTextField!
    @IBOutlet var counterItem: NSTextField!
    @IBOutlet var intervalItem: NSTextField!
    @IBOutlet var progressIdicatorItem: NSProgressIndicator!
    
    var wordLines: [String] = [String]()
    
    override func windowDidLoad() {
        super.windowDidLoad()
        
        //let binggerContentViewController = contentViewController as! DesktopBrowserViewController
        
        //self.window!.setContentSize(NSSize(width: 1024, height: 1024))
        // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    }
    
    @IBAction func startStopButtonItemAction(_ sender: NSButton) {
        
        let browserViewController = self.contentViewController as! DesktopBrowserViewController

        if (sender.state == .on){
            print("Starts running Bingger...")
            browserViewController.timerSetUp()
        }else{
            print("Stops running Bingger...")
            progressIdicatorItem.stopAnimation(self)
            browserViewController.updateTimer?.invalidate()
        }
    }
}
