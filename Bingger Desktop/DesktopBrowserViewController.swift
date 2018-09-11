//
//  DesktopBrowserViewController.swift
//  Bingger Desktop
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

// User Agent of Safari on iOS
// Mozilla/5.0 (iPhone; CPU iPhone OS 10_0 like Mac OS X) AppleWebKit/602.1.38 (KHTML, like Gecko) Version/10.0 Mobile/14A300 Safari/602.1

// User Agent of Safari on Mac
// Mozilla/5.0 (Macintosh; Intel Mac OS X 10_12_6) AppleWebKit/603.3.8 (KHTML, like Gecko) Version/10.1.2 Safari/603.3.8

// User Anget of Edge (General)
// Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/52.0.2743.116 Safari/537.36 Edge/15.15063

// Random word
// http://setgetgo.com/randomword/get.php (DEPRECATED)
// Using a local bank of words in file "words.txt" instead of URL

import Cocoa
import WebKit

class DesktopBrowserViewController: NSViewController, WKNavigationDelegate {
    
    let desktopInterval: Int = 30
    let mobileInterval: Int = 20
    let edgeInterval: Int = 4
    
    let windowWidth: CGFloat = 1280.0
    let windowHeigth: CGFloat = 768.0
    
    // Outlets
    @IBOutlet var browserView: WKWebView!
    
    // Enums
    enum BinggerMode: String {
        case desktop = "Desktop"
        case mobile = "Mobile"
        case edge = "Edge"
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
    
    var wordLines: [String] = [String]()
    
    var binggerWindowController: BinggerWindowController? {
        get {
            return NSApplication.shared.windows.first?.windowController as? BinggerWindowController
        }
    }
    
    // Overrides
    override func viewDidLoad() {
        super.viewDidLoad()
        
        wordLines = BinggerRandomWords.wordsCollection()
        
        self.view.frame.size.width = windowWidth
        self.view.frame.size.height = windowHeigth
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
        
        self.binggerWindowController?.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        self.binggerWindowController?.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        self.binggerWindowController?.modeItem.stringValue = "\(self.mode.rawValue)"
        
        if self.binggerWindowController?.startStopItem.state == .on {
            self.binggerWindowController?.startStopItem.setNextState()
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

    // Custom Functions
    func timerSetUp(){
        print("Initializing the timer...")
        self.binggerWindowController?.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        updateTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: false, block: self.searcher)
    }
    
    func searcher(_ timer: Timer) {
        self.timerIndex += 1
        switch (type: self.mode, actived:true) {
        case (.desktop, self.timerIndex <= desktopInterval):
            print("Begins desktop cycle #\(timerIndex)")
            self.browserView.customUserAgent = self.macUserAgent
            break
        case (.desktop, self.timerIndex > desktopInterval):
            print("Terminating Desktop cycle #\(timerIndex)")
            print("Reseting for starting the mobile cycle")
            self.mode = .mobile
            self.timerIndex = 1
            fallthrough
        case (.mobile, self.timerIndex <= mobileInterval):
            print("Begins mobile cycle #\(timerIndex)")
            self.browserView.customUserAgent = self.iPhoneUserAgent
            break
        case (.mobile, self.timerIndex > mobileInterval):
            print("Terminating mobile cycle #\(timerIndex)")
            print("Reseting for starting the Edge cycle")
            self.mode = .edge
            self.timerIndex = 1
            fallthrough
        case (.edge, self.timerIndex <= edgeInterval):
            print("Begins Edge cycle #\(timerIndex)")
            self.browserView.customUserAgent = self.edgeUserAgent
            break
        default:
            print("Terminating Edge cycle with #\(timerIndex)")
            print("Reseting timer")
            self.timerIndex = 0
            self.timerInterval = 0.0
            self.mode = .desktop
            self.updateTimer?.invalidate()
            
            self.browserView.customUserAgent = macUserAgent
            self.binggerWindowController?.startStopItem.setNextState()
            
            self.binggerWindowController?.modeItem.stringValue = "\(self.mode.rawValue)"
            self.binggerWindowController?.counterItem.stringValue = "Cycle: \(self.timerIndex)"
            self.binggerWindowController?.intervalItem.stringValue = "Interval: \(self.timerInterval)"
            
            let bingUrl: URL = URL(string: "http://www.bing.com/")!
            let bingReq: URLRequest = URLRequest(url:bingUrl)
            self.browserView.load(bingReq)
            return
        }
        
        print("Runs a new cycle...")
        self.binggerWindowController?.modeItem.stringValue = "\(self.mode.rawValue)"
        self.binggerWindowController?.counterItem.stringValue = "Cycle: \(self.timerIndex)"
        self.runCycle()
    }
    
    func runCycle(){
        print("@gchriswill -> DesktopBrowserViewController: Running cycle with #\(timerIndex)")
        let randomWord: String = BinggerRandomWords.wordsRandom(fromCollection: wordLines, numberOfWords: 2)
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        browserView.load(bingReq)
        timerInterval = Double(randomWord.count)
        timerSetUp()
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        self.binggerWindowController?.progressIdicatorItem.startAnimation(nil)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.binggerWindowController?.progressIdicatorItem.stopAnimation(nil)
    }
}
