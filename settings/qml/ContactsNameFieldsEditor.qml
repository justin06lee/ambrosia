import QtQuick
import Ambrosia

// macOS 27.3 Contacts Name Fields Editor — pixel-matched to NameViewNew.nib (570×151 pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool isCompany: true
    signal isCompanyToggled(bool checked)

    width: 570
    height: 151
    implicitWidth: 570
    implicitHeight: 151
    color: dark ? "#242222" : "#ffffff"

    readonly property color mainText: dark ? "#dad9d9" : "#515151"
    readonly property color subText: "#a7a7a7"

    // Row 1: Name fields
    Repeater {
        model: [
            { x: 2.5,   text: "Prefix" },
            { x: 70.5,  text: "First" },
            { x: 120.5, text: "Middle" },
            { x: 183.5, text: "Last" },
            { x: 230.0, text: "Suffix" },
            { x: 278.5, text: "Complete Name" }
        ]
        Text {
            x: modelData.x
            y: 9
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 17
            color: root.mainText
        }
    }

    // Row 2: Phonetic name fields
    Repeater {
        model: [
            { x: 2.0,   y: 29.0, text: "Phonetic first name" },
            { x: 130.0, y: 29.0, text: "Phonetic middle name" },
            { x: 276.0, y: 29.0, text: "Phonetic last name" },
            { x: 392.0, y: 27.5, text: "Complete phonetic name" }
        ]
        Text {
            x: modelData.x
            y: modelData.y
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.mainText
        }
    }

    // Row 3: Nickname
    Text {
        x: 2
        y: 42
        text: "Nickname"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.mainText
    }

    // Row 4: Job Title - Department
    Text { x: 2;    y: 54; text: "Job Title";  font.family: Theme.uiFont; font.pixelSize: 12; color: root.mainText }
    Text { x: 64.5; y: 54; text: "-";          font.family: Theme.uiFont; font.pixelSize: 12; color: root.subText }
    Text { x: 79.5; y: 54; text: "Department"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.mainText }

    // Row 5: Company
    Text { x: 2; y: 68.5; text: "Company"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.mainText }

    // Row 6: Phonetic company
    Text { x: 2; y: 85; text: "Phonetic company"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.subText }

    // Row 7: Pronoun
    Text { x: 2; y: 105; text: "Pronoun"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.subText }

    // Row 8: Company checkbox
    Row {
        x: 0
        y: 125
        spacing: 5

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: root.isCompany
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: root.isCompany
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.2, 7.2)
                    ctx.lineTo(5.8, 10.0)
                    ctx.lineTo(10.8, 4.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.isCompany = !root.isCompany
                    root.isCompanyToggled(root.isCompany)
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Company"
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.dark ? "#dedddd" : "#272727"
        }
    }
}
