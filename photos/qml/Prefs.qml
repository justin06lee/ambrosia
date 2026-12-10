pragma Singleton
import QtQuick
import QtCore

// What Photos' Settings window and its View menu set, kept in
// ~/.config/ambrosia/photos.conf and read live: the folder whose pictures
// the library is ("": this user's Pictures; src/main.cpp reads it at
// launch), and whether a grid's pictures are cut square or shown whole.
QtObject {
    property alias library: saved.library
    property alias whole: saved.whole

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/photos.conf"
        category: "photos"
        property string library: ""
        property bool whole: false
    }
}
