//
//  Document.swift
//  DocumentApp
//
//  Created by Justin Miller on 6/2/26.
//

import Foundation

struct Document {

    let title: String
    let description: String?
    let tags: [String]
    let text: String
    let date: Date
    let version = 1.0

    @DocumentBuilder var serialized: String {
        "Title: "
        title
        "\n"

        "Description: "
        if let description { description }
        "\n"

        "Tags: "
        for tag in tags { tag }
        "\n"

        if text.count <= 100 { "Body: "    + text }
        else                 { "Summary: " + text }
        "\n"

        "Date: "
        date
        "\n"

        "Version: "
        version
        "\n"
    }

}

@resultBuilder
struct DocumentBuilder {

    //
    // Required for any builder. Defines the type of building blocks
    // and how to join them together.
    //
    // Here, we join strings end-to-end without delimiter.
    //
    static func buildBlock(_ components: String...) -> String {
        components.joined()
    }

    //
    // Required for any standalone `if` control flow. Defines the
    // implicit `else` content.
    //
    // Here, we just output the `if` part unchanged and output `NULL`
    // for the `else` part.
    //
    static func buildOptional(_ component: String?) -> String {
        component ?? "NULL"
    }

    //
    // First half of requirement for `if`/`else` control flow. Defines
    // the `if` output.
    //
    // Here, we output the `if` part unchanged.
    //
    static func buildEither(first component: String) -> String {
        component
    }

    //
    // Second half of requirement for `if`/`else` control flow. Defines
    // the `else` output.
    //
    // Here, we truncate the `else` part and add ellipses.
    //
    static func buildEither(second component: String) -> String {
        component.prefix(100) + "..."
    }

    //
    // Required for any looping control flow such as `for` loops.
    //
    // Here, we joined array elements with a pipe delimiter.
    //
    static func buildArray(_ components: [String]) -> String {
        components.joined(separator: "|")
    }

    //
    // Only required after using any other `buildExpression` blocks,
    // to handle the default type of content.
    //
    // Here, we just output elements unchanged.
    //
    static func buildExpression(_ value: String) -> String {
        value
    }

    //
    // Required to turn `Date` types into our building block type,
    // `String`. The "spec" calls for ISO8601 formatting.
    //
    static func buildExpression(_ value: Date) -> String {
        value.ISO8601Format()
    }

    //
    // Required to turn `Double` types into our building block type,
    // `String`.
    //
    static func buildExpression(_ value: Double) -> String {
        String(value)
    }

    //
    // Finally, this builder will output `String` content, so let's
    // package it up for final output with the "spec"-required header
    // and footer.
    //
    // If the spec called for `Data` as the final output, we could
    // instead here return a `Data` type and call `data(using:)` on
    // the built-up `String`.
    //
    static func buildFinalResult(_ component: String) -> String {
        "---BEGIN DOCUMENT---\n" +
        component +
        "---END DOCUMENT---\n"
    }

}
