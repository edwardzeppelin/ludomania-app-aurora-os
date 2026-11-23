import QtQuick 2.0
import Sailfish.Silica 1.0

ApplicationWindow {
    objectName: "applicationWindow"
    initialPage: Qt.resolvedUrl("pages/MainPage.qml")
    cover: Qt.resolvedUrl("cover/DefaultCoverPage.qml")
    allowedOrientations: defaultAllowedOrientations

    // Палитра задается напрямую через цвета (без AppTheme)
    palette.colorScheme: Theme.LightOnDark
    palette.primaryColor: "#F5F5F5"
    palette.secondaryColor: "#9E9E9E"
    palette.highlightColor: "#FF9000"
    palette.highlightBackgroundColor: "#FF9000"
    palette.overlayBackgroundColor: "#0D0D0D"
}
