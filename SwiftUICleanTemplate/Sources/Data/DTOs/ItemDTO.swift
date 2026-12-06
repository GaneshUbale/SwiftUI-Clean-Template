//
//  ItemDTO.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

struct ItemDTO: Decodable {
    let id: Int
    let title: String
    let completed: Bool

    func toDomain() -> Item {
        Item(id: id, title: title, isCompleted: completed)
    }
}
