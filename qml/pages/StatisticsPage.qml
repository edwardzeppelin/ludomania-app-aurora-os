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

    property var stats: ({})
    property string balanceText: "0"
    property string netText: "0"
    property string netColor: "#9E9E9E"
    property var gameRows: []
    property var moneyRows: []
    property var streakRows: []
    property var bonusRows: []

    Component.onCompleted: page.refresh()

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: contentColumn.height + Theme.paddingLarge * 2

        PullDownMenu {
            MenuItem {
                text: qsTr("Обновить")
                onClicked: page.refresh()
            }
        }

        Column {
            id: contentColumn
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Статистика")
            }

            Rectangle {
                x: Theme.horizontalPageMargin
                width: page.width - Theme.horizontalPageMargin * 2
                height: summaryColumn.height + Theme.paddingLarge * 2
                radius: Theme.paddingMedium
                color: "#161616"
                border.width: 1
                border.color: "#2A2A2A"

                Column {
                    id: summaryColumn
                    anchors.centerIn: parent
                    width: parent.width - Theme.paddingLarge * 2
                    spacing: Theme.paddingSmall

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("Текущий баланс")
                        color: "#9E9E9E"
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: page.balanceText
                        color: "#FF9000"
                        font.pixelSize: Theme.fontSizeExtraLarge
                        font.bold: true
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("Чистый результат: %1").arg(page.netText)
                        color: page.netColor
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: qsTr("Без учёта бонусных кредитов")
                        color: "#6E6E6E"
                        font.pixelSize: Theme.fontSizeExtraSmall
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 0

                SectionHeader {
                    text: qsTr("Игра")
                }

                Repeater {
                    model: page.gameRows
                    delegate: statRowDelegate
                }
            }

            Column {
                width: parent.width
                spacing: 0

                SectionHeader {
                    text: qsTr("Деньги")
                }

                Repeater {
                    model: page.moneyRows
                    delegate: statRowDelegate
                }
            }

            Column {
                width: parent.width
                spacing: 0

                SectionHeader {
                    text: qsTr("Серии")
                }

                Repeater {
                    model: page.streakRows
                    delegate: statRowDelegate
                }
            }

            Column {
                width: parent.width
                spacing: 0

                SectionHeader {
                    text: qsTr("Бонусы")
                }

                Repeater {
                    model: page.bonusRows
                    delegate: statRowDelegate
                }
            }
        }

        VerticalScrollDecorator {}
    }

    Component {
        id: statRowDelegate

        Item {
            width: page.width
            height: Theme.fontSizeMedium + Theme.paddingMedium * 2

            Label {
                id: nameLabel
                anchors.left: parent.left
                anchors.leftMargin: Theme.horizontalPageMargin
                anchors.right: valueLabel.left
                anchors.rightMargin: Theme.paddingMedium
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                color: "#9E9E9E"
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
            }

            Label {
                id: valueLabel
                anchors.right: parent.right
                anchors.rightMargin: Theme.horizontalPageMargin
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.value
                color: modelData.accent === true ? "#FF9000" : "#F5F5F5"
                font.pixelSize: Theme.fontSizeSmall
                font.bold: modelData.accent === true
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Theme.horizontalPageMargin
                anchors.rightMargin: Theme.horizontalPageMargin
                anchors.bottom: parent.bottom
                height: 1
                color: "#1F1F1F"
            }
        }
    }

    function refresh() {
        var s = slotMachine.getStatistics()
        page.stats = s

        var balance = s.balance || 0
        var spins = s.spins || 0
        var totalBet = s.totalBet || 0
        var totalWon = s.totalWon || 0
        var net = totalWon - totalBet

        page.balanceText = formatNumber(balance)
        page.netText = formatSigned(net)
        page.netColor = net > 0 ? "#FF9000" : "#9E9E9E"

        page.gameRows = [
            { label: qsTr("Спинов сыграно"), value: formatNumber(spins) },
            { label: qsTr("Выигрышей"), value: formatNumber(s.wins) },
            { label: qsTr("Проигрышей"), value: formatNumber(s.losses) },
            { label: qsTr("Доля выигрышей"), value: formatPercent(s.wins, spins) },
            { label: qsTr("Крупнейшая ставка"), value: formatNumber(s.biggestBet) },
            { label: qsTr("Средняя ставка"),
              value: spins > 0 ? formatNumber(Math.round(totalBet / spins)) : "—" }
        ]

        page.moneyRows = [
            { label: qsTr("Всего поставлено"), value: formatNumber(totalBet) },
            { label: qsTr("Всего выиграно"), value: formatNumber(totalWon) },
            { label: qsTr("Крупнейший выигрыш"), value: formatNumber(s.biggestWin),
              accent: (s.biggestWin || 0) > 0 },
            { label: qsTr("Возврат игроку (RTP)"),
              value: totalBet > 0 ? formatPercent(totalWon, totalBet) : "—" }
        ]

        page.streakRows = [
            { label: qsTr("Текущая серия выигрышей"), value: formatNumber(s.currentWinStreak),
              accent: (s.currentWinStreak || 0) > 0 },
            { label: qsTr("Лучшая серия выигрышей"), value: formatNumber(s.bestWinStreak),
              accent: (s.bestWinStreak || 0) > 0 },
            { label: qsTr("Текущая серия проигрышей"), value: formatNumber(s.currentLossStreak) },
            { label: qsTr("Худшая серия проигрышей"), value: formatNumber(s.worstLossStreak) }
        ]

        page.bonusRows = [
            { label: qsTr("Пополнений при нуле"), value: formatNumber(s.refills) },
            { label: qsTr("Бесплатных кредитов получено"), value: formatNumber(s.freeCredits),
              accent: (s.freeCredits || 0) > 0 }
        ]
    }

    function formatNumber(value) {
        var n = Math.round(Number(value) || 0)
        var negative = n < 0
        n = Math.abs(n)

        var text = n.toString()
        var result = ""

        while (text.length > 3) {
            result = " " + text.slice(-3) + result
            text = text.slice(0, -3)
        }

        result = text + result
        return negative ? "-" + result : result
    }

    function formatSigned(value) {
        var n = Math.round(Number(value) || 0)
        return (n > 0 ? "+" : "") + formatNumber(n)
    }

    function formatPercent(part, total) {
        var p = Number(part) || 0
        var t = Number(total) || 0

        if (t <= 0)
            return "—"

        return (p * 100 / t).toFixed(1).replace(".", ",") + " %"
    }
}
