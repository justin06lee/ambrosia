// macOS 27.3 Golden Gate Simplified Chinese Fuzzy Pinyin equivalence rules sheet — pixel-matched to
// SCIMPinyinPreferencesModule-win-406x299 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 406
    implicitHeight: 299
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property var rules: []
    property int selectedIndex: -1

    signal ruleToggled(int index, bool enabled)
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // 3-column bordered zebra table with column gridlines
    Rectangle {
        id: tableFrame
        x: 20
        y: 20
        width: 366
        height: 230
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
        clip: true

        // Column header bar
        Item {
            id: headerBar
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Text {
                x: 0
                y: 8
                width: 52
                horizontalAlignment: Text.AlignHCenter
                text: "On"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.NativeRendering
            }

            Repeater {
                model: [52, 195, 342]
                delegate: Item {
                    required property real modelData
                    x: modelData
                    y: 0
                    width: 1
                    height: 27
                    Rectangle {
                        anchors.fill: parent
                        color: root.dk ? "#222222" : "#fbfbfb"
                    }
                    Rectangle {
                        x: 0
                        y: 6.5
                        width: 1
                        height: 15.5
                        color: root.dk ? "#464646" : "#e1e1e1"
                    }
                }
            }

            Text {
                x: 53
                y: 8
                width: 142
                horizontalAlignment: Text.AlignHCenter
                text: "Equate"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.NativeRendering
            }

            Text {
                x: 196
                y: 8
                width: 146
                horizontalAlignment: Text.AlignHCenter
                text: "With"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.NativeRendering
            }
        }

        // Header bottom rules (z: 2 above rows)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.dk ? "#2e2e2e" : "#e5e5e5"
        }

        // Zebra body (row0 height 23.5pt, rows 1..7 height 24pt, row8 height 8pt)
        Item {
            id: tableBody
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    readonly property bool evenRow: index % 2 === 0
                    x: 0
                    y: index === 0 ? 0 : 23.5 + (index - 1) * 24
                    width: tableBody.width
                    height: index === 0 ? 23.5 : 24
                    color: (root.selectedIndex === index && index < root.rules.length)
                        ? Theme.accent.bg
                        : (evenRow
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#292929" : "#f4f5f5"))

                    // Per-row vertical column gridlines matching exact composited sRGB
                    Repeater {
                        model: [52, 195, 342]
                        delegate: Rectangle {
                            required property real modelData
                            x: modelData
                            y: 0
                            width: 1
                            height: parent.height
                            color: evenRow
                                ? (root.dk ? "#393939" : "#e5e5e5")
                                : (root.dk ? "#434343" : "#dbdcdc")
                        }
                    }

                    Row {
                        visible: index < root.rules.length
                        anchors.fill: parent

                        Item {
                            width: 52
                            height: parent.height
                            Rectangle {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                radius: 4
                                color: (index < root.rules.length && root.rules[index].enabled)
                                    ? Theme.accent.bg
                                    : (root.dk ? "#343434" : "#dedede")
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (index < root.rules.length)
                                            root.ruleToggled(index, !root.rules[index].enabled)
                                    }
                                }
                            }
                        }

                        Text {
                            width: 143
                            height: parent.height
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: index < root.rules.length ? (root.rules[index].equate || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            renderType: Text.NativeRendering
                        }

                        Text {
                            width: 147
                            height: parent.height
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: index < root.rules.length ? (root.rules[index].with || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            renderType: Text.NativeRendering
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.rules.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // OK button
    Rectangle {
        id: okBtn
        x: 343.5
        y: 258
        width: 42.5
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dk ? "#404040" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
