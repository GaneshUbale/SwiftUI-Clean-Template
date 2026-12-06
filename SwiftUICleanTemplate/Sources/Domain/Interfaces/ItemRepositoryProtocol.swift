//
//  ItemRepositoryProtocol.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

protocol ItemRepositoryProtocol {
    func fetchItems() async throws -> [Item]
}
