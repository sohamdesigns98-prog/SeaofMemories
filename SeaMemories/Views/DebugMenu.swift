//
//  DebugMenu.swift
//  SeaMemories
//
//  Created by Arya on 5/6/2026.
//

import SwiftUI

struct DebugMenu: View
{
    var body: some View
    {
        VStack()
        {
            Button("sample add dummy data to Firestore")
            {
                //add function to call on Firestore
                Task
                {
                    await FirestoreManager.addBottle()
                    
                }
            }
        }
    }
}
