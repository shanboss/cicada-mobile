//
//  EventManager.swift
//  cicada-mobile
//
//  Created by Manu Shanbhog  on 2/15/26.
//

import Observation
import Supabase

@Observable
class EventManager {
    var events: [Event] = []

    func fetchEvents() async {
        do {
            let fetched: [Event] = try await supabase
                .from("events")
                .select()
                .execute()
                .value
            self.events = fetched
        } catch {
            print("Failed to fetch events:", error)
        }
    }
}

