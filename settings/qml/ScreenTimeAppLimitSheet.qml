// ScreenTimeAppLimitSheet.qml — macOS 27.3 Screen Time Create App Limit sheet
// Storyboard: ScreenTimePreferencesExtension.appex/AppLimits.storyboardc:EditLimit (540x501)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 540
    implicitHeight: 501
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string searchQuery: ""
    property bool everyDay: true
    property bool blockAtEnd: false
    property var categories: matchNib ? [] : ["All Apps & Categories", "Social", "Games", "Entertainment", "Creativity", "Productivity & Finance"]

    signal editCustomRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color placeholderColor: dark ? "#9a9a9a" : "#8c8c8c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblBorder: dark ? "#565656" : "#bdbdbd"
    readonly property color tblHdrRule: dark ? "#393939" : "#e5e5e5"
    readonly property color tblStripe: dark ? "#292929" : "#f4f5f5"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color markColor: dark ? "#e7e7e7" : "#2c2c2c"

    color: bgColor

    // Title + 3-line description
    Text {
        x: 18; y: 20
        text: "Create a new app limit:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.labelColor
    }

    Text {
        x: 18; y: 44; width: 504
        text: "App limits apply to all devices that are using iCloud for screen time. A notification will appear five minutes before the limit expires. By selecting a category, all future apps in that category installed from the App Store will be included in the limit."
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    // Apps, categories, and websites + Search pill
    Text {
        x: 18; y: 105
        text: "Apps, categories, and websites:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Canvas {
        id: searchPill
        x: 292; y: 100; width: 229; height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 228.0, 25.0, 12.5, 12.5)
            ctx.fill()
            ctx.stroke()

            // Magnifying glass glyph
            ctx.strokeStyle = root.placeholderColor
            ctx.lineWidth = 1.35
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(13.5, 11.8, 4.3, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(16.7, 15.0)
            ctx.lineTo(19.6, 17.9)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { searchPill.requestPaint() }
        }

        Text {
            visible: root.searchQuery.length === 0
            x: 25; y: 5
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
        }

        TextInput {
            x: 25; y: 5; width: 194; height: 16
            text: root.searchQuery
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.searchQuery = text
        }
    }

    // Bordered table box with Daily Average header & inset rounded zebra stripes
    Rectangle {
        x: 20; y: 129; width: 500; height: 235
        color: root.tblFill
        border.width: 1
        border.color: root.tblBorder

        Text {
            x: 374; y: 7
            text: "Daily Average"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
        }

        Rectangle {
            x: 1; y: 26.5; width: 498; height: 1
            color: root.tblHdrRule
        }

        Item {
            x: 1; y: 28; width: 498; height: 206
            clip: true

            Repeater {
                model: 3
                Rectangle {
                    x: 10
                    y: 41 + index * 72
                    width: 478
                    height: 36
                    radius: 6
                    color: root.tblStripe
                }
            }

            ListView {
                anchors.fill: parent
                model: root.categories
                delegate: Item {
                    width: ListView.view.width
                    height: 36
                    Text {
                        x: 20
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: root.labelColor
                    }
                }
            }
        }
    }

    // Time radios + Edit…
    Text {
        x: 18; y: 383
        text: "Time:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Item {
        x: 60; y: 383; width: 82.5; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.everyDay ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: root.everyDay
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.markColor
            }
        }
        Text {
            x: 22; y: 0
            text: "Every Day"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.everyDay = true
        }
    }

    Item {
        x: 60; y: 411; width: 82.5; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: !root.everyDay ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: !root.everyDay
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.markColor
            }
        }
        Text {
            x: 22; y: 0
            text: "Custom"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.everyDay = false
        }
    }

    Rectangle {
        x: 150.5; y: 407; width: 58; height: 24; radius: 6
        color: editMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Edit\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: editMa
            anchors.fill: parent
            onClicked: root.editCustomRequested()
        }
    }

    // Block at end of limit checkbox + caption
    Item {
        x: 20; y: 445; width: 142; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.blockAtEnd ? root.radioOnFill : root.radioOffFill
            Canvas {
                anchors.fill: parent
                visible: root.blockAtEnd
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.markColor
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Block at end of limit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.blockAtEnd = !root.blockAtEnd
        }
    }

    Text {
        x: 18; y: 467; width: 504
        text: root.matchNib ? "Do Not Localize" : "You can ask for more time when you reach your app limit."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }
}
