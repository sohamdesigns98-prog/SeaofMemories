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
    
    static let TEMPlocation: [String] = ["Paddy’s Markets (Haymarket)","Redfern Station","Darling Harbour","Town Hall Station (George Street)","Hyde Park","Glebe Foreshore","King Street, Newtown","Sydney Cricket Ground (SCG)","Circular Quay (Wharf 3)","Kirribilli","Lavender Bay","Coogee Beach","Ashfield","Bondi Icebergs","Echo Point & The Three Sisters"]
    
    static let TEMPdistance: [Double] = [0.7 , 0.9 , 1.2 , 1.4 , 1.7 , 2.1 , 2.3 , 2.5 , 2.7 , 4.3 , 4.5 , 6.8 , 6.8 , 7.1 , 83.7]
    
    static func addDistanceDataA() async
    {
        for index in 0...TEMPlocation.count - 1
        {
            do
            {
                
                let ref = try await db.collection("locations").addDocument(data:
                    [
                        "locationName": TEMPlocation[index],
                        "distance": TEMPdistance[index]
                    ]
                                                                           
                )
                print(ref.documentID)
            }
            catch
            {
                print("error with addDistanceDataA() - \(error)")
            }
            
        }
    }
    
    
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
                    "title": inputBottle.title,
                    "content": inputBottle.body,
                    "year": (Calendar(identifier: .gregorian).dateComponents([.year], from: .now).year)!,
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
                    document.data()["title"] as? String ?? "A story.",
                    document.data()["content"] as? String ?? "Content.",
                    tag: " ",
                    time: ["\(document.data()["year"] ?? "2000")" as String],
                    place: [document.data()["suburb"] as? String ?? "EARTH"],
                    feeling: [document.data()["emotion"] as? String ?? "EMOTION"]
                ))
            }
        }
        catch
        {
            print("error when fetching bottles into memories - \(error)")
        }
        
        for index in 0...returnArray.count-1
        {
            print(returnArray[index])
        }
        
        
        return returnArray
    }
    
    static func fetchLocationsForSelection() async -> [PlaceOption]
    {
        var returnArray: [PlaceOption] = []
        do
        {
            //for PlaceOption, the summary will be needed
            //maybe only use already fetched bottles for finding majority emotion and count
            //and then use DB("locations") to get distance
            //if we're filtering, we can use results from filter to get count
            //and then how many emotions in each place?
            //another filter for each emotion?
            //take in input of [Bottle] and then output for filter result
        }
        
        return returnArray
    }
    

}


