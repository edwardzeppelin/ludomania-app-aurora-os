import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    objectName: "defaultCover"

    CoverTemplate {
        objectName: "applicationCover"
        primaryText: "App"
        secondaryText: qsTr("Ludomania App")
        icon {
            source: Qt.resolvedUrl("../icons/LudomaniaApp.svg")
            sourceSize { width: icon.width; height: icon.height }
        }
    }
}
