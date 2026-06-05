//
//  FirebaseFirestore.swift
//  SeaMemories
//
//  Created by Arya on 5/6/2026.
//

import FirebaseCore
import FirebaseFirestore

final class FirestoreManager
{
    static let db = Firestore.firestore()
    
    static func addBottle() async
    {
        do
        {
            let ref = try await db.collection("notes").addDocument(data:
                [
                    "content": "THIS IS A NOTE YIPEE",
                    "year": 1992,
                    "emotion": 4,
                    "suburb": 2
                ]
            )
            print("okay with addBottle() - \(ref.documentID)")
        }
        catch
        {
            print("error using addBottle() - \(error)")
        }
    }
}


