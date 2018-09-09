//
//  MobileBrowserViewController.swift
//  Bingger Mobile
//
//  Created by Christopher Gonzalez on 7/29/18.
//  Copyright © 2018 Parthenon Studios. All rights reserved.
//

import UIKit
import WebKit

class MobileBrowserViewController: UIViewController, WKNavigationDelegate {

    @IBOutlet var browserView: WKWebView!
    @IBOutlet var progressBar: UIProgressView!
    @IBOutlet var playButton: UIBarButtonItem!
    @IBOutlet var StopButton: UIBarButtonItem!
    
    var words: [String] = [String]()
    var timerIndex: Int = 0
    var updateTimer: Timer? = nil
    var mode: BinggerMode = .desktop
    var timerInterval: TimeInterval = 0.0;
    
    let desktopInterval: Int = 30
    let mobileInterval: Int = 20
    let edgeInterval: Int = 4
    
    // User Agent Constants
    let macUserAgent: String = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_13_6) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/11.1.2 Safari/605.1.15"
    let iPhoneUserAgent: String = "Mozilla/5.0 (iPhone; CPU iPhone OS 11_0 like Mac OS X) AppleWebKit/604.1.38 (KHTML, like Gecko) Version/11.0 Mobile/15A372 Safari/604.1"
    
    let edgeUserAgent: String = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/52.0.2743.116 Safari/537.36 Edge/15.15063"
    
    enum BinggerMode: String {
        case desktop = "Desktop"
        case mobile = "Mobile"
        case edge = "Edge"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        words = BinggerRandomWords.wordsCollection()
        browserView.navigationDelegate = self
        browserView.allowsBackForwardNavigationGestures = true
        browserView.customUserAgent = macUserAgent
        timerInterval = 0.0
        timerIndex = 0
        mode = .desktop
        
        self.navigationItem.setRightBarButtonItems([playButton], animated: false)
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    @IBAction func playAction(_ sender: UIBarButtonItem) {
        self.navigationItem.setRightBarButtonItems([StopButton], animated: true)
        self.timerSetUp()
    }
    
    @IBAction func stopAction(_ sender: UIBarButtonItem) {
        browserView.customUserAgent = macUserAgent
        timerInterval = 0.0
        timerIndex = 0
        mode = .desktop
        updateTimer?.invalidate()
        
        self.browserView.stopLoading()
        self.navigationItem.setRightBarButtonItems([playButton], animated: true)
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
        
        progressBar.setProgress(Float(0), animated: true)
        progressBar.isHidden = true
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressBar.isHidden = false
        progressBar.setProgress(Float(0.1), animated: true)
    }
    
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        progressBar.setProgress(Float(browserView.estimatedProgress), animated: true)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressBar.setProgress(Float(1.0), animated: true)
        progressBar.isHidden = true
    }
    
    // Custom Functions
    func timerSetUp(){
        print("Initializing the timer...")
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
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
            self.navigationItem.setRightBarButtonItems([playButton], animated: true)
            self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
            
            let bingUrl: URL = URL(string: "http://www.bing.com/")!
            let bingReq: URLRequest = URLRequest(url:bingUrl)
            self.browserView.load(bingReq)
            return
        }
        
        print("Runs a new cycle...")
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
        self.runCycle()
    }
    
    func runCycle(){
        print("@gchriswill -> DesktopBrowserViewController: Running cycle with #\(timerIndex)")
        let randomWord: String = BinggerRandomWords.wordsRandom(fromCollection: words, numberOfWords: 2)
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        browserView.load(bingReq)
        timerInterval = Double(randomWord.count)
        timerSetUp()
    }
}

