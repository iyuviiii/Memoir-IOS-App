//
//  Data model.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 11/12/25.
//

import Foundation
import FirebaseFirestore

struct Thought {
    
    let id: String
    var title: String
    var category: String
    let date: Timestamp
    var imageUrl: String?   
    var isPinned: Bool = false
    
    // INIT
    init(
        id: String = UUID().uuidString,
        title: String,
        category: String,
        date: Timestamp = Timestamp(),
        imageUrl: String? = nil
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.date = date
        self.imageUrl = imageUrl
    }

    // Firestore read
    init?(document: DocumentSnapshot) {
        let data = document.data()
        guard
            let title = data?["title"] as? String,
            let category = data?["category"] as? String,
            let date = data?["date"] as? Timestamp
        else { return nil }
        
        self.id = document.documentID
        self.title = title
        self.category = category
        self.date = date
        self.imageUrl = data?["imageUrl"] as? String
    }

    // Firestore save
    var toDict: [String: Any] {
        return [
            "title": title,
            "category": category,
            "date": date,
            "imageUrl": imageUrl ?? ""
        ]
    }
}
