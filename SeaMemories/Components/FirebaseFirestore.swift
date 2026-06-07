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
    
    static func addBottleDummyData() async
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

    
    static func newBottle(inputBottle: Bottle) async
    {
        do
        {
            let ref = try await db.collection("notes").addDocument(data:
                [
                    "content": inputBottle.body,
                    "year": (Calendar(identifier: .gregorian).dateComponents([.year], from: .now).year)!,
//                    "emotion": "TESTINGDATA",
//                    "suburb": "TESTINGDATA"
                    "emotion": inputBottle.tag,
                    "suburb": inputBottle.placeTag
                    //currently commented out as the tags aren't suitable for the database and would be problematic. using dummy data here
                ]
            )
            print("newBottle() - \(ref.documentID)")
        }
        catch
        {
            print("newBottle() ERROR - \(error)")
        }
    }
    
    static func fetchBottles() async
    {
        do
        {
            let snapshot = try await db.collection("notes")
                .whereField("year", isEqualTo: 2025)
                .getDocuments()
            for document in snapshot.documents
            {
                print("\(document.documentID) is \(document.data())")
            }
        }
        catch
        {
            print("error with fetchBottles() - \(error)")
        }
    }
    
    static func fetchBottlesIntoMemories() async -> [Memory]
    {
        var returnArray: [Memory] = []
        do
        {
            let snapshot = try await db.collection("notes")
                .getDocuments()
            for document in snapshot.documents
            {
                returnArray.append(MemoryPool.mem(
                    document.documentID,
                    document.data()["content"] as? String ?? "UNABLETOGETCONTENT",
                    tag: "DATABASETAG",
                    time: [document.data()["year"] as? String ?? "9999"],
                    place: [document.data()["suburb"] as? String ?? "EARTH"],
                    feeling: [document.data()["emotion"] as? String ?? "EMOTION"]
                ))
            }
        }
        catch
        {
            print("error when fetching bottles into memories - \(error)")
        }
        
//        for index in 0...returnArray.count-1
//        {
//            print(returnArray[index])
//        }
        
        
        return returnArray
    }
    

}


