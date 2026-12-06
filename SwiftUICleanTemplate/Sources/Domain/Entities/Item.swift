//
//  Item.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

struct Item: Identifiable, Hashable {
    let id: Int
    let title: String
    var isCompleted: Bool
}
