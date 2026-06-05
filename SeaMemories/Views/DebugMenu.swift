//
//  DebugMenu.swift
//  SeaMemories
//
//  Created by Arya on 5/6/2026.
//

import SwiftUI

struct DebugMenu: View
{
    @State private var getRotated: Double = 0
    var body: some View
    {
        VStack()
        {
            Rectangle()
                .frame(width: 100, height:10)
                .rotationEffect(.degrees(getRotated))
                .onAppear()
                {
                    getRotated = 360
                }
                .animation(
                    .linear(duration: 2)
                        .repeatForever(autoreverses: false),
                    value: getRotated
                )
                
            Button("sample add dummy data to Firestore")
            {
                Task
                {
                    await FirestoreManager.addBottle()
                }
            }
            Button("fetchBottles()")
            {
                Task
                {
                    await FirestoreManager.fetchBottles()
                }
            }
            Button("fetchBottlesIntoMemories()")
            {
                Task
                {
                    await FirestoreManager.fetchBottlesIntoMemories()
                }
            }
        }
    }
}
