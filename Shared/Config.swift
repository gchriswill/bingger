//
//  Config.swift
//  Bingger
//
//  Created by Christopher Gonzalez on 1/9/19.
//  Copyright © 2019 Parthenon Studios. All rights reserved.
//

import Foundation

public struct Config: Decodable {
    
    let BinggerIntervals: [String: Int]
    let BinggerUserAgents: [String: String]
    
    public enum BinggerMode: String {
        case desktop = "Desktop"
        case mobile = "Mobile"
        case edge = "Edge"
    }
    
    private enum CodingKeys: String, CodingKey {
        case BinggerIntervals, BinggerUserAgents
    }
    
    public static func initConfig() -> Config? {
        
        guard let url = Bundle.main.url(forResource: "config", withExtension: "plist") else {
            return nil
        }
        
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        
        guard let configuration = try? PropertyListDecoder().decode(Config.self, from: data) else {
            return nil
        }
        
        return configuration
    }
}
