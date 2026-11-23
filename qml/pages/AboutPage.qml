import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    backgroundColor: "#0D0D0D"

    palette.colorScheme: Theme.LightOnDark
    palette.primaryColor: "#F5F5F5"
    palette.secondaryColor: "#9E9E9E"
    palette.highlightColor: "#FF9000"
    palette.secondaryHighlightColor: "#FFB24D"
    palette.highlightBackgroundColor: "#FF9000"
    palette.highlightDimmerColor: "#7A4500"
    palette.overlayBackgroundColor: "#0D0D0D"

    objectName: "aboutPage"
    allowedOrientations: Orientation.All

    SilicaFlickable {
        objectName: "flickable"
        anchors.fill: parent
        contentHeight: layout.height + Theme.paddingLarge

        Column {
            id: layout
            objectName: "layout"
            width: parent.width

            PageHeader {
                objectName: "pageHeader"
                title: qsTr("О приложении")
                // titleColor: "#FF9000" — по желанию
            }

            Label {
                objectName: "descriptionText"
                anchors { left: parent.left; right: parent.right; margins: Theme.horizontalPageMargin }
                color: "#9E9E9E"
                font.pixelSize: Theme.fontSizeSmall
                textFormat: Text.RichText
                wrapMode: Text.WordWrap
                text: qsTr("#descriptionText")
            }

            SectionHeader {
                objectName: "licenseHeader"
                text: qsTr("3-Clause BSD License")
                color: "#FF9000"
            }

            Label {
                objectName: "licenseText"
                anchors { left: parent.left; right: parent.right; margins: Theme.horizontalPageMargin }
                color: "#9E9E9E"
                font.pixelSize: Theme.fontSizeSmall
                textFormat: Text.RichText
                wrapMode: Text.WordWrap
                text: qsTr("#licenseText")
            }
        }
    }
}
