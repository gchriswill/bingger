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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        browserView.navigationDelegate = self
        self.navigationItem.setRightBarButtonItems([playButton], animated: false)
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    @IBAction func playAction(_ sender: UIBarButtonItem) {
        self.navigationItem.prompt = "Cycle 0 with Interval 0.0"
        self.browserView.load(URLRequest(url: URL(string:"https://www.bing.com/")!))
    }
    
    @IBAction func stopAction(_ sender: UIBarButtonItem) {
        self.browserView.stopLoading()
        //self.navigationItem.prompt = nil
        progressBar.setProgress(Float(0), animated: true)
        progressBar.isHidden = true
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressBar.isHidden = false
        self.navigationItem.setRightBarButtonItems([StopButton], animated: true)
        progressBar.setProgress(Float(0.1), animated: true)
    }
    
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        progressBar.setProgress(Float(browserView.estimatedProgress), animated: true)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.navigationItem.setRightBarButtonItems([playButton], animated: true)
        progressBar.setProgress(Float(1.0), animated: true)
        progressBar.isHidden = true
    }
}

