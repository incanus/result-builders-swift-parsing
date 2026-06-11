//
//  Error.swift
//  FruitView
//
//  Created by Justin Miller on 5/31/26.
//

enum LanguageParsingError: Error {

    case BadFruit(_ fruitName: String)
    case BadOrdering

}
