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
    
    var manager: Manager {
        
        get {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                fatalError("@gchriswill -> Ternimating due to nil manager")
            }
            
            return appDelegate.manager
        }
        
        set {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                fatalError("@gchriswill -> Ternimating due to nil manager")
            }
            
            appDelegate.manager = newValue
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        actionSheet = UIAlertController(title: "Change Word Count",
                          message: "Select the count of words per search. The higher the count the longer is going to take to complete all the search cycles...",
                          preferredStyle: .actionSheet)
        
        prepareActionsForSheet()

        manager.words = BinggerRandomWords.wordsCollection()
        browserView.navigationDelegate = self
        
        reset()
        
        self.navigationItem.setRightBarButtonItems([playButton], animated: false)
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
        self.navigationItem.prompt = "Mode: \(manager.mode.rawValue) with Cycle: \(manager.timerIndex) and Interval: \(manager.timerInterval)"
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
        self.navigationItem.prompt = "Mode: \(manager.mode.rawValue) with Cycle: \(manager.timerIndex) and Interval: \(manager.timerInterval)"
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
        
        manager.reset()
        browserView.customUserAgent = manager.config.BinggerUserAgents[manager.mode.rawValue.lowercased()]
    }
    
    func timerSetUp(){
        
        print("Initializing the timer...")
        self.navigationItem.prompt = "Mode: \(manager.mode.rawValue) with Cycle: \(manager.timerIndex) and Interval: \(manager.timerInterval)"
        manager.updateTimer = Timer.scheduledTimer(withTimeInterval: manager.timerInterval, repeats: false, block: self.searcher)
    }
    
    func runCycle(){
        
        print("@gchriswill -> MobileBrowserViewController: Running cycle with #\(manager.timerIndex)")
        let randomWord: String = BinggerRandomWords.wordsRandom(fromCollection: manager.words, numberOfWords: manager.searchCount)
        let bingUrl: URL = URL(string: "http://www.bing.com/search?q=" + randomWord)!
        let bingReq: URLRequest = URLRequest(url:bingUrl)
        browserView.load(bingReq)
        manager.timerInterval = Double(randomWord.count)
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
                    self.manager.searchCount = index
                    
                    if let cIndex = self.searchWordCountButton.title?.firstIndex(of: ":"),
                        let aString = self.searchWordCountButton.title?[..<cIndex],
                        let dString = self.searchWordCountButton.title?[cIndex...] {
                        
                        var countString = dString
                        var titleString = aString
                        countString.removeLast()
                        titleString.append(contentsOf: "\(countString)\(self.manager.searchCount)")
                        
                        self.searchWordCountButton.title? = String(titleString)
                    }else{
                        self.searchWordCountButton.title?.append(contentsOf: ": \(self.manager.searchCount)")
                    }
                }
            }
            
            self.actionSheet.addAction(alertAction)
        }
    }
    
    func searcher(_ timer: Timer) {
        
        manager.timerIndex += 1
        switch (type: manager.mode, actived:true) {
        case (.desktop, manager.timerIndex <= manager.config.BinggerIntervals[manager.mode.rawValue.lowercased()] ?? 0):
            print("Begins desktop cycle #\(manager.timerIndex)")
            self.browserView.customUserAgent = manager.config.BinggerUserAgents[manager.mode.rawValue.lowercased()]
            break
        case (.desktop, manager.timerIndex > manager.config.BinggerIntervals[manager.mode.rawValue.lowercased()] ?? 0):
            print("Terminating Desktop cycle #\(manager.timerIndex)")
            print("Reseting for starting the mobile cycle")
            manager.mode = .mobile
            manager.timerIndex = 1
            fallthrough
        case (.mobile, manager.timerIndex <= manager.config.BinggerIntervals[manager.mode.rawValue.lowercased()] ?? 0):
            print("Begins mobile cycle #\(manager.timerIndex)")
            self.browserView.customUserAgent = manager.config.BinggerUserAgents[manager.mode.rawValue.lowercased()]
            break
        case (.mobile, manager.timerIndex > manager.config.BinggerIntervals[manager.mode.rawValue.lowercased()] ?? 0):
            print("Terminating mobile cycle #\(manager.timerIndex)")
            print("Reseting for starting the Edge cycle")
            manager.mode = .edge
            manager.timerIndex = 1
            fallthrough
        case (.edge, manager.timerIndex <= manager.config.BinggerIntervals[manager.mode.rawValue.lowercased()] ?? 0):
            print("Begins Edge cycle #\(manager.timerIndex)")
            self.browserView.customUserAgent = manager.config.BinggerUserAgents[manager.mode.rawValue.lowercased()]
            break
        default:
            print("Terminating Edge cycle with #\(manager.timerIndex)")
            print("Reseting timer")
            
            reset()
            
            self.navigationItem.setRightBarButtonItems([playButton], animated: true)
            self.navigationItem.prompt = "Mode: \(manager.mode.rawValue) with Cycle: \(manager.timerIndex) and Interval: \(manager.timerInterval)"
            
            let bingUrl: URL = URL(string: "http://www.bing.com/")!
            let bingReq: URLRequest = URLRequest(url:bingUrl)
            self.browserView.load(bingReq)
            return
        }
        
        print("Runs a new cycle...")
        self.navigationItem.prompt = "Mode: \(manager.mode.rawValue) with Cycle: \(manager.timerIndex) and Interval: \(manager.timerInterval)"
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
