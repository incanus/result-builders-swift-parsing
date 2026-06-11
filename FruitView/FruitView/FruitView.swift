//
//  FruitView.swift
//  FruitView
//
//  Created by Justin R. Miller on 5/26/26.
//

import SwiftUI
import Foundation
import Parsing

struct FruitView: View {

    static var parser = LanguageParser(fruits: [])

    @State var fruits = [
        Fruit(name: "Lime",      color: .green),
        Fruit(name: "Lemon",     color: .yellow),
        Fruit(name: "Orange",    color: .orange),
        Fruit(name: "Cherry",    color: .red),
        Fruit(name: "Grape",     color: .purple),
        Fruit(name: "Blueberry", color: .blue)
    ]

    @State var promptVisible = false
    @State var commandText = ""
    @State var statusMessage = ""

    @FocusState var promptFocused

    var body: some View {
        ZStack {
            Color(white: 0.8).ignoresSafeArea()
            VStack {
                ForEach(fruits) { fruit in
                    Button(
                        action: {
                            moveUp(fruit)
                        },
                        label: {
                            Text(fruit.name)
                                .foregroundStyle(.black)
                                .frame(width: 200)
                                .padding()
                        }
                    )
                    .background(fruit.color)
                    .cornerRadius(10)
                }
                .onAppear
                    { FruitView.parser.fruits = fruits }
                .onChange(of: fruits,
                    { FruitView.parser.fruits = fruits })
                Spacer().frame(height: 20)
                Button(
                    "",
                    systemImage: "gearshape.2",
                    action: {
                        promptVisible.toggle()
                        promptFocused = promptVisible
                    }
                )
                .buttonStyle(.plain)
                Spacer().frame(height: 20)
                VStack {
                    TextField(">", text: $commandText)
                        .textInputAutocapitalization(.never)
                        .multilineTextAlignment(.center)
                        .disableAutocorrection(true)
                        .focused($promptFocused)
                        .onChange(of: commandText, {
                            do {
                                if commandText.count > 0 {
                                    _ = try FruitView.parser.parse(commandText)
                                    statusMessage = "✅"
                                } else {
                                    statusMessage = ""
                                }
                            } catch {
                                statusMessage = ""
                                debugPrint(error, to: &statusMessage)
                            }
                        })
                        .onSubmit {
                            if statusMessage == "✅" {
                                let move = try! FruitView.parser.parse(commandText)
                                handleMove(move)
                                commandText = ""
                                statusMessage = ""
                            }
                            promptFocused = true
                        }
                    TextEditor(text: $statusMessage)
                        .font(.custom("Courier New", size: 12))
                        .scrollContentBackground(.hidden)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(statusMessage == "✅" ? .black : .red)
                        .frame(width: 300, height: 100)
                }
                .frame(width: 300)
                .opacity(promptVisible ? 1 : 0)
            }
        }
    }

    func moveUp(_ sender: Fruit) {
        if let index = fruits.firstIndex(where: { $0 == sender }) {
            withAnimation {
                let mover = fruits.remove(at: index)
                if index == 0 {
                    fruits.append(mover)
                } else {
                    fruits.insert(mover, at: index - 1)
                }
            }
        }
    }

    func handleMove(_ move: Move) {
        withAnimation {
            let mover = fruits.remove(at: move.source)
            fruits.insert(mover, at: move.destination)
        }
    }

}

#Preview {
    FruitView()
}
