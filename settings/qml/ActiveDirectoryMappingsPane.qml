import QtQuick
import Ambrosia

// macOS 27.3 Directory Utility — Active Directory > Mappings tab (518×204)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool matchNib: false
    property bool gidEnabled: !matchNib
    property bool mapUid: false
    property bool mapUserGid: false
    property bool mapGroupGid: false
    property string uidAttribute: ""
    property string userGidAttribute: ""
    property string groupGidAttribute: ""

    signal mappingToggled(string key, bool enabled)
    signal attributeEdited(string key, string value)

    implicitWidth: 518
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 11
        width: 478
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: qsTr("Select options below to use specific Active Directory attributes instead of dynamically generated information for macOS:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    // Row 0: Map UID to attribute
    Item {
        x: 40
        y: 53
        width: 459
        height: 26

        Rectangle {
            x: 0
            y: 5
            width: 16
            height: 16
            radius: 4.5
            color: root.mapUid ? "#017aff" : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cb0Tick
                anchors.fill: parent
                visible: root.mapUid
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.2)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapUid = !root.mapUid
                    root.mappingToggled("uid", root.mapUid)
                }
            }
        }

        Text {
            x: 23
            y: 5
            text: qsTr("Map UID to attribute:")
            color: root.dk ? "#e3e3e3" : "#343434"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapUid = !root.mapUid
                    root.mappingToggled("uid", root.mapUid)
                }
            }
        }

        Rectangle {
            x: 195.5
            y: 0
            width: 263.5
            height: 26
            radius: 7.5
            color: root.dk ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                visible: uidInput.text.length === 0
                text: qsTr("uniqueID")
                color: root.dk ? "#adadad" : "#898989"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            TextInput {
                id: uidInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.uidAttribute
                color: root.dk ? "#fbfbfb" : "#050505"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                onTextEdited: {
                    root.uidAttribute = text
                    root.attributeEdited("uid", text)
                }
            }
        }
    }

    // Row 1: Map user GID to attribute
    Item {
        x: 40
        y: 85
        width: 459
        height: 26

        Rectangle {
            x: 0
            y: 5
            width: 16
            height: 16
            radius: 4.5
            color: root.mapUserGid
                ? "#017aff"
                : (root.gidEnabled ? (root.dk ? "#403f3f" : "#ebebeb") : (root.dk ? "#302f2f" : "#f7f7f7"))

            Canvas {
                id: cb1Tick
                anchors.fill: parent
                visible: root.mapUserGid
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.2)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapUserGid = !root.mapUserGid
                    root.mappingToggled("userGid", root.mapUserGid)
                }
            }
        }

        Text {
            x: 23
            y: 5
            text: qsTr("Map user GID to attribute:")
            color: root.gidEnabled ? (root.dk ? "#e3e3e3" : "#343434") : (root.dk ? "#6d6d6d" : "#c3c3c3")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapUserGid = !root.mapUserGid
                    root.mappingToggled("userGid", root.mapUserGid)
                }
            }
        }

        Rectangle {
            x: 195.5
            y: 0
            width: 263.5
            height: 26
            radius: 7.5
            color: root.dk ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                visible: userGidInput.text.length === 0
                text: qsTr("primaryGroupID")
                color: root.dk ? "#d1d1d1" : "#555555"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            TextInput {
                id: userGidInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.userGidAttribute
                color: root.dk ? "#fbfbfb" : "#050505"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                onTextEdited: {
                    root.userGidAttribute = text
                    root.attributeEdited("userGid", text)
                }
            }
        }
    }

    // Row 2: Map group GID to attribute
    Item {
        x: 40
        y: 117
        width: 459
        height: 26

        Rectangle {
            x: 0
            y: 5
            width: 16
            height: 16
            radius: 4.5
            color: root.mapGroupGid
                ? "#017aff"
                : (root.gidEnabled ? (root.dk ? "#403f3f" : "#ebebeb") : (root.dk ? "#302f2f" : "#f7f7f7"))

            Canvas {
                id: cb2Tick
                anchors.fill: parent
                visible: root.mapGroupGid
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.2)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapGroupGid = !root.mapGroupGid
                    root.mappingToggled("groupGid", root.mapGroupGid)
                }
            }
        }

        Text {
            x: 23
            y: 5
            text: qsTr("Map group GID to attribute:")
            color: root.gidEnabled ? (root.dk ? "#e3e3e3" : "#343434") : (root.dk ? "#6d6d6d" : "#c3c3c3")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.mapGroupGid = !root.mapGroupGid
                    root.mappingToggled("groupGid", root.mapGroupGid)
                }
            }
        }

        Rectangle {
            x: 195.5
            y: 0
            width: 263.5
            height: 26
            radius: 7.5
            color: root.dk ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                visible: groupGidInput.text.length === 0
                text: qsTr("gidNumber")
                color: root.dk ? "#d1d1d1" : "#555555"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            TextInput {
                id: groupGidInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.groupGidAttribute
                color: root.dk ? "#fbfbfb" : "#050505"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                onTextEdited: {
                    root.groupGidAttribute = text
                    root.attributeEdited("groupGid", text)
                }
            }
        }
    }
}
