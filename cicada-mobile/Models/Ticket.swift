//
//  Tickets.swift
//  cicada-mobile
//
//  Created by Manu Shanbhog  on 2/15/26.
//

import Foundation
#if DEBUG
import CoreImage
import UIKit
#endif

struct Ticket: Decodable, Identifiable {
    let id: UUID
    let ticket_number: String
    let event_id: Int8?
    let purchase_date: Date
    let qr_code_data: String
    let customer_name: String
}

#if DEBUG
extension Ticket {
    static func preview(seed: Int64 = 1, id: UUID? = nil, purchaseDate: Date = Date()) -> Ticket {
        let uuid = id ?? UUID(uuidString: "00000000-0000-0000-0000-" + String(format: "%012lld", seed)) ?? UUID()
        return Ticket(
            id: uuid,
            ticket_number: "CIC-\(1000 + seed)",
            event_id: Int8(seed),
            purchase_date: purchaseDate,
            qr_code_data: Self.qrDataURL(for: "CIC-\(1000 + seed)"),
            customer_name: "Manu Shanbhog"
        )
    }

    private static func qrDataURL(for string: String) -> String {
        let context = CIContext()
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return "" }
        filter.setValue(Data(string.utf8), forKey: "inputMessage")
        guard let ciImage = filter.outputImage,
              let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return "" }
        let uiImage = UIImage(cgImage: cgImage)
        guard let png = uiImage.pngData() else { return "" }
        return "data:image/png;base64,\(png.base64EncodedString())"
    }
}
#endif
