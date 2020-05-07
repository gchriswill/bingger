//
//  manager.swift
//  Bingger
//
//  Created by Christopher Gonzalez on 1/10/19.
//  Copyright © 2019 Parthenon Studios. All rights reserved.
//

import Foundation

public class Manager {
    
    public enum BinggerMode: String {
        case desktop = "Desktop"
        case mobile = "Mobile"
        case edge = "Edge"
    }
    
    public var words: [String] = [String]()
    public var searchCount: Int = 1
    
    public var timerIndex: Int = 0
    public var updateTimer: Timer? = nil
    public var timerInterval: TimeInterval = 0.0
    
    public var config: Config
    public var mode: BinggerMode = .desktop
    
    init() {
        guard let configuration = Config.initConfig()  else {
            fatalError("@gchriswill -> Ternimating due to nil configuration")
        }
        
        config = configuration
    }
    
    func reset() -> Void {
        timerIndex = 0
        timerInterval = 0.0
        mode = .desktop
        updateTimer?.invalidate()
    }
}

