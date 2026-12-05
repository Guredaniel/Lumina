import Foundation

enum PhotoMediaFilter: String, CaseIterable, Identifiable {
    case all
    case photos
    case videos

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All Media"
        case .photos: "Photos"
        case .videos: "Videos"
        }
    }
}

enum PhotoSortOrder: String, CaseIterable, Identifiable, Hashable {
    case newestFirst
    case oldestFirst

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newestFirst: "Newest First"
        case .oldestFirst: "Oldest First"
        }
    }

    func sort(_ photos: [Photo]) -> [Photo] {
        photos.sorted { lhs, rhs in
            if lhs.date != rhs.date {
                return self == .newestFirst ? lhs.date > rhs.date : lhs.date < rhs.date
            }
            return lhs.url.path < rhs.url.path
        }
    }

    func sort(_ months: [PhotoMonth]) -> [PhotoMonth] {
        months.sorted { lhs, rhs in
            if lhs.year != rhs.year {
                return self == .newestFirst ? lhs.year > rhs.year : lhs.year < rhs.year
            }
            return self == .newestFirst ? lhs.month > rhs.month : lhs.month < rhs.month
        }
    }

    func sort(_ years: [Int]) -> [Int] {
        years.sorted { self == .newestFirst ? $0 > $1 : $0 < $1 }
    }
}

enum PhotoLibraryFilter {
    static func mediaCountLabel(for photos: [Photo]) -> String {
        let videoCount = photos.filter(\.isVideo).count
        let photoCount = photos.count - videoCount
        let photoLabel = "\(photoCount) photo\(photoCount == 1 ? "" : "s")"
        let videoLabel = "\(videoCount) video\(videoCount == 1 ? "" : "s")"

        if videoCount == 0 { return photoLabel }
        if photoCount == 0 { return videoLabel }
        return "\(photoLabel) · \(videoLabel)"
    }

    static func matchingAlbums(_ albums: [TripAlbum], searchText: String) -> [TripAlbum] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        return albums.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    static func dateRange(forYear year: Int, calendar: Calendar = .current) -> ClosedRange<Date>? {
        guard let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1)),
              let end = calendar.date(from: DateComponents(year: year, month: 12, day: 31)) else {
            return nil
        }
        return start...end
    }

    static func dateRange(forMonth month: PhotoMonth, calendar: Calendar = .current) -> ClosedRange<Date>? {
        guard (1...12).contains(month.month),
              let start = calendar.date(from: DateComponents(year: month.year, month: month.month, day: 1)),
              let end = calendar.dateInterval(of: .month, for: start)?.end,
              let lastDay = calendar.date(byAdding: .day, value: -1, to: end) else {
            return nil
        }
        return start...lastDay
    }

    static func filter(
        _ photos: [Photo],
        searchText: String,
        mediaType: PhotoMediaFilter,
        favoritePaths: Set<String>,
        favoritesOnly: Bool,
        locationOnly: Bool,
        dateRange: ClosedRange<Date>? = nil,
        calendar: Calendar = .current
    ) -> [Photo] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let dateBounds = dateRange.map { range -> (start: Date, endExclusive: Date?) in
            let start = calendar.startOfDay(for: range.lowerBound)
            let end = calendar.startOfDay(for: range.upperBound)
            let endExclusive = start <= end ? calendar.dateInterval(of: .day, for: end)?.end : nil
            return (start, endExclusive)
        }

        return photos.filter { photo in
            (query.isEmpty || photo.filename.localizedCaseInsensitiveContains(query))
                && matches(mediaType, photo: photo)
                && (!favoritesOnly || favoritePaths.contains(photo.url.path))
                && (!locationOnly || photo.hasValidLocation)
                && matches(dateBounds, photo: photo)
        }
    }

    private static func matches(_ mediaType: PhotoMediaFilter, photo: Photo) -> Bool {
        switch mediaType {
        case .all: true
        case .photos: !photo.isVideo
        case .videos: photo.isVideo
        }
    }

    private static func matches(
        _ dateBounds: (start: Date, endExclusive: Date?)?,
        photo: Photo
    ) -> Bool {
        guard let dateBounds else { return true }
        guard let endExclusive = dateBounds.endExclusive else { return false }
        return photo.date >= dateBounds.start && photo.date < endExclusive
    }
}
