//
//  TicketManager.swift
//  cicada-mobile
//
//  Created by Manu Shanbhog  on 2/15/26.
//

import Observation
import Supabase
import Foundation

private extension DateFormatter {
    static let eventDate: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(secondsFromGMT: 0)
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()
}

@Observable
class TicketManager {
    var tickets: [Ticket] = []
    var eventDatesByID: [Int8: Date] = [:]
    var eventTitlesByID: [Int8: String] = [:]

    func fetchTickets() async {
        do {
            // Fetch tickets
            tickets = try await supabase
                .from("tickets")
                .select()
                .execute()
                .value

            // Fetch events to obtain their event_date
            let events: [Event] = try await supabase
                .from("events")
                .select()
                .execute()
                .value

            // Build maps from event id to event_date and event_title
            var dateMap: [Int8: Date] = [:]
            var titleMap: [Int8: String] = [:]
            for event in events {
                // Title map
                titleMap[event.id] = event.event_title

                // Date map
                if let dateString = event.date, let parsed = DateFormatter.eventDate.date(from: dateString) {
                    dateMap[event.id] = parsed
                } else if let created = event.created_at {
                    dateMap[event.id] = created
                }
            }
            self.eventDatesByID = dateMap
            self.eventTitlesByID = titleMap
        } catch {
            print(error)
        }
    }

    func eventDate(for ticket: Ticket) -> Date? {
        guard let eventID = ticket.event_id else { return nil }
        return eventDatesByID[eventID]
    }

    func eventTitle(for ticket: Ticket) -> String? {
        guard let eventID = ticket.event_id else { return nil }
        return eventTitlesByID[eventID]
    }
    
    
}

#if DEBUG
extension TicketManager {
    static func previewFilled() -> TicketManager {
        let mgr = TicketManager()
        mgr.tickets = [
            .preview(seed: 1, id: UUID(uuidString: "11111111-1111-1111-1111-111111111111"), purchaseDate: Calendar.current.date(from: DateComponents(year: 2022, month: 6, day: 11))!),
            .preview(seed: 2, id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!),
            .preview(seed: 3, id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!)
        ]
        mgr.eventDatesByID = [
            1: Calendar.current.date(from: DateComponents(year: 2022, month: 7, day: 1))!,
            2: Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: 15))!,
            3: Calendar.current.date(from: DateComponents(year: 2026, month: 8, day: 20))!
        ]
        mgr.eventTitlesByID = [
            1: "Summer Concert 2022",
            2: "Spring Gala 2026",
            3: "Music Festival 2026"
        ]
        return mgr
    }
}
#endif

