import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    objectName: "defaultCover"

    Rectangle {
        anchors.fill: parent
        color: "#0D0D0D"
    }

    CoverTemplate {
        objectName: "applicationCover"
        primaryText: "Ludomania"
        secondaryText: qsTr("Автомат")
        icon {
            source: Qt.resolvedUrl("../icons/LudomaniaApp.svg")
            sourceSize { width: icon.width; height: icon.height }
            // color: УБРАН (в SDK 5.8 свойство color для icon внутри CoverTemplate не поддерживается иначе)
        }
    }
}
