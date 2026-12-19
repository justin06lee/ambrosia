import QtQuick
import Quickshell
import "../parts"
import "../../../out/build/qmlshot/shell"

// A confirmation.
Desk {
    then: () => bar.ambrosiaMenu().find(m => m.text === "Restart…").action()
}
