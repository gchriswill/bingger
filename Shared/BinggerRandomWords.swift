//
//  BBRandomWordsGenerator.swift
//  Bingger
//
//  Created by Christopher Gonzalez on 9/3/18.
//  Copyright © 2018 Parthenon Studios. All rights reserved.
//

import Foundation

public final class BinggerRandomWords {
    
    public enum BinggerRandomWordsError: String, Error {
        case nofile = "No words file found..."
        case nowords = "Words collection is empty..."
    }
    
    public static func wordsCollection() -> [String] {
        guard let wordsFilePath = Bundle.main.path(forResource: "words", ofType: "txt") else {
            print("@gchriswill -> +getWordsColection > ERROR: \(BinggerRandomWordsError.nofile.localizedDescription)")
            return [String]()
        }
        
        do {
            var words = try String(contentsOfFile: wordsFilePath).components(separatedBy: .newlines)
            _ = words.popLast()
            return words
        } catch {
            print("@gchriswill -> +getWordsCollection > Error: \(error.localizedDescription)")
            return [String]()
        }
    }
    
    public static func wordsRandom(fromCollection collection: [String], numberOfWords ammount: Int) -> String {
        guard !collection.isEmpty else {
            print("@gchriswill -> +getRandomWords > ERROR: \(BinggerRandomWordsError.nowords.localizedDescription)")
            return ""
        }
        
        let seed: Int = collection.count
        let randomNumber: Int = Int(arc4random_uniform(numericCast(seed)))
        
        switch ammount {
        case 1:
            return collection[randomNumber]
        case 2:
            let randomNumber2 = secondRandomNumber(fromSeed: seed, andFirstRandomNumber: randomNumber)
            return collection[randomNumber] + "+" + collection[randomNumber2]
        case 3:
            let randomNumber2 = secondRandomNumber(fromSeed: seed, andFirstRandomNumber: randomNumber)
            let randomNumber3 = thirdRandomNumber(fromSeed: seed, firstRandomNumber: randomNumber, andSecondRandomNumber: randomNumber2)
            return collection[randomNumber] + "+" + collection[randomNumber2] + "+" + collection[randomNumber3]
        default:
            return collection[randomNumber]
        }
    }
    
    fileprivate static func secondRandomNumber(fromSeed seed: Int, andFirstRandomNumber firstNumber: Int) -> Int {
        var secondNumber: Int = Int(arc4random_uniform(numericCast(seed)))
        while firstNumber == secondNumber {
        secondNumber = Int(arc4random_uniform(numericCast(seed)))
        }
        return secondNumber
    }
    
    fileprivate static func thirdRandomNumber(fromSeed seed: Int, firstRandomNumber firstNumber: Int, andSecondRandomNumber secondNumber: Int) -> Int {
        var thirdNumber: Int = Int(arc4random_uniform(numericCast(seed)))
        while firstNumber == thirdNumber && secondNumber == thirdNumber {
            thirdNumber = Int(arc4random_uniform(numericCast(seed)))
        }
        return thirdNumber
    }
}
