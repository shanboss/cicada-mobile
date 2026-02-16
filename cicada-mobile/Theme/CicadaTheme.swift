//
//  CicadaTheme.swift
//  cicada-mobile
//

import SwiftUI

enum CicadaTheme {
    static let background = Color.black
    static let accent = Color.indigo
    static let cardBackground = Color(white: 0.12)
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.6)

    // Monument Extended font helpers
    static let fontName = "MonumentExtended-Regular"

    static func font(_ size: CGFloat) -> Font {
        .custom(fontName, size: size)
    }

    static var largeTitle: Font { .custom(fontName, size: 34) }
    static var title2: Font { .custom(fontName, size: 22) }
    static var title3: Font { .custom(fontName, size: 20) }
    static var headline: Font { .custom(fontName, size: 17) }
    static var subheadline: Font { .custom(fontName, size: 15) }
    static var body: Font { .custom(fontName, size: 17) }
    static var footnote: Font { .custom(fontName, size: 13) }
}
