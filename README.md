# Lumina - Native macOS Photo Browser

Lumina is a native macOS photo browser built with SwiftUI. It scans local photo folders, organizes images by capture date and location, and provides a fast native browsing, preview, and slideshow experience.

## Features

- Scan selected folders recursively for photos and supported videos
- Organize photos by capture month and year, with file-date fallback
- Browse by source folder, year, month, favorites, or map
- Search photo filenames and album titles across the library, and filter results by capture date and media type
- View geotagged photos on MapKit using the same search and filters
- Preview full-resolution images with EXIF metadata and navigation controls
- Play looping slideshows with configurable intervals
- Play supported videos and Live Photos
- Create and manage favorite photos and manual photo albums
- Automatically detect trip albums from photo dates and locations
- Rename, lock, hide, restore, and customize trip and album icons
- Select multiple photos for batch favorite, album, and deletion operations
- Cache thumbnails in memory and on disk for fast revisits
- Persist photo metadata, favorites, trip data, and location lookups locally
- Choose System, Light, or Dark appearance and configure slideshow, Live Photo, trip, directory, storage, and privacy settings

The Map view uses Apple MapKit. Reverse geocoding can contact Apple's location services unless it is disabled in Privacy settings.

## System Requirements

- macOS 27.0 or later
- An Xcode release that includes Swift 6.4 or later, or a standalone Swift 6.4 or later toolchain

## Setup and Building

Clone the repository and build a macOS app bundle:

```bash
git clone https://github.com/Guredaniel/Lumina.git
cd Lumina
./build.sh release
```

The release build creates `build/Lumina.app` and launches it. Use `./build.sh debug` to build a debug bundle with an optional launch prompt.

To build with Swift Package Manager without creating an app bundle:

```bash
swift build --configuration release
```

The executable is available in the SwiftPM build directory as `Lumina`.

## Usage

1. Launch Lumina and open **Settings > Directories** to add photo folders.
2. Use **All Photos**, **Favorites**, **Sources**, or the timeline sidebar to browse the library.
3. Use the toolbar search field to search photo filenames and album titles across the library. Results are grouped into **Albums** and **Photos**; select an album result to open it. Use **Media** to show all media, photos, or videos, and **Dates** to set an inclusive capture-date range. Selecting a timeline month or year automatically sets the date range to that period; returning to **All Photos** clears that automatic range. Manually chosen date ranges remain active.
4. Open the **Map** view to explore geotagged photos; search and library filters apply there too.
5. Select a thumbnail to open the full preview, view metadata, navigate photos, or start a slideshow.
6. Use the photo context menu or preview controls to favorite, add to an album, or delete photos.
7. Use Settings to adjust grid density, photo sort order, slideshow interval, Live Photo playback, trip detection, cache storage, and location privacy.

Lumina refreshes the source folders from the sidebar refresh action or **View > Refresh Library**.

## Project Structure

```text
Lumina/
├── Sources/PhotoViewer/
│   ├── Database/
│   │   └── SQLiteDatabase.swift         # Local photo and location data
│   ├── Managers/
│   │   ├── DirectoryManager.swift       # Stored source folders
│   │   ├── FavoriteManager.swift        # Favorite state
│   │   └── ScanCoordinator.swift        # Coordinated library scans
│   ├── Models/
│   │   ├── AppSettings.swift            # Persistent app preferences
│   │   ├── Photo.swift                  # Photo metadata model
│   │   ├── PhotoLibraryFilter.swift      # Search and library filtering
│   │   ├── PhotoMonth.swift             # Timeline grouping
│   │   ├── TripAlbum.swift              # Trip and manual album model
│   │   ├── ThumbnailCache.swift         # Cache coordination
│   │   ├── ThumbnailCacheManager.swift  # Shared cache interface
│   │   ├── MemoryCacheLayer.swift       # In-memory thumbnail cache
│   │   └── DiskCacheLayer.swift         # Persistent thumbnail cache
│   ├── Resources/
│   │   └── icon.icns                    # App bundle icon
│   ├── Services/
│   │   ├── PhotoScanner.swift           # Recursive scanning and metadata
│   │   ├── ThumbnailService.swift       # Thumbnail generation
│   │   └── TripDetectionService.swift   # Automatic trip grouping
│   ├── ViewModels/
│   │   └── PhotoViewModel.swift         # Library state and coordination
│   ├── Views/
│   │   ├── ContentView.swift            # Navigation split view
│   │   ├── PhotoGridView.swift          # Timeline and photo grid
│   │   ├── PhotoMapView.swift           # MapKit photo browser
│   │   ├── PreviewView.swift            # Full preview and slideshow
│   │   └── SettingsView.swift           # App preferences
│   └── PhotoViewerApp.swift             # App entry point
├── Tests/PhotoViewerTests/              # Unit and integration tests
│   └── PhotoLibraryFilterTests.swift    # Search and filter behavior
├── Info.plist                           # macOS app metadata
├── Package.swift                        # Swift package manifest
└── build.sh                             # SwiftPM app bundle build script
```

## Key Technologies

- **SwiftUI** - Native macOS interface
- **Swift Concurrency** - Coordinated background scanning and thumbnail work
- **ImageIO** - EXIF metadata extraction
- **SQLite** - Local photo, trip, favorite, and geocoding metadata
- **MapKit and Core Location** - Photo map groups and geographic metadata
- **AVFoundation and AVKit** - Video and Live Photo playback
- **QuickLookThumbnailing** - Thumbnail generation
- **NSCache and disk caching** - Dual-level thumbnail caching

## Performance and Storage

- The grid loads thumbnails lazily as items become visible.
- Memory and disk thumbnail caches reduce repeated image rendering.
- Scanning runs in the background and updates the library incrementally.
- The SwiftPM thumbnail cache defaults to 50 MB in memory and 100 MB on disk.
- The disk cache is stored in `~/Library/Caches/com.photoviewer/thumbnails`.
- SQLite stores library metadata and resolved location names locally.

## Testing

Run the SwiftPM test suite:

```bash
swift test
```

The tests cover photo navigation, scanner behavior, thumbnails, map location grouping, trips and albums, batch operations, and settings-related behavior.

## Known Limitations

- Only local directories are scanned; network locations and external-drive change monitoring are not supported.
- Recursive scans can be slow for very large directory trees.
- Map tiles and reverse geocoding require network access from Apple services.
- Some uncommon image or video formats may use fallback metadata or thumbnail paths.

## Troubleshooting

### Permission Denied

- Ensure Lumina has permission to access each selected folder.
- Open **System Settings > Privacy & Security > Files and Folders** and review access if the folder is not visible.
- Remove and re-add folders in **Settings > Directories** if permissions change.

### Thumbnails Not Loading

- The first pass for a large library can take time.
- Open **Settings > Storage** to inspect disk cache usage or clear the thumbnail cache.
- If needed, remove `~/Library/Caches/com.photoviewer/thumbnails` while Lumina is closed.

### App Appears to Stall with a Large Folder

- Start with a smaller subfolder if the source contains tens of thousands of images.
- Keep Lumina open while the initial scan and thumbnail cache build complete.
- Check the macOS Console for Lumina or `PhotoViewer` log messages.

## Building for Distribution

The release build creates an unsigned app bundle:

```bash
./build.sh release
```

For Developer ID distribution, sign and optionally notarize the bundle:

```bash
codesign --deep --force --verify --verbose --sign "Developer ID Application" ./build/Lumina.app
xcrun notarytool submit Lumina.dmg --keychain-profile "YourNotaryProfile" --wait
```

Create a DMG before submitting it for notarization:

```bash
hdiutil create -volname Lumina -srcfolder ./build/Lumina.app -ov -format UDZO Lumina.dmg
```

## Development Notes

### Adding Supported Image Formats

- Update `AppConstants.SupportedFormats.imageUTTypes` and `imageExtensions` in [AppConstants.swift](Sources/PhotoViewer/Services/AppConstants.swift).
- Add matching test coverage in [PhotoScannerTests.swift](Tests/PhotoViewerTests/PhotoScannerTests.swift).

### Modifying Cache Behavior

- Update thumbnail size and limits in [AppConstants.swift](Sources/PhotoViewer/Services/AppConstants.swift).
- Disk cache implementation is in [DiskCacheLayer.swift](Sources/PhotoViewer/Models/DiskCacheLayer.swift).
- Memory cache implementation is in [MemoryCacheLayer.swift](Sources/PhotoViewer/Models/MemoryCacheLayer.swift).

### Privacy

When location lookup is enabled, Lumina may send photo GPS coordinates to Apple's reverse-geocoding services. Use **Settings > Privacy** to disable location lookup or clear the local location cache.

## License


## Support

For issues or feature requests, include:

- macOS version
- Xcode or Swift toolchain version
- Approximate number of photos and videos in the source folder
- Relevant Lumina settings
- Error details from Console.app
