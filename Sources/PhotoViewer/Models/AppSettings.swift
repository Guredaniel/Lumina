import Foundation
import Combine
import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Centralized observable settings model for the PhotoViewer application.
/// Provides a single source of truth for all user preferences and application state.
@MainActor
class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    // MARK: - Grid Display Settings
    @Published var gridColumns: Int {
        didSet {
            UserDefaults.standard.set(gridColumns, forKey: AppConstants.UserDefaultsKeys.gridColumns)
        }
    }

    @Published var photoSortOrder: PhotoSortOrder {
        didSet {
            UserDefaults.standard.set(photoSortOrder.rawValue, forKey: AppConstants.UserDefaultsKeys.photoSortOrder)
        }
    }

    @Published var appearance: AppAppearance {
        didSet {
            UserDefaults.standard.set(appearance.rawValue, forKey: AppConstants.UserDefaultsKeys.appearance)
        }
    }
    
    @Published var showFilenames: Bool {
        didSet {
            UserDefaults.standard.set(showFilenames, forKey: AppConstants.UserDefaultsKeys.showFilenames)
        }
    }

    @Published var slideshowDefaultInterval: Int {
        didSet {
            UserDefaults.standard.set(slideshowDefaultInterval, forKey: AppConstants.UserDefaultsKeys.slideshowDefaultInterval)
        }
    }
    
    // MARK: - Live Photo Settings
    @Published var enableLivePhotos: Bool {
        didSet {
            UserDefaults.standard.set(enableLivePhotos, forKey: AppConstants.UserDefaultsKeys.enableLivePhotos)
        }
    }
    
    @Published var livePhotoPlaybackMode: String {
        didSet {
            UserDefaults.standard.set(livePhotoPlaybackMode, forKey: AppConstants.UserDefaultsKeys.livePhotoPlaybackMode)
        }
    }

    @Published var automaticTripDetection: Bool {
        didSet {
            UserDefaults.standard.set(automaticTripDetection, forKey: AppConstants.UserDefaultsKeys.automaticTripDetection)
        }
    }

    @Published var tripMinimumPhotos: Int {
        didSet {
            UserDefaults.standard.set(tripMinimumPhotos, forKey: AppConstants.UserDefaultsKeys.tripMinimumPhotos)
        }
    }

    @Published var tripLocationRadius: Double {
        didSet {
            UserDefaults.standard.set(tripLocationRadius, forKey: AppConstants.UserDefaultsKeys.tripLocationRadius)
        }
    }

    @Published var tripMaximumTimeGap: Double {
        didSet {
            UserDefaults.standard.set(tripMaximumTimeGap, forKey: AppConstants.UserDefaultsKeys.tripMaximumTimeGap)
        }
    }

    // MARK: - Privacy & Location Settings
    @Published var enableReverseGeocoding: Bool {
        didSet {
            UserDefaults.standard.set(enableReverseGeocoding, forKey: AppConstants.UserDefaultsKeys.enableReverseGeocoding)
        }
    }
    
    // MARK: - Thumbnail Settings
    var thumbnailSize: CGSize {
        return AppConstants.Thumbnail.defaultSize
    }
    
    var thumbnailCompressionQuality: Float {
        return AppConstants.Thumbnail.compressionQuality
    }
    
    // MARK: - Cache Settings
    var thumbnailCachePath: URL {
        return AppConstants.CachePaths.thumbnailCacheDirectory ?? AppConstants.CachePaths.fallbackCacheDirectory
    }
    
    // MARK: - Initialization
    private init() {
        // Load or set default values
        let defaults = UserDefaults.standard
        
        self.gridColumns = defaults.object(forKey: AppConstants.UserDefaultsKeys.gridColumns) as? Int ?? AppConstants.GridDisplay.defaultColumns
        self.photoSortOrder = defaults.string(forKey: AppConstants.UserDefaultsKeys.photoSortOrder)
            .flatMap(PhotoSortOrder.init(rawValue:)) ?? .newestFirst
        self.appearance = defaults.string(forKey: AppConstants.UserDefaultsKeys.appearance)
            .flatMap(AppAppearance.init(rawValue:)) ?? .system
        self.showFilenames = defaults.bool(forKey: AppConstants.UserDefaultsKeys.showFilenames)
        let savedSlideshowInterval = defaults.object(forKey: AppConstants.UserDefaultsKeys.slideshowDefaultInterval) as? Int
        self.slideshowDefaultInterval = savedSlideshowInterval.flatMap { interval in
            AppConstants.Slideshow.intervalOptions.contains(interval) ? interval : nil
        } ?? AppConstants.Slideshow.defaultInterval
        self.enableLivePhotos = defaults.object(forKey: AppConstants.UserDefaultsKeys.enableLivePhotos) as? Bool ?? true
        // Default live photo playback to play once for a less intrusive UX
        self.livePhotoPlaybackMode = defaults.string(forKey: AppConstants.UserDefaultsKeys.livePhotoPlaybackMode) ?? "once"
        self.automaticTripDetection = defaults.object(forKey: AppConstants.UserDefaultsKeys.automaticTripDetection) as? Bool ?? true
        self.tripMinimumPhotos = defaults.object(forKey: AppConstants.UserDefaultsKeys.tripMinimumPhotos) as? Int ?? 10
        self.tripLocationRadius = defaults.object(forKey: AppConstants.UserDefaultsKeys.tripLocationRadius) as? Double ?? 75
        self.tripMaximumTimeGap = defaults.object(forKey: AppConstants.UserDefaultsKeys.tripMaximumTimeGap) as? Double ?? 36
        self.enableReverseGeocoding = defaults.object(forKey: AppConstants.UserDefaultsKeys.enableReverseGeocoding) as? Bool ?? true
    }
    
    // MARK: - Reset to Defaults
    func resetToDefaults() {
        gridColumns = AppConstants.GridDisplay.defaultColumns
        photoSortOrder = .newestFirst
        appearance = .system
        showFilenames = false
        slideshowDefaultInterval = AppConstants.Slideshow.defaultInterval
        enableLivePhotos = true
        livePhotoPlaybackMode = "once"
        automaticTripDetection = true
        tripMinimumPhotos = 10
        tripLocationRadius = 75
        tripMaximumTimeGap = 36
        enableReverseGeocoding = true
    }
}
