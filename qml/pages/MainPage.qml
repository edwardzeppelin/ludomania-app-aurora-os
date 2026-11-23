import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    backgroundColor: "#0D0D0D"

    palette.colorScheme: Theme.LightOnDark
    palette.primaryColor: "#F5F5F5"
    palette.secondaryColor: "#9E9E9E"
    palette.highlightColor: "#FF9000"
    palette.secondaryHighlightColor: "#FFB24D"
    palette.highlightBackgroundColor: "#FF9000"
    palette.highlightDimmerColor: "#7A4500"
    palette.overlayBackgroundColor: "#0D0D0D"

    SilicaFlickable {
        anchors.fill: parent

        PullDownMenu {
            MenuItem { text: "О приложении"; onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml")) }
            MenuItem { text: "Настройки"; onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml")) }
            MenuItem { text: "Выход"; onClicked: Qt.quit() }
        }

        PushUpMenu {
            MenuItem { text: "Обновить"; onClicked: console.log("Обновление...") }
        }

        contentHeight: column.height

        Column {
            id: column
            width: page.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: "Главное меню"
                // titleColor удален, так какPalette primaryColor уже задает цвет текста по умолчанию, или можно оставить:
                // titleColor: "#FF9000"
            }

            Button {
                implicitHeight: Theme.itemSizeMedium
                backgroundColor: "#FF9000"
                color: "#0D0D0D"
                highlightBackgroundColor: "#FFB24D"
                highlightColor: "#0D0D0D"
                border.color: "transparent"
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Начать игру"
                onClicked: {
                    pageStack.push(Qt.resolvedUrl("GamePage.qml"))
                }
            }

            SilicaListView {
                id: menuList
                width: parent.width
                height: contentHeight

                model: ListModel {
                    ListElement { name: "Статистика"; icon: "image://theme/icon-m-stats" }
                    ListElement { name: "Рейтинг"; icon: "image://theme/icon-m-favorite" }
                    ListElement { name: "Достижения"; icon: "image://theme/icon-m-acknowledge" }
                    ListElement { name: "Помощь"; icon: "image://theme/icon-m-question" }
                }

                delegate: BackgroundItem {
                    id: delegate

                    Row {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * Theme.horizontalPageMargin
                        spacing: Theme.paddingMedium
                        height: parent.height

                        Image {
                            source: model.icon
                            anchors.verticalCenter: parent.verticalCenter
                            // color удален: иконка берет цвета из SVG или темы
                        }

                        Label {
                            text: model.name
                            anchors.verticalCenter: parent.verticalCenter
                            // color на лейбле берётся из palette или theme по умолчанию
                            // можно оставить как есть, или задать явно:
                            // color: delegate.highlighted ? "#FF9000" : "#9E9E9E"
                        }
                    }
                }
            }
        }

        VerticalScrollDecorator {}
    }
}
