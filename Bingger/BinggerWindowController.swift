//
//  BinggerWindowController.swift
//  Bingger
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

import Cocoa

class BinggerWindowController: NSWindowController {
    
    @IBOutlet var startStopItem: NSButton!
    @IBOutlet var modeItem: NSTextField!
    @IBOutlet var counterItem: NSTextField!
    @IBOutlet var intervalItem: NSTextField!
    @IBOutlet var stepperItem: NSStepper!
    @IBOutlet var progressIdicatorItem: NSProgressIndicator!
    var wordLines: [String] = [String]()
    
    override func windowDidLoad() {
        super.windowDidLoad()

        //let binggerContentViewController = contentViewController as! BrowserViewController
        
        //self.window!.setContentSize(NSSize(width: 1024, height: 1024))
        // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    }
    
    @IBAction func intervalStepperAction(_ sender: NSStepper) {
        let browserViewController = self.contentViewController as! BrowserViewController
        browserViewController.timerInterval = TimeInterval(sender.doubleValue)
        intervalItem.stringValue = "Interval: \(sender.doubleValue)"
    }
    
    @IBAction func startStopButtonItemAction(_ sender: NSButton) {
        
        let browserViewController = self.contentViewController as! BrowserViewController

        if (sender.state == .on){
            sender.title = "Stop"
            stepperItem.isEnabled = false
            browserViewController.timerSetUp()
            browserViewController.updateTimer.fire()
        }else{
            print("Stoping the timer...")
            sender.title = "Start"
            stepperItem.isEnabled = true
            progressIdicatorItem.stopAnimation(self)
            browserViewController.updateTimer.invalidate()
        }
    }
}
