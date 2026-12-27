pragma Singleton
import QtCore
import QtQuick

// Music's preferences, persisted in ~/.config/ambrosia/music.conf.
QtObject {
    id: prefs

    // General
    property bool syncCloudLibrary: false
    property bool automaticDownloads: false
    property bool showAppleMusic: true
    property bool showStarRatings: false
    property bool songsListCheckboxes: true
    property string listSize: "small" // "small" | "medium" | "large"
    property bool notifyOnSongChange: false

    // Playback
    property bool crossfadeSongs: true
    property int crossfadeSeconds: 4
    property bool soundEnhancer: false
    property real soundEnhancerLevel: 0.5
    property bool soundCheck: false
    property string streamingQuality: "aac256"
    property bool losslessAudio: true
    property string losslessStreaming: "lossless"
    property string losslessDownload: "lossless"
    property string dolbyAtmos: "off"
    property string hdmiPassthrough: "off"
    property string eqPreset: "Flat"

    // Files
    property string mediaLocation: "~/Music/Media"
    property bool keepMediaOrganized: false
    property bool copyToMediaFolder: false
    property string importEncoder: "AAC Encoder"
    property string importQuality: "High Quality (256 kbps)"
    property bool importErrorCorrection: false

    // Advanced
    property bool addDeletePlaylistSongs: false
    property bool addDeleteFavoriteSongs: false
    property bool autoUpdateArtwork: false
    property bool keepMiniPlayerOnTop: false
    property bool keepVideoOnTop: false
    property bool animatedArt: false
    property string smartPlaylistsJson: "[]"
    property string playlistDescriptionsJson: "{}"
    property string homeSharingJson: "{}"
    property string burnSettingsJson: "{}"
    property string id3SettingsJson: "{}"
    property string encoderSettingsJson: "{}"

    property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/music.conf"
        category: "preferences"
        property alias syncCloudLibrary: prefs.syncCloudLibrary
        property alias automaticDownloads: prefs.automaticDownloads
        property alias showAppleMusic: prefs.showAppleMusic
        property alias showStarRatings: prefs.showStarRatings
        property alias songsListCheckboxes: prefs.songsListCheckboxes
        property alias listSize: prefs.listSize
        property alias notifyOnSongChange: prefs.notifyOnSongChange
        property alias crossfadeSongs: prefs.crossfadeSongs
        property alias crossfadeSeconds: prefs.crossfadeSeconds
        property alias soundEnhancer: prefs.soundEnhancer
        property alias soundEnhancerLevel: prefs.soundEnhancerLevel
        property alias soundCheck: prefs.soundCheck
        property alias streamingQuality: prefs.streamingQuality
        property alias losslessAudio: prefs.losslessAudio
        property alias losslessStreaming: prefs.losslessStreaming
        property alias losslessDownload: prefs.losslessDownload
        property alias dolbyAtmos: prefs.dolbyAtmos
        property alias hdmiPassthrough: prefs.hdmiPassthrough
        property alias eqPreset: prefs.eqPreset
        property alias mediaLocation: prefs.mediaLocation
        property alias keepMediaOrganized: prefs.keepMediaOrganized
        property alias copyToMediaFolder: prefs.copyToMediaFolder
        property alias importEncoder: prefs.importEncoder
        property alias importQuality: prefs.importQuality
        property alias importErrorCorrection: prefs.importErrorCorrection
        property alias addDeletePlaylistSongs: prefs.addDeletePlaylistSongs
        property alias addDeleteFavoriteSongs: prefs.addDeleteFavoriteSongs
        property alias autoUpdateArtwork: prefs.autoUpdateArtwork
        property alias keepMiniPlayerOnTop: prefs.keepMiniPlayerOnTop
        property alias keepVideoOnTop: prefs.keepVideoOnTop
        property alias animatedArt: prefs.animatedArt
        property alias smartPlaylistsJson: prefs.smartPlaylistsJson
        property alias playlistDescriptionsJson: prefs.playlistDescriptionsJson
        property alias homeSharingJson: prefs.homeSharingJson
        property alias burnSettingsJson: prefs.burnSettingsJson
        property alias id3SettingsJson: prefs.id3SettingsJson
        property alias encoderSettingsJson: prefs.encoderSettingsJson
    }
}
