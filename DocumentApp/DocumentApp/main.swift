//
//  main.swift
//  DocumentApp
//
//  Created by Justin Miller on 6/2/26.
//

import Foundation

func printMyDoc() {

    let doc = Document(
        title: "Foo",
        description: nil,
        tags: ["one", "two", "three"],
        text: "The body goes here! It's pretty great.",
//        text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. In erat mauris, faucibus quis pharetra sit amet, pretium ac libero. Etiam vehicula eleifend bibendum. Morbi gravida metus ut sapien condimentum sodales mollis augue sodales. Vestibulum quis quam at sem placerat aliquet. Curabitur a felis at sapien ullamcorper fermentum. Mauris molestie arcu et lectus iaculis sit amet eleifend eros posuere. Fusce nec porta orci.",
        date: Date.now
    )

    print(doc.serialized)

}

printMyDoc()
