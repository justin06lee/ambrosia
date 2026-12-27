pragma Singleton
import QtQuick
import QtCore

// What Photos' Settings window and its View menu set, kept in
// ~/.config/ambrosia/photos.conf and read live: the folder whose pictures
// the library is ("": this user's Pictures; src/main.cpp reads it at
// launch), and whether a grid's pictures are cut square or shown whole.
QtObject {
    property alias library: saved.library
    property alias recentLibraries: saved.recentLibraries
    property alias whole: saved.whole
    property alias showThumbnails: saved.showThumbnails
    property alias loopVideo: saved.loopVideo
    property alias requirePassword: saved.requirePassword
    property alias autoplay: saved.autoplay
    property alias showRatings: saved.showRatings
    property alias viewFullHdr: saved.viewFullHdr
    property alias featuredContent: saved.featuredContent
    property alias holidayEvents: saved.holidayEvents
    property alias memoriesNotify: saved.memoriesNotify
    property alias copyOnImport: saved.copyOnImport
    property alias shareLocation: saved.shareLocation
    property alias memoriesOrientation: saved.memoriesOrientation
    property alias memoriesAspect: saved.memoriesAspect
    property alias visualSearch: saved.visualSearch
    property alias icloudPhotos: saved.icloudPhotos
    property alias icloudDownloadOriginals: saved.icloudDownloadOriginals
    property alias sharedAlbums: saved.sharedAlbums
    property alias memoriesResetAt: saved.memoriesResetAt
    property alias peopleResetAt: saved.peopleResetAt
    property alias keywordCatalog: saved.keywordCatalog
    property alias slideshowFitToMusic: saved.slideshowFitToMusic
    property alias slideshowCustomDuration: saved.slideshowCustomDuration
    property alias slideshowTransitionEnabled: saved.slideshowTransitionEnabled
    property alias slideshowTransitionName: saved.slideshowTransitionName
    property alias slideshowSpeedValue: saved.slideshowSpeedValue
    property alias slideshowDirectionIndex: saved.slideshowDirectionIndex
    property alias slideshowMusicPath: saved.slideshowMusicPath

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/photos.conf"
        category: "photos"
        property string library: ""
        property string recentLibraries: "[]"
        property bool whole: false
        property bool showThumbnails: true
        property bool loopVideo: false
        property bool requirePassword: true
        property bool autoplay: false
        property bool showRatings: false
        property bool viewFullHdr: false
        property bool featuredContent: true
        property bool holidayEvents: true
        property bool memoriesNotify: true
        property bool copyOnImport: true
        property bool shareLocation: true
        property string memoriesOrientation: "landscape"
        property string memoriesAspect: "16:9"
        property bool visualSearch: true
        property bool icloudPhotos: false
        property bool icloudDownloadOriginals: true
        property bool sharedAlbums: false
        property double memoriesResetAt: 0
        property double peopleResetAt: 0
        property string keywordCatalog: "[]"
        property bool slideshowFitToMusic: false
        property real slideshowCustomDuration: 0.39
        property bool slideshowTransitionEnabled: true
        property string slideshowTransitionName: "Dissolve"
        property real slideshowSpeedValue: 0.43
        property int slideshowDirectionIndex: 3
        property string slideshowMusicPath: ""
    }
}
