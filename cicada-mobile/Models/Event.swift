//
//  Event.swift
//  cicada-mobile
//
//  Created by Manu Shanbhog  on 2/15/26.
//

import Foundation

struct Event: Decodable, Identifiable {
    let id: Int8
    let event_title: String
    let desc: String
    let ticket_price: Float?
    let image: String
    let created_at: Date?
    let date: String?
}

