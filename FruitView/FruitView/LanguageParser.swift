//
//  LanguageParser.swift
//  FruitView
//
//  Created by Justin R. Miller on 5/26/26.
//

import Parsing

//
// Encode a move instruction by positions (e.g. from position 2 to position 4). `Equatable` to support test assertions.
//
struct Move: Equatable {

    var source: Int
    var destination: Int

}

//
// Encode ordering relative to a position (a string since we'll create using a parsed raw value)
//
enum Ordering: String {

    case before
    case after
    case unspecified

}

//
// Encode an absolute or relative destination
//
// Examples:
//
// 0 unspecified 3 - 3rd position
// 2 before      5 - 2 positions before 5th position
// 0 after       4 - immediately after 4th position
//
struct Destination {

    var stride:   Int
    var ordering: Ordering
    var index:    Int

}

//
// Consume a keyword (e.g. "position") case-insensitively and map to a string
//
struct KeywordParser: Parser {

    var keyword: String

    var body: some Parser<Substring, String> {
        StartsWith(keyword) { $0.uppercased() == $1.uppercased() }
            .map(String.init)
    }

    init(_ keyword: String) {
        self.keyword = keyword
    }

}

//
// Consume a series of non-spaces (presumably, a fruit name) and map to a string.
//
struct FruitParser: Parser {

    var body: some Parser<Substring, String> {
        Prefix { $0 != " " }
            .map(String.init)
    }

}

//
// Return a source position number from consuming (optionally) "move", then a valid fruit name
//
struct SourceParser: Parser {

    var fruits: [Fruit]

    func parse(_ input: inout Substring) throws -> Int {
        let parser = Parse {
            Skip {
                Optionally {
                    KeywordParser("move")
                    Whitespace()
                }
            }
            FruitParser()
            Skip { Whitespace() }
        }
        let fruitName = try parser.parse(&input)
        guard let index = fruits.firstIndex(where: { $0.name.uppercased() == fruitName.uppercased() }) else {
            throw LanguageParsingError.BadFruit(fruitName)
        }
        return index
    }

}

//
// Return an encoded destination matching one of two possibilities:
//
// 1. "to", then (optionally) "position", then a position number
// 2. "to", then (optionally) a count, then a relative keyword, then a valid fruit name
//
// Because the two sub-parsers within the OneOf parser need to ultimately be equivalent,
// they are encoded as follows, the first sub-parser being A and the second, B:
//
// 1. Consume (optionally) "position" & whitespace in A, which since skipped isn't required in B
// 2. Always output a 0 in A, or parse an (explicit) digit or output an (implicit 1) in B
// 3. Always output an unspecified ordering in A, or parse a string into an ordering in B
// 4. Parse a position digit mapped to a fruit name in A, or parse a string into a fruit name in B
// 5. Consume & skip optional trailing whitespace and expect an end to input in both A & B
//
// There are three values above which are not skipped (2, 3, and 4) which means the parser
// outputs a tuple of three values. We use those to build the Destination value.
//
struct DestinationParser: Parser {

    var fruits: [Fruit]

    func parse(_ input: inout Substring) throws -> Destination {
        let parser = Parse {
            Skip {
                KeywordParser("to")
                Whitespace()
            }
            OneOf {
                Parse {
                    Skip {
                        Optionally {
                            KeywordParser("position")
                            Whitespace()
                        }
                    }
                    Always(0)
                    Always<Substring, Ordering?>(Ordering.unspecified)
                    Digits(1).map {
                        $0 > fruits.count - 1 ? fruits.last!.name : fruits[$0].name
                    }
                    Skip { Optionally { Whitespace() } }
                    End()
                }
                Parse {
                    OneOf {
                        Digits(1)
                        Always(0)
                    }
                    Skip   { Whitespace() }
                    Prefix { $0 != " " }.map { Ordering(rawValue: String($0)) }
                    Skip   { Whitespace() }
                    FruitParser()
                    Skip   { Optionally { Whitespace() } }
                    End()
                }
            }
        }
        let (stride, ordering, fruitName) = try parser.parse(&input)
        guard let ordering else { throw LanguageParsingError.BadOrdering }
        guard let index = fruits.firstIndex(where: { $0.name.uppercased() == fruitName.uppercased() }) else {
            throw LanguageParsingError.BadFruit(fruitName)
        }
        return Destination(stride: stride, ordering: ordering, index: index)
    }

}

//
// The language parser consists of parsing a source, then a destination, from the input. The
// source parser returns an array index for the fruit to move, and the destination parser returns
// a Destination struct. Use the destination to calculate the (clamped) destination index, then
// construct a move instruction containing both indexes.
//
struct LanguageParser: Parser {

    var fruits: [Fruit]

    func parse(_ input: inout Substring) throws -> Move {
        let parser = Parse {
            SourceParser(fruits: fruits)
            DestinationParser(fruits: fruits)
        }
        let (sourceIndex, destination) = try parser.parse(&input)
        var destinationIndex = destination.index
        switch destination.ordering {
        case .before:
            destinationIndex -= destination.stride
            destinationIndex = max(destinationIndex, 0)
        case .after:
            destinationIndex += destination.stride
            destinationIndex = min(destinationIndex, fruits.count - 1)
        default: break
        }
        return Move(source: sourceIndex, destination: destinationIndex)
    }

}
