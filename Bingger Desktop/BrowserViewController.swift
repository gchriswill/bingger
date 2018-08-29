//
//  ViewController.swift
//  Bingger Desktop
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
    enum BinggerMode: String {
        case desktop = "Desktop"
        case mobile = "Mobile"
    }
    
    // User Agent Constants
    let macUserAgent: String = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_13_6) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/11.1.2 Safari/605.1.15"
    let iPhoneUserAgent: String = "Mozilla/5.0 (iPhone; CPU iPhone OS 11_0 like Mac OS X) AppleWebKit/604.1.38 (KHTML, like Gecko) Version/11.0 Mobile/15A372 Safari/604.1"
    
    let edgeUserAgent: String = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/52.0.2743.116 Safari/537.36 Edge/15.15063"
    
    // Variables
    var timerIndex: Int = 0
    var updateTimer: Timer? = nil
    var mode: BinggerMode = .desktop
    var timerInterval: TimeInterval = 0.0;
    
    var binggerWindowController: BinggerWindowController!
    var wordLines: [String] = [String]()
    
    // Overrides
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let wordsFilePath = Bundle.main.path(forResource: "words", ofType: "txt"), wordLines.isEmpty {
            do {
                wordLines = try String(contentsOfFile: wordsFilePath).components(separatedBy: .newlines)
                _ = wordLines.popLast()
            } catch {
                print("Error: \(error)")
            }
        }
        
        binggerWindowController = NSApplication.shared.windows.first?.windowController as! BinggerWindowController
        
        self.view.frame.size.width = 1280.0
        self.view.frame.size.height = 768.0
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        let bingUrl: URL = URL(string: "http://www.bing.com/")!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        
        browserView.allowsBackForwardNavigationGestures = true
        browserView.customUserAgent = macUserAgent
        browserView.load(bingReq)
        timerInterval = 0.0
        timerIndex = 0
        mode = .desktop
        
        self.binggerWindowController.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        self.binggerWindowController.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
        
        if self.binggerWindowController.startStopItem.state == .on {
            self.binggerWindowController.startStopItem.setNextState()
        }
    }
    
    override func viewDidDisappear() {
        super.viewDidDisappear()
        print("Reseting timer")
        updateTimer?.invalidate()
        updateTimer = nil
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
        
        let count: Int = wordLines.count
        let randomNumber1: Int = Int(arc4random_uniform(numericCast(count)))
        var randomNumber2: Int = Int(arc4random_uniform(numericCast(count)))
        
        while randomNumber1 == randomNumber2 {
            randomNumber2 = Int(arc4random_uniform(numericCast(count)))
        }
        
        return wordLines[randomNumber1] + "+" + wordLines[randomNumber2]
    }

    // Custom Functions
    func timerSetUp(){
        print("Initializing the timer...")
        self.binggerWindowController.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        updateTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: false, block: self.searcher)
    }
    
    func searcher(_ timer: Timer) {
        self.timerIndex += 1
        switch (type: self.mode, actived:true) {
        case (.desktop, self.timerIndex <= 3):
            print("Begins desktop cycle...")
            self.browserView.customUserAgent = self.macUserAgent
            break
        case (.desktop, self.timerIndex > 3):
            print("Terminating Desktop cycle...")
            print("Reseting for starting the mobile cycle")
            self.mode = .mobile
            self.timerIndex = 1
            fallthrough
        case (.mobile, self.timerIndex <= 2):
            print("Begins mobile cycle...")
            self.browserView.customUserAgent = self.iPhoneUserAgent
            break
        default:
            print("Terminating Mobile cycle...")
            print("Reseting timer")
            self.timerIndex = 0
            self.timerInterval = 0.0
            self.mode = .desktop
            self.updateTimer?.invalidate()
            
            self.browserView.customUserAgent = macUserAgent
            self.binggerWindowController.startStopItem.setNextState()
            
            self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
            self.binggerWindowController.counterItem.stringValue = "Cycle: \(self.timerIndex)"
            self.binggerWindowController.intervalItem.stringValue = "Interval: \(self.timerInterval)"
            
            let bingUrl: URL = URL(string: "http://www.bing.com/")!
            let bingReq: URLRequest = URLRequest(url:bingUrl)
            self.browserView.load(bingReq)
            return
        }
        
        print("Runs a new cycle...")
        self.binggerWindowController.modeItem.stringValue = "\(self.mode.rawValue)"
        self.binggerWindowController.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        self.runCycle()
    }
    
    func runCycle(){
        //self.view.frame.size = CGSize(width: 1280.0, height: 768.0)
        //binggerWindowController.window?.animator().setContentSize( CGSize(width: 1280.0, height: 768.0))
        let randomWord: String = self.getRandomWord()
        timerInterval = Double(randomWord.count)
        timerSetUp()
        
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        self.browserView.load(bingReq)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        binggerWindowController.progressIdicatorItem.startAnimation(nil)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        binggerWindowController.progressIdicatorItem.stopAnimation(nil)
    }
}
