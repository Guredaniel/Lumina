import Foundation
import XCTest
@testable import PhotoViewer

final class PhotoLibraryFilterTests: XCTestCase {
    func testSearchMatchesFilenameCaseInsensitivelyAndTrimsWhitespace() {
        let matching = makePhoto(filename: "Summer-Trip.HEIC")
        let other = makePhoto(filename: "winter.jpg")

        let result = filter([matching, other], searchText: "  SUMMER  ")

        XCTAssertEqual(result, [matching])
    }

    func testAlbumSearchMatchesTitlesCaseInsensitivelyAndTrimsWhitespace() {
        let matching = makeAlbum(title: "Summer Adventures")
        let other = makeAlbum(title: "Winter Weekend")

        let result = PhotoLibraryFilter.matchingAlbums(
            [matching, other],
            searchText: "  SUMMER  "
        )

        XCTAssertEqual(result, [matching])
    }

    func testAlbumSearchReturnsNoResultsForBlankQuery() {
        let album = makeAlbum(title: "Summer Adventures")

        XCTAssertTrue(PhotoLibraryFilter.matchingAlbums([album], searchText: "   ").isEmpty)
    }

    func testMediaTypeFilterSeparatesPhotosAndVideos() {
        let image = makePhoto(filename: "image.jpg")
        let video = makePhoto(filename: "clip.mov", isVideo: true)

        XCTAssertEqual(filter([image, video], mediaType: .photos), [image])
        XCTAssertEqual(filter([image, video], mediaType: .videos), [video])
    }

    func testPhotoSortOrderUsesCaptureDateAndStablePathTies() {
        let earlier = Photo(url: URL(fileURLWithPath: "/tmp/earlier.jpg"), date: Date(timeIntervalSince1970: 1))
        let laterB = Photo(url: URL(fileURLWithPath: "/tmp/b.jpg"), date: Date(timeIntervalSince1970: 2))
        let laterA = Photo(url: URL(fileURLWithPath: "/tmp/a.jpg"), date: Date(timeIntervalSince1970: 2))

        XCTAssertEqual(PhotoSortOrder.newestFirst.sort([earlier, laterB, laterA]), [laterA, laterB, earlier])
        XCTAssertEqual(PhotoSortOrder.oldestFirst.sort([laterA, earlier, laterB]), [earlier, laterA, laterB])
    }

    func testPhotoSortOrderCanOrderTimelineMonthsAndYears() {
        let months = [
            PhotoMonth(year: 2025, month: 1, photos: []),
            PhotoMonth(year: 2024, month: 12, photos: []),
            PhotoMonth(year: 2025, month: 3, photos: [])
        ]

        XCTAssertEqual(
            PhotoSortOrder.oldestFirst.sort(months).map(\.id),
            ["2024-12", "2025-1", "2025-3"]
        )
        XCTAssertEqual(PhotoSortOrder.oldestFirst.sort([2025, 2023, 2024]), [2023, 2024, 2025])
    }

    func testMediaCountLabelIncludesSeparatePhotoAndVideoCounts() {
        let image = makePhoto(filename: "image.jpg")
        let video = makePhoto(filename: "clip.mov", isVideo: true)

        XCTAssertEqual(
            PhotoLibraryFilter.mediaCountLabel(for: [image, video]),
            "1 photo · 1 video"
        )
    }

    func testFavoritesAndValidLocationFiltersCanBeCombined() {
        let favoriteWithLocation = makePhoto(
            filename: "favorite.jpg",
            latitude: 37.3,
            longitude: -122.0
        )
        let favoriteWithoutLocation = makePhoto(filename: "favorite-no-gps.jpg")
        let otherWithLocation = makePhoto(
            filename: "other.jpg",
            latitude: 48.8,
            longitude: 2.3
        )

        let result = filter(
            [favoriteWithLocation, favoriteWithoutLocation, otherWithLocation],
            favoritePaths: [favoriteWithLocation.url.path, favoriteWithoutLocation.url.path],
            favoritesOnly: true,
            locationOnly: true
        )

        XCTAssertEqual(result, [favoriteWithLocation])
    }

    func testDateRangeIncludesBothSelectedCalendarDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let first = makePhoto(filename: "first.jpg", date: try date(day: 1, hour: 0, calendar: calendar))
        let last = makePhoto(filename: "last.jpg", date: try date(day: 2, hour: 23, calendar: calendar))
        let outside = makePhoto(filename: "outside.jpg", date: try date(day: 3, hour: 0, calendar: calendar))
        let rangeStart = try date(day: 1, hour: 15, calendar: calendar)
        let rangeEnd = try date(day: 2, hour: 2, calendar: calendar)

        let result = filter([first, last, outside], dateRange: rangeStart...rangeEnd, calendar: calendar)

        XCTAssertEqual(result, [first, last])
    }

    func testMonthDateRangeCoversEveryDayInTheMonth() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let month = PhotoMonth(year: 2024, month: 2, photos: [])
        let first = makePhoto(
            filename: "first.jpg",
            date: try date(day: 1, hour: 0, calendar: calendar, year: 2024, month: 2)
        )
        let leapDay = makePhoto(
            filename: "leap.jpg",
            date: try date(day: 29, hour: 23, calendar: calendar, year: 2024, month: 2)
        )
        let nextMonth = makePhoto(
            filename: "next.jpg",
            date: try XCTUnwrap(calendar.date(from: DateComponents(year: 2024, month: 3, day: 1)))
        )
        let range = try XCTUnwrap(PhotoLibraryFilter.dateRange(forMonth: month, calendar: calendar))

        XCTAssertEqual(filter([first, leapDay, nextMonth], dateRange: range, calendar: calendar), [first, leapDay])
    }

    func testYearDateRangeCoversTheEntireYear() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let first = makePhoto(
            filename: "first.jpg",
            date: try XCTUnwrap(calendar.date(from: DateComponents(year: 2025, month: 1, day: 1)))
        )
        let last = makePhoto(
            filename: "last.jpg",
            date: try XCTUnwrap(calendar.date(from: DateComponents(year: 2025, month: 12, day: 31, hour: 23)))
        )
        let nextYear = makePhoto(
            filename: "next.jpg",
            date: try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 1, day: 1)))
        )
        let range = try XCTUnwrap(PhotoLibraryFilter.dateRange(forYear: 2025, calendar: calendar))

        XCTAssertEqual(filter([first, last, nextYear], dateRange: range, calendar: calendar), [first, last])
    }

    func testLocationFilterRejectsInvalidCoordinates() {
        let invalid = makePhoto(filename: "invalid.jpg", latitude: .infinity, longitude: 0)

        XCTAssertTrue(filter([invalid], locationOnly: true).isEmpty)
    }

    private func filter(
        _ photos: [Photo],
        searchText: String = "",
        mediaType: PhotoMediaFilter = .all,
        favoritePaths: Set<String> = [],
        favoritesOnly: Bool = false,
        locationOnly: Bool = false,
        dateRange: ClosedRange<Date>? = nil,
        calendar: Calendar = .current
    ) -> [Photo] {
        PhotoLibraryFilter.filter(
            photos,
            searchText: searchText,
            mediaType: mediaType,
            favoritePaths: favoritePaths,
            favoritesOnly: favoritesOnly,
            locationOnly: locationOnly,
            dateRange: dateRange,
            calendar: calendar
        )
    }

    private func makePhoto(
        filename: String,
        date: Date = Date(timeIntervalSince1970: 0),
        latitude: Double? = nil,
        longitude: Double? = nil,
        isVideo: Bool = false
    ) -> Photo {
        Photo(
            url: URL(fileURLWithPath: "/tmp/\(UUID().uuidString)/\(filename)"),
            date: date,
            latitude: latitude,
            longitude: longitude,
            isVideo: isVideo
        )
    }

    private func makeAlbum(title: String) -> TripAlbum {
        let date = Date(timeIntervalSince1970: 0)
        return TripAlbum(
            id: title,
            title: title,
            startDate: date,
            endDate: date,
            locationName: nil,
            photos: [],
            isManual: true
        )
    }

    private func date(
        day: Int,
        hour: Int,
        calendar: Calendar,
        year: Int = 2026,
        month: Int = 1
    ) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }
}
