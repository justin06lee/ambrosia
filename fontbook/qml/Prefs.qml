pragma Singleton
import QtQuick
import QtCore

// Font Book's persisted settings (~/.config/ambrosia/fontbook.conf).
QtObject {
    property alias waterfallSample: saved.waterfallSample
    property alias trashDuplicates: saved.trashDuplicates
    property alias maxSearchResults: saved.maxSearchResults
    property alias installLocation: saved.installLocation
    property alias showSmartCollections: saved.showSmartCollections
    property alias showLanguages: saved.showLanguages

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/fontbook.conf"
        category: "fontbook"
        property bool waterfallSample: false
        property bool trashDuplicates: false
        property int maxSearchResults: 10
        property string installLocation: "user"
        property bool showSmartCollections: true
        property bool showLanguages: true
    }
}
