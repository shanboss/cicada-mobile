//
//  EventsView.swift
//  cicada-mobile
//

import SwiftUI
import Supabase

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

struct EventsView: View {
    @State private var eventManager = EventManager()

    var body: some View {
        NavigationStack {
            ZStack {
                // Dark gradient background: purple -> indigo -> pink
                LinearGradient(
                    colors: [Color.purple.opacity(0.9), Color.indigo.opacity(0.9), Color.pink.opacity(0.9)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                       

                        if eventManager.events.isEmpty {
                            Text("Upcoming events will appear here.")
                                .font(CicadaTheme.body)
                                .foregroundColor(CicadaTheme.textSecondary)
                                .padding(.horizontal)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(eventManager.events) { event in
                                    EventCard(event: event)
                                }
                            }
                            .padding(.horizontal)
                            .refreshable { await eventManager.fetchEvents() }
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Cicada Events")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await eventManager.fetchEvents() }
        }
    }
}

struct EventCard: View {
    let event: Event
    @State private var imageAspect: CGFloat? = nil

    var body: some View {
        if #available(iOS 26.0, *) {
            VStack(alignment: .leading, spacing: 10) {
                if let url = URL(string: event.image) {
                    CachedEventImage(url: url, onLoad: { uiImage in
                        if imageAspect == nil {
                            imageAspect = uiImage.size.height == 0 ? nil : (uiImage.size.width / uiImage.size.height)
                        }
                    })
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .aspectRatio(imageAspect, contentMode: .fit)
                }
                
                Text(event.event_title)
                    .font(CicadaTheme.headline)
                    .foregroundColor(CicadaTheme.textPrimary)
                
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .foregroundColor(CicadaTheme.accent)
                    if let dateString = event.date, let parsed = DateFormatter.eventDate.date(from: dateString) {
                        Text(parsed, style: .date)
                            .foregroundColor(CicadaTheme.textSecondary)
                    } else if let created = event.created_at {
                        Text(created, style: .date)
                            .foregroundColor(CicadaTheme.textSecondary)
                    } else {
                        Text("TBD")
                            .foregroundColor(CicadaTheme.textSecondary)
                    }
                }
                .font(CicadaTheme.subheadline)
                
                if !event.desc.isEmpty {
                    Text(event.desc)
                        .font(CicadaTheme.footnote)
                        .foregroundColor(CicadaTheme.textSecondary)
                }
            }
            .padding(14)
            .background(
                Rectangle()
                    .fill(Color.clear)
                    .glassEffect(.regular.tint(.black).interactive(), in: .rect(cornerRadius: 16))
            )
            .shadow(color: Color.black.opacity(0.35), radius: 18, x: 0, y: 10)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if let url = URL(string: event.image) {
                    CachedEventImage(url: url, onLoad: { uiImage in
                        if imageAspect == nil {
                            imageAspect = uiImage.size.height == 0 ? nil : (uiImage.size.width / uiImage.size.height)
                        }
                    })
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .aspectRatio(imageAspect, contentMode: .fit)
                }
                Text(event.event_title)
                    .font(CicadaTheme.headline)
                    .foregroundColor(CicadaTheme.textPrimary)
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .foregroundColor(CicadaTheme.accent)
                    if let dateString = event.date, let parsed = DateFormatter.eventDate.date(from: dateString) {
                        Text(parsed, style: .date)
                            .foregroundColor(CicadaTheme.textSecondary)
                    } else if let created = event.created_at {
                        Text(created, style: .date)
                            .foregroundColor(CicadaTheme.textSecondary)
                    } else {
                        Text("TBD")
                            .foregroundColor(CicadaTheme.textSecondary)
                    }
                }
                .font(CicadaTheme.subheadline)
                if !event.desc.isEmpty {
                    Text(event.desc)
                        .font(CicadaTheme.footnote)
                        .foregroundColor(CicadaTheme.textSecondary)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.thinMaterial)
            )
            .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 8)
        }
    }
}

fileprivate final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    func image(for url: NSURL) -> UIImage? { cache.object(forKey: url) }
    func insert(_ image: UIImage, for url: NSURL) { cache.setObject(image, forKey: url) }
}

struct CachedEventImage: View {
    let url: URL
    var onLoad: ((UIImage) -> Void)? = nil
    @State private var uiImage: UIImage?
    @State private var isLoading = false

    var body: some View {
        ZStack {
            if let uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .interpolation(.medium)
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(CicadaTheme.cardBackground.opacity(0.2))
                ProgressView().tint(CicadaTheme.accent)
            }
        }
        .clipped()
        .task { await load() }
    }

    private func load() async {
        let nsurl = url as NSURL
        if let cached = ImageCache.shared.image(for: nsurl) {
            self.uiImage = cached
            onLoad?(cached)
            return
        }
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .returnCacheDataElseLoad
            let (data, _) = try await URLSession.shared.data(for: request)
            if let image = downscaleImage(data: data, maxDimension: 1600) {
                ImageCache.shared.insert(image, for: nsurl)
                await MainActor.run {
                    self.uiImage = image
                    onLoad?(image)
                }
            }
        } catch {
            // ignore errors for now
        }
    }

    private func downscaleImage(data: Data, maxDimension: CGFloat) -> UIImage? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        let scale = min(maxDimension / max(size.width, size.height), 1)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

#Preview {
    EventsView()
}

