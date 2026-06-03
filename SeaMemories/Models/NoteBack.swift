//
//  NoteBack.swift
//  SeaMemories
//
//  A short response left in reply to someone else's bottle note.
//  Mocked locally for Phase 2 — supports "leave a note back" later.
//

import Foundation

struct NoteBack: Identifiable, Equatable {
    let id: UUID
    let parentBottleID: UUID
    let body: String
    let tag: String
    let createdText: String

    init(
        id: UUID = UUID(),
        parentBottleID: UUID,
        body: String,
        tag: String,
        createdText: String = "just now"
    ) {
        self.id = id
        self.parentBottleID = parentBottleID
        self.body = body
        self.tag = tag
        self.createdText = createdText
    }
}
