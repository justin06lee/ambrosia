import QtQuick
import Ambrosia

// Safari Search Preferences pane (SearchPreferences, 679x266).
// Pixel-matched against macOS 27.3 Safari.framework (SearchPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 679
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var searchEngines: []
    property int engineIndex: -1
    property bool alsoUseInPrivate: false
    property int privateEngineIndex: -1
    property bool includeSearchEngineSuggestions: false
    property bool includeSafariSuggestions: true
    property bool enableQuickWebsiteSearch: false
    property bool canManageWebsites: true
    property bool preloadTopHit: false
    property bool showStartPage: false

    signal manageWebsitesClicked()
    signal helpClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnText: dark ? "#6d6d6d" : "#c3c3c3"

    component PopupBox: Rectangle {
        id: pb
        property string currentText: ""
        signal clicked()
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: pb.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            elide: Text.ElideRight
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: pb.clicked() }
    }

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: cr.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                id: tick
                visible: cr.checked
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.checkGlyph;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.4);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(11.8, 4.7);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { tick.requestPaint(); }
                }
                Connections {
                    target: cr
                    function onCheckedChanged() { tick.requestPaint(); }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: cr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    Text {
        x: 62
        y: 24
        width: 197.5
        horizontalAlignment: Text.AlignRight
        text: "Search engine:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    PopupBox {
        x: 265.5
        y: 20
        width: 126
        currentText: root.engineIndex >= 0 && root.engineIndex < root.searchEngines.length
                     ? root.searchEngines[root.engineIndex] : ""
        onClicked: if (root.searchEngines.length > 0) root.engineIndex = (root.engineIndex + 1) % root.searchEngines.length
    }

    CheckRow {
        x: 265.5
        y: 50
        width: 300
        checked: root.alsoUseInPrivate
        label: "Also use in Private Browsing"
        onToggled: root.alsoUseInPrivate = !root.alsoUseInPrivate
    }

    Text {
        x: 62
        y: 92
        width: 197.5
        horizontalAlignment: Text.AlignRight
        text: "Private Browsing search engine:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    PopupBox {
        x: 265.5
        y: 88
        width: 126
        currentText: root.privateEngineIndex >= 0 && root.privateEngineIndex < root.searchEngines.length
                     ? root.searchEngines[root.privateEngineIndex] : ""
        onClicked: if (root.searchEngines.length > 0) root.privateEngineIndex = (root.privateEngineIndex + 1) % root.searchEngines.length
    }

    Text {
        x: 62
        y: 134
        width: 197.5
        horizontalAlignment: Text.AlignRight
        text: "Smart Search field:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    CheckRow {
        x: 265.5
        y: 134
        width: 340
        checked: root.includeSearchEngineSuggestions
        label: "Include search engine suggestions"
        onToggled: root.includeSearchEngineSuggestions = !root.includeSearchEngineSuggestions
    }
    CheckRow {
        x: 265.5
        y: 158
        width: 340
        checked: root.includeSafariSuggestions
        label: "Include Safari Suggestions"
        onToggled: root.includeSafariSuggestions = !root.includeSafariSuggestions
    }
    CheckRow {
        x: 265.5
        y: 182
        width: 200
        checked: root.enableQuickWebsiteSearch
        label: "Enable Quick Website Search"
        onToggled: root.enableQuickWebsiteSearch = !root.enableQuickWebsiteSearch
    }

    Rectangle {
        x: 473
        y: 178
        width: 142
        height: 24
        radius: 6
        color: root.canManageWebsites ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Manage Websites..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canManageWebsites ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canManageWebsites
            onClicked: root.manageWebsitesClicked()
        }
    }

    CheckRow {
        x: 265.5
        y: 206
        width: 340
        checked: root.preloadTopHit
        label: "Preload Top Hit in the background"
        onToggled: root.preloadTopHit = !root.preloadTopHit
    }
    CheckRow {
        x: 265.5
        y: 230
        width: 340
        checked: root.showStartPage
        label: "Show Start Page"
        onToggled: root.showStartPage = !root.showStartPage
    }

    // Help ? button (635, 222, 24x24)
    Rectangle {
        x: 635
        y: 222
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
