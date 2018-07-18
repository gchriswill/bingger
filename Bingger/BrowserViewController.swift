//
//  ViewController.swift
//  Bingger
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

// User Agent of Safari on iOS
// Mozilla/5.0 (iPhone; CPU iPhone OS 10_0 like Mac OS X) AppleWebKit/602.1.38 (KHTML, like Gecko) Version/10.0 Mobile/14A300 Safari/602.1

// User Agent of Safari on Mac
// Mozilla/5.0 (Macintosh; Intel Mac OS X 10_12_6) AppleWebKit/603.3.8 (KHTML, like Gecko) Version/10.1.2 Safari/603.3.8

// Random word
// http://setgetgo.com/randomword/get.php (DEPRECATED)
// Using a local bank of words in file "words.txt" instead of URL

import Cocoa
import WebKit

class BrowserViewController: NSViewController, WKNavigationDelegate {
    
    // Outlets
    @IBOutlet var browserView: WKWebView!
    
    // Enums
    enum BinggerMode:String {
        case desktop = "Desktop"
        case mobile = "Mobile"
    }
    
    // User Agent Constants
    let macUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_12_6) AppleWebKit/603.3.8 (KHTML, like Gecko) Version/10.1.2 Safari/603.3.8"
    let iPhoneUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 10_0 like Mac OS X) AppleWebKit/602.1.38 (KHTML, like Gecko) Version/10.0 Mobile/14A300 Safari/602.1"
    
    // Variables
    var timerIndex = 0
    var timerInterval:TimeInterval = 0.0;
    var updateTimer:Timer!
    var mode:BinggerMode = .desktop
    
    var binggerWindowController: BinggerWindowController!
    var wordLines: [String] = [String]()
    
    // Overrides
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.frame.size.width = 1280.0
        self.view.frame.size.height = 768.0
        
        if let wordsFilePath = Bundle.main.path(forResource: "words", ofType: "txt"), wordLines.isEmpty {
            do {
                wordLines = try String(contentsOfFile: wordsFilePath).components(separatedBy: .newlines)
                _ = wordLines.popLast()
            } catch {
                print("Error: \(error)")
            }
        }
        
        binggerWindowController = NSApplication.shared.windows.first?.windowController as! BinggerWindowController
        
        timerInterval = 10.0
        
        self.binggerWindowController.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        self.binggerWindowController.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
        
        //browserView.configuration
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        let bingUrl = URL(string: "http://www.bing.com/")!
        let bingReq = URLRequest(url:bingUrl)
        
        browserView.allowsBackForwardNavigationGestures = true
        browserView.customUserAgent = macUserAgent
        browserView.load(bingReq)
    }

    override var representedObject: Any? {
        didSet {
        // Update the view, if already loaded.
        }
    }
    
    func getRandomWord() -> String {
        
        guard !wordLines.isEmpty else {
            return ""
        }
        
        let count = wordLines.count
        let randomNumber1 = Int(arc4random_uniform(numericCast(count)))
        var randomNumber2 = Int(arc4random_uniform(numericCast(count)))
        
        while randomNumber1 == randomNumber2 {
            randomNumber2 = Int(arc4random_uniform(numericCast(count)))
        }
        
        return wordLines[randomNumber1] + "+" + wordLines[randomNumber2]
    }
    
    // Custom Functions
    func timerSetUp(){
        print("Initializing the timer...")
        updateTimer = Timer.scheduledTimer(timeInterval: timerInterval,
                                           target: self,
                                           selector: #selector(BrowserViewController.searcher),
                                           userInfo: nil,
                                           repeats: true)
    }
    
    @objc func searcher() {
        self.binggerWindowController.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        
        if mode == .desktop {
            self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
            
            if timerIndex == 30 {
                print("Terminating Desktop cycle...")
                mode = .mobile
                timerIndex = 0
                
            }else{
                //self.view.frame.size = CGSize(width: 1920, height: 1080)
                self.runDesktopCycle()
            }
        }
        
        if mode == .mobile {
            self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
            
            if timerIndex == 20 {
                
                print("Terminating Mobile cycle...")
                timerIndex = 0
                
                mode = .desktop
                self.browserView.customUserAgent = macUserAgent
                self.binggerWindowController.startStopItem.state = .off
                self.binggerWindowController.startStopItem.title = "Start"
                self.binggerWindowController.progressIdicatorItem.stopAnimation(self)
                updateTimer.invalidate()
                
            }else{
                //self.view.frame.size = CGSize(width: 320, height: 568)
                self.runMobileCycle()
            }
        }
    }
    
    func runDesktopCycle(){
        browserView.customUserAgent = macUserAgent
        let randomWord = self.getRandomWord()
        let bingUrl = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq = URLRequest(url:bingUrl)

        //self.timerInterval = TimeInterval(word.characters.count)
        self.timerIndex += 1
        self.browserView.load(bingReq)
    }
    
    func runMobileCycle(){
        browserView.customUserAgent = iPhoneUserAgent

        let randomWord = self.getRandomWord()
        let bingUrl = URL(string: "http://www.bing.com/search?q=\(randomWord)")!
        let bingReq = URLRequest(url:bingUrl)
        
        self.timerIndex += 1
        self.browserView.load(bingReq)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        binggerWindowController.progressIdicatorItem.startAnimation(nil)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        binggerWindowController.progressIdicatorItem.stopAnimation(nil)
    }
    
}









