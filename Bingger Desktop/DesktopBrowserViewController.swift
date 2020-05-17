//
//  DesktopBrowserViewController.swift
//  Bingger Desktop
//
//  Created by Christopher Gonzalez on 7/23/17.
//  Copyright © 2017 Parthenon Studios. All rights reserved.
//

// Random word
// http://setgetgo.com/randomword/get.php (DEPRECATED)
// Using a local bank of words in file "words.txt" instead of URL

import Cocoa
import WebKit

class DesktopBrowserViewController: NSViewController {
    
    // Outlets
    @IBOutlet var browserView: WKWebView!
    
    // Variables
    var words: [String] = [String]()
    
    var timerIndex: Int = 0
    var updateTimer: Timer? = nil
    var timerInterval: TimeInterval = 0.0
    
    var config: Config!
    var mode: Manager.BinggerMode = .desktop
    
    var binggerWindowController: BinggerWindowController? {
        get {
            return NSApplication.shared.windows.first?.windowController as? BinggerWindowController
        }
    }
    
    // Overrides
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let configuration = Config.initConfig()  else {
            fatalError("@gchriswill -> Ternimating due to nil configuration")
        }
        
        config = configuration
        
        words = BinggerRandomWords.wordsCollection()
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        let bingUrl: URL = URL(string: "http://www.bing.com/")!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        
        reset()
        
        browserView.load(bingReq)
        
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
}

extension DesktopBrowserViewController {
    
    func reset() -> Void {
        
        timerIndex = 0
        timerInterval = 0.0
        mode = .desktop
        updateTimer?.invalidate()
        browserView.customUserAgent = config.BinggerUserAgents[mode.rawValue.lowercased()]
    }
    
    func timerSetUp() -> Void {
        
        print("Initializing the timer...")
        self.binggerWindowController?.intervalItem.stringValue = "Interval: \(self.timerInterval)"
        updateTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: false, block: self.searcher)
    }
    
    func runCycle() -> Void {
        
        print("@gchriswill -> DesktopBrowserViewController: Running cycle with #\(timerIndex)")
        let randomWord: String = BinggerRandomWords.wordsRandom(fromCollection: words, numberOfWords: 1)
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        browserView.load(bingReq)
        timerInterval = Double(randomWord.count)
        timerSetUp()
    }
    
    func searcher(_ timer: Timer) -> Void {
        
        self.timerIndex += 1
        switch (type: self.mode, actived: true) {
        case (.desktop, self.timerIndex <= config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Begins desktop cycle #\(timerIndex)")
            self.browserView.customUserAgent = self.config.BinggerUserAgents[mode.rawValue.lowercased()]
            break
        case (.desktop, self.timerIndex > config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Terminating Desktop cycle #\(timerIndex)")
            print("Reseting for starting the mobile cycle")
            self.mode = .mobile
            self.timerIndex = 1
            fallthrough
        case (.mobile, self.timerIndex <= config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Begins mobile cycle #\(timerIndex)")
            self.browserView.customUserAgent = config.BinggerUserAgents[mode.rawValue.lowercased()]
            break
        case (.mobile, self.timerIndex > config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Terminating mobile cycle #\(timerIndex)")
            print("Reseting for starting the Edge cycle")
            self.mode = .edge
            self.timerIndex = 1
            fallthrough
        case (.edge, self.timerIndex <= config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Begins Edge cycle #\(timerIndex)")
            self.browserView.customUserAgent = config.BinggerUserAgents[mode.rawValue.lowercased()]
            break
        default:
            print("Terminating Edge cycle with #\(timerIndex)")
            print("Reseting timer")
            
            reset()
            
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
}

extension DesktopBrowserViewController: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        self.binggerWindowController?.progressIdicatorItem.startAnimation(nil)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.binggerWindowController?.progressIdicatorItem.stopAnimation(nil)
    }
}
