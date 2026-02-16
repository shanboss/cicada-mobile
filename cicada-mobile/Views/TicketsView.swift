//
//  TicketsView.swift
//  cicada-mobile
//

import SwiftUI
import Supabase


struct TicketsView: View {
    // Decodes a data URL string like "data:image/png;base64,...." into a SwiftUI Image
    private func imageFromDataURL(_ dataURLString: String) -> Image? {
        // Split on comma to separate metadata from base64 data
        guard let commaIndex = dataURLString.firstIndex(of: ",") else { return nil }
        let metadata = String(dataURLString[..<commaIndex])
        let base64PartStart = dataURLString.index(after: commaIndex)
        let base64String = String(dataURLString[base64PartStart...])
        // Ensure it's base64 encoded
        guard metadata.contains("base64") else { return nil }
        guard let data = Data(base64Encoded: base64String) else { return nil }
        #if canImport(UIKit)
        if let uiImage = UIImage(data: data) {
            return Image(uiImage: uiImage)
        }
        #elseif canImport(AppKit)
        if let nsImage = NSImage(data: data) {
            return Image(nsImage: nsImage)
        }
        #endif
        return nil
    }

    @State private var ticketManager: TicketManager
    @State private var selectedTicket: Ticket? = nil

    init(ticketManager: TicketManager = TicketManager()) {
        _ticketManager = State(initialValue: ticketManager)
    }

    private var upcomingTickets: [Ticket] {
        ticketManager.tickets
            .filter { (ticketManager.eventDate(for: $0) ?? $0.purchase_date) >= Date() }
            .sorted { (ticketManager.eventDate(for: $0) ?? $0.purchase_date) < (ticketManager.eventDate(for: $1) ?? $1.purchase_date) }
    }

    private var expiredTickets: [Ticket] {
        ticketManager.tickets
            .filter { (ticketManager.eventDate(for: $0) ?? $0.purchase_date) < Date() }
            .sorted { (ticketManager.eventDate(for: $0) ?? $0.purchase_date) > (ticketManager.eventDate(for: $1) ?? $1.purchase_date) }
    }

    @ViewBuilder
    private func ticketRow(_ ticket: Ticket, isExpired: Bool) -> some View {
        Button {
            selectedTicket = ticket
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                if let title = ticketManager.eventTitle(for: ticket) {
                    Text(title)
                        .font(CicadaTheme.headline)
                        .foregroundColor(CicadaTheme.textPrimary)
                } else {
                    Text(ticket.ticket_number)
                        .font(CicadaTheme.headline)
                        .foregroundColor(CicadaTheme.textPrimary)
                }

                if let eventDate = ticketManager.eventDate(for: ticket) {
                    Text(eventDate, style: .date)
                        .font(CicadaTheme.footnote)
                        .foregroundColor(CicadaTheme.textSecondary)
                }

                if isExpired {
                    Text("ticket expired")
                        .font(CicadaTheme.footnote)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.9))
                        .clipShape(Capsule())
                }

                if let qrImage = imageFromDataURL(ticket.qr_code_data) {
                    ZStack {
                        qrImage
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(maxWidth: 200, maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(CicadaTheme.accent.opacity(0.2), lineWidth: 1)
                            )
                        if isExpired {
                            Rectangle()
                                .fill(Color.red.opacity(0.85))
                                .frame(width: 6)
                                .rotationEffect(.degrees(45))
                                .frame(maxWidth: 200, maxHeight: 200)
                            Rectangle()
                                .fill(Color.red.opacity(0.85))
                                .frame(width: 6)
                                .rotationEffect(.degrees(-45))
                                .frame(maxWidth: 200, maxHeight: 200)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                CicadaTheme.background.ignoresSafeArea()

                VStack(spacing: 16) {

                    if ticketManager.tickets.isEmpty {
                        Text("Purchased tickets will appear here.")
                            .font(CicadaTheme.body)
                            .foregroundColor(CicadaTheme.textSecondary).padding(24).multilineTextAlignment(.center)
                    } else {
                        List {
                            if !upcomingTickets.isEmpty {
                                Section("Upcoming") {
                                    ForEach(upcomingTickets) { ticket in
                                        ticketRow(ticket, isExpired: false)
                                    }
                                }
                            }
                            if !expiredTickets.isEmpty {
                                Section("Expired") {
                                    ForEach(expiredTickets) { ticket in
                                        ticketRow(ticket, isExpired: true)
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("My Tickets")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                #if !DEBUG
                await ticketManager.fetchTickets()
                #endif
            }
            .sheet(item: $selectedTicket) { ticket in
                TicketDetailCard(ticket: ticket,
                                 eventTitle: ticketManager.eventTitle(for: ticket),
                                 eventDate: ticketManager.eventDate(for: ticket),
                                 customerName: ticket.customer_name,
                                 qrImage: imageFromDataURL(ticket.qr_code_data)) {
                    selectedTicket = nil
                }
            }
        }
        
    }
    

}

private struct TicketDetailCard: View {
    let ticket: Ticket
    let eventTitle: String?
    let eventDate: Date?
    let customerName: String?
    let qrImage: Image?
    let onClose: () -> Void

    var body: some View {
        ZStack {
            CicadaTheme.background.ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(CicadaTheme.textPrimary)
                            .padding(10)
                            .background(CicadaTheme.cardBackground.opacity(0.6))
                            .clipShape(Circle())
                    }
                }
                .padding([.top, .horizontal])

                VStack(spacing: 16) {
                    Text(eventTitle ?? ticket.ticket_number)
                        .font(CicadaTheme.title2)
                        .foregroundColor(CicadaTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    if let qrImage {
                        qrImage
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(maxWidth: 320, maxHeight: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(CicadaTheme.accent.opacity(0.25), lineWidth: 1)
                            )
                            .padding(.horizontal)
                    }

                    VStack(spacing: 8) {
                        if let eventDate {
                            Text(eventDate, style: .date)
                                .font(CicadaTheme.body)
                                .foregroundColor(CicadaTheme.textSecondary)
                        }
                        if let customerName {
                            Text(customerName)
                                .font(CicadaTheme.body)
                                .foregroundColor(CicadaTheme.textSecondary)
                        }
                    }
                }
                Spacer()
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
#Preview {
    TicketsView(ticketManager: .previewFilled()).preferredColorScheme(ColorScheme.dark)
}

