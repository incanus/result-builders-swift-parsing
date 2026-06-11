//
//  ParserTests.swift
//  ParserTests
//
//  Created by Justin Miller on 5/31/26.
//

import Testing
import SwiftUI
import Parsing

struct ParserTests {

    static let fruits = [
        Fruit(name: "Lime",      color: .green),
        Fruit(name: "Lemon",     color: .yellow),
        Fruit(name: "Orange",    color: .orange),
        Fruit(name: "Cherry",    color: .red),
        Fruit(name: "Grape",     color: .purple),
        Fruit(name: "Blueberry", color: .blue)
    ]

    static func parse(_ phrase: String) throws -> Move {
        return try LanguageParser(fruits: fruits).parse(phrase)
    }

    @Test func testMoveToAbsolutePositionShort() throws {
        #expect(try ParserTests.parse("move lemon to 3") == Move(source: 1, destination: 3))
    }

    @Test func testMoveToAbsolutePositionLong() throws {
        #expect(try ParserTests.parse("move lemon to position 3") == Move(source: 1, destination: 3))
    }

    @Test func testToAbsolutePositionShort() throws {
        #expect(try ParserTests.parse("grape to 2") == Move(source: 4, destination: 2))
    }

    @Test func testToAbsolutePositionLong() throws {
        #expect(try ParserTests.parse("grape to position 2") == Move(source: 4, destination: 2))
    }

    @Test func testBadPositionKeywordStart() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("grape to xposition 3")
        }
    }

    @Test func testBadPositionKeywordEnd() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("grape to positionx 3")
        }
    }

    @Test func testBadPositionKeyword() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("grape to leapfrog 3")
        }
    }

    @Test func testBadSourceFruit() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("move blurg to position 0")
        }
    }

    @Test func testRelativePositionImplicit() throws {
        #expect(try ParserTests.parse("move lime to before grape") == Move(source: 0, destination: 3))
    }

    @Test func testRelativePositionExplicit() throws {
        #expect(try ParserTests.parse("grape to 1 after lime") == Move(source: 4, destination: 1))
    }

    @Test func testBadDestinationFruit() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("blueberry to 3 before glork")
        }
    }

    @Test func testBadSentence() throws {
        #expect(throws: (any Error).self) {
            try ParserTests.parse("sdafl  asdot oto 233")
        }
    }

    @Test func testCasingAndSpacing() throws {
        #expect(try ParserTests.parse("MoVE   LEMON  to 2 before   GRape  ") == Move(source: 1, destination: 2))
    }

    @Test func testOverRange() throws {
        #expect(try ParserTests.parse("lime to 8 after lemon") == Move(source: 0, destination: 5))
    }

    @Test func testUnderRange() throws {
        #expect(try ParserTests.parse("lemon to 7 before orange") == Move(source: 1, destination: 0))
    }

}
