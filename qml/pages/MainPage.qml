/*
import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    objectName: "mainPage"
    allowedOrientations: Orientation.All

    PageHeader {
        objectName: "pageHeader"
        title: qsTr("Ludomania App")
        extraContent.children: [
            IconButton {
                objectName: "aboutButton"
                icon.source: "image://theme/icon-m-about"
                anchors.verticalCenter: parent.verticalCenter

                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
        ]
    }
}
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    // Заголовок страницы с эффектом "pull-down" меню
    SilicaFlickable {
        anchors.fill: parent

        // Pull-down меню (вытягивается сверху)
        PullDownMenu {
            MenuItem {
                text: "О приложении"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: "Настройки"
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }
            MenuItem {
                text: "Выход"
                onClicked: Qt.quit()
            }
        }

        // Push-up меню (вытягивается снизу, опционально)
        PushUpMenu {
            MenuItem {
                text: "Обновить"
                onClicked: console.log("Обновление...")
            }
        }

        contentHeight: column.height

        Column {
            id: column
            width: page.width
            spacing: Theme.paddingLarge

            // Заголовок страницы
            PageHeader {
                title: "Главное меню"
            }

            // Простая кнопка
            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Начать игру"
                onClicked: {
                    // Переход на другую страницу
                    pageStack.push(Qt.resolvedUrl("GamePage.qml"))
                }
            }

            // Список пунктов меню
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
                        }

                        Label {
                            text: model.name
                            anchors.verticalCenter: parent.verticalCenter
                            color: delegate.highlighted ? Theme.highlightColor : Theme.primaryColor
                        }
                    }

                    onClicked: {
                        console.log("Выбрано: " + model.name)
                        // Пример навигации:
                        // pageStack.push(Qt.resolvedUrl(model.name + "Page.qml"))
                    }
                }
            }
        }

        // Индикатор прокрутки
        VerticalScrollDecorator {}
    }
}
