//
//  MobileBrowserViewController.swift
//  Bingger Mobile
//
//  Created by Christopher Gonzalez on 7/29/8.
//  Last updated by Christopher Gonzalez on 10/4/18, 22:48:18 CDT
//  Copyright © 2018 Parthenon Studios. All rights reserved.
//

import UIKit
import WebKit

class MobileBrowserViewController: UIViewController {

    @IBOutlet var browserView: WKWebView!
    @IBOutlet var progressBar: UIProgressView!
    @IBOutlet var playButton: UIBarButtonItem!
    @IBOutlet var StopButton: UIBarButtonItem!
    @IBOutlet var searchWordCountButton: UIBarButtonItem!
    
    var actionSheet: UIAlertController!
    
    var words: [String] = [String]()
    var searchCount: Int = 1
    
    var timerIndex: Int = 0
    var updateTimer: Timer? = nil
    var timerInterval: TimeInterval = 0.0
    
    var config: Config!
    var mode: Config.BinggerMode = .desktop
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let configuration = Config.initConfig()  else {
            fatalError("@gchriswill -> Ternimating due to nil configuration")
        }
        
        config = configuration
        
        actionSheet = UIAlertController(title: "Change Word Count",
                          message: "Select the count of words per search. The higher the count the longer is going to take to complete all the search cycles...",
                          preferredStyle: .actionSheet)
        
        prepareActionsForSheet()

        words = BinggerRandomWords.wordsCollection()
        browserView.navigationDelegate = self
        
        reset()
        
        self.navigationItem.setRightBarButtonItems([playButton], animated: false)
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        browserView.reload()
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    @IBAction func playAction(_ sender: UIBarButtonItem) {
        self.navigationItem.setRightBarButtonItems([StopButton], animated: true)
        self.timerSetUp()
    }
    
    @IBAction func stopAction(_ sender: UIBarButtonItem) {
        
        reset()
        
        self.browserView.stopLoading()
        self.navigationItem.setRightBarButtonItems([playButton], animated: true)
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
        
        progressBar.setProgress(Float(0), animated: true)
        progressBar.isHidden = true
    }
    
    @IBAction func changeWordCount(_ sender: Any) {
        self.present(actionSheet, animated: true, completion: nil)
    }
}

extension MobileBrowserViewController {
    
    func reset() {
        
        timerIndex = 0
        timerInterval = 0.0
        mode = .desktop
        updateTimer?.invalidate()
        browserView.customUserAgent = config.BinggerUserAgents[mode.rawValue.lowercased()]
    }
    
    func timerSetUp(){
        
        print("Initializing the timer...")
        self.navigationItem.prompt = "Mode: \(mode.rawValue) with Cycle: \(timerIndex) and Interval: \(timerInterval)"
        updateTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: false, block: self.searcher)
    }
    
    func runCycle(){
        
        print("@gchriswill -> MobileBrowserViewController: Running cycle with #\(timerIndex)")
        let randomWord: String = BinggerRandomWords.wordsRandom(fromCollection: words, numberOfWords: searchCount)
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        browserView.load(bingReq)
        timerInterval = Double(randomWord.count)
        timerSetUp()
    }
    
    func prepareActionsForSheet() -> Void {
        
        if !self.actionSheet.actions.contains(where: {$0.style == .cancel}) {
            
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
            self.actionSheet.addAction(cancelAction)
        }
        
        for i in 1...3 {

            let alertAction = UIAlertAction(title: "\(i)", style: .default) { (action) in
                if let indexTitle = action.title, let index = Int(indexTitle) {
                    self.searchCount = index
                    
                    if let cIndex = self.searchWordCountButton.title?.firstIndex(of: ":"),
                        let aString = self.searchWordCountButton.title?[..<cIndex],
                        let dString = self.searchWordCountButton.title?[cIndex...] {
                        
                        var countString = dString
                        var titleString = aString
                        countString.removeLast()
                        titleString.append(contentsOf: "\(countString)\(self.searchCount)")
                        
                        self.searchWordCountButton.title? = String(titleString)
                    }else{
                        self.searchWordCountButton.title?.append(contentsOf: ": \(self.searchCount)")
                    }
                }
            }
            
            self.actionSheet.addAction(alertAction)
        }
    }
    
    func searcher(_ timer: Timer) {
        
        self.timerIndex += 1
        switch (type: self.mode, actived:true) {
        case (.desktop, self.timerIndex <= config.BinggerIntervals[mode.rawValue.lowercased()] ?? 0):
            print("Begins desktop cycle #\(timerIndex)")
            self.browserView.customUserAgent = config.BinggerUserAgents[mode.rawValue.lowercased()]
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
}

extension MobileBrowserViewController: WKNavigationDelegate {
    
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
}
