//
//  Fruit.swift
//  FruitView
//
//  Created by Justin Miller on 5/31/26.
//

import SwiftUI

struct Fruit: Identifiable, Equatable {

    let id = UUID()

    var name: String
    var color: Color

}
