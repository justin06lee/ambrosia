import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia

// A file's icon from our own art: the folder (empty without paper, or full
// with paper, in its tag's color), a song's generic audio tile, or a document
// page carrying the file's extension as its badge when there is room for it;
// or, once it is made, the file's thumbnail (a picture, a text page, a video's
// frame, a font's "Aa", a cover), framed as Finder frames them at icon sizes:
// fitted into 7/8 of the square (56×42 for 4:3, 42×56 for text pages at 64 pt),
// rounded, with a 1 pt 25% white inner border and a soft shadow.
Item {
    id: icon

    property string kind: "document" // "folder" or "document"
    property bool emptyFolder: false
    property string badge
    // A folder takes its first colored tag's color ("purple"), as in macOS
    // 26, unless Settings' Tags tab says not to tint folders.
    property string tint
    property real size: 16
    // Its thumbnail's image source (the model's thumb), or "".
    property string thumb
    // A song, by the source's hint: Finder's audio tile until (and unless)
    // its cover is read.
    property bool audio: thumb.endsWith("/audio")
    // Direct file:// thumbnails (outside C++ image://thumb/.../tile and
    // pre-framed C++ tile PNGs) need QML framing to match ThumbFrame::framed().
    property bool preFramed: false
    readonly property bool needsQmlFrame: !preFramed && !icon.thumb.endsWith("-tile.png") && icon.size >= 24 && icon.thumb !== ""
        && !icon.thumb.startsWith("image://thumb/") && !icon.thumb.startsWith("image://icon/")
    readonly property real dpr: (icon.Window.window && icon.Window.window.devicePixelRatio > 0)
        ? icon.Window.window.devicePixelRatio
        : Math.max(1, Screen.devicePixelRatio)
    readonly property bool showsThumb: picture.status === Image.Ready && picture.implicitWidth > 1

    implicitWidth: size
    implicitHeight: size

    readonly property string effectiveFolderTint: {
        if (icon.kind !== "folder") return "";
        if (icon.tint !== "" && Prefs.tintFolders) return icon.tint === "honey" ? "yellow" : icon.tint;
        const raw = String(App.folderColor || "auto");
        const fc = raw === "honey" ? "yellow" : raw;
        if (fc !== "auto" && fc !== "blue") return fc;
        if (fc === "auto" && Theme.accentName && Theme.accentName !== "blue")
            return Theme.accentName === "honey" ? "yellow" : Theme.accentName;
        return "";
    }

    Image {
        anchors.fill: parent
        visible: !icon.showsThumb
        source: icon.kind === "folder" && icon.effectiveFolderTint !== ""
            ? ("image://folder/" + icon.effectiveFolderTint + (icon.emptyFolder ? "/empty" : ""))
            : Qt.resolvedUrl("../art/" + (icon.kind === "folder" ? (icon.emptyFolder ? "folder-empty" : "folder") : icon.audio ? "audio" : icon.kind === "image" ? "image-doc" : icon.size <= 32 ? "document-small" : "document") + ".svg")
        sourceSize: Qt.size(icon.size * 2, icon.size * 2)
        smooth: true
        mipmap: true
    }

    // Framed wrapper when rendering a direct (un-tiled) thumbnail URL at icon sizes.
    Item {
        id: frameWrap
        readonly property real innerMax: icon.needsQmlFrame ? (icon.size * 7 / 8) : icon.size
        readonly property real ratio: picture.implicitHeight > 0 ? (picture.implicitWidth / picture.implicitHeight) : 1
        width: icon.needsQmlFrame
            ? Math.round((ratio >= 1 ? innerMax : innerMax * ratio) * 2) / 2
            : icon.size
        height: icon.needsQmlFrame
            ? Math.round((ratio >= 1 ? innerMax / ratio : innerMax) * 2) / 2
            : icon.size
        anchors.centerIn: parent
        visible: icon.showsThumb
        readonly property real cornerR: icon.needsQmlFrame
            ? Math.min(icon.size * 10 / 128.0, Math.min(width, height) / 4)
            : 0

        // Soft all-round drop shadow behind the rounded tile (no hard bottom strip)
        Rectangle {
            visible: icon.needsQmlFrame
            anchors.fill: parent
            radius: frameWrap.cornerR
            color: "#ffffff"
            layer.enabled: icon.needsQmlFrame
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.28
                shadowBlur: 0.85
                shadowVerticalOffset: Math.max(0.75, icon.size / 64)
                blurMax: 24
                paddingRect: Qt.rect(8, 8, 8, 12)
            }
        }

        // Clipped image tile
        Item {
            id: clipBox
            anchors.fill: parent
            layer.enabled: icon.needsQmlFrame
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: tileMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Image {
                id: picture
                anchors.fill: parent
                source: icon.thumb === "" ? "" : icon.thumb.startsWith("image://thumb/") ? icon.thumb + (icon.size >= 24 ? "/tile" : "/row") : icon.thumb
                fillMode: icon.needsQmlFrame ? Image.Stretch : Image.PreserveAspectFit
                // A 1×1 image means none could be made: the art stays.
                sourceSize: Qt.size(Math.ceil(icon.size * icon.dpr), Math.ceil(icon.size * icon.dpr))
                smooth: true
                mipmap: true
            }

            // 1 pt 25% white inner border (matches macOS 27.3 measured alpha 0.252)
            Rectangle {
                visible: icon.needsQmlFrame
                anchors.fill: parent
                radius: frameWrap.cornerR
                color: "transparent"
                border.width: Math.max(0.75, icon.size / 64)
                border.color: Qt.rgba(1, 1, 1, 0.25)
            }
        }

        Item {
            id: tileMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                radius: frameWrap.cornerR
                color: "#ffffff"
            }
        }

        // Faint outer hairline so white pages remain distinct on Light backgrounds
        Rectangle {
            visible: icon.needsQmlFrame
            anchors.fill: parent
            radius: frameWrap.cornerR
            color: "transparent"
            border.width: 0.5
            border.color: Qt.rgba(0, 0, 0, 0.06)
        }
    }

    Text {
        visible: icon.kind !== "folder" && !icon.audio && icon.size >= 48 && icon.badge !== "" && !icon.showsThumb
        anchors.horizontalCenter: parent.horizontalCenter
        y: icon.size * 0.73
        text: icon.badge
        font.family: Theme.uiFont
        font.pixelSize: Math.max(1, Math.round(icon.size * 0.17))
        font.weight: 500
        font.variableAxes: ({ "opsz": Math.max(1, Math.round(icon.size * 0.17)) })
        renderType: Text.NativeRendering
        color: "#b3b3b3"
    }
}
