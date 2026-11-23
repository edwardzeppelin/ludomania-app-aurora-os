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

    allowedOrientations: Orientation.Portrait

    property bool spinning: false
    property int betAmount: 0
    property int credits: 0
    property bool hasResult: false
    property int lastWinnings: 0
    property var pendingColumns: []
    property int reelsStopped: 0

    readonly property var symbolNames: [
        "heel", "bucks", "glassofwine", "diamond",
        "goldbar", "luxurycar", "luckyseven", "vipcard", "lion"
    ]
    readonly property int symbolCount: symbolNames.length

    readonly property real reelGap: Theme.paddingSmall
    readonly property real reelWidth: Math.floor(
        (page.width - Theme.horizontalPageMargin * 2 - reelGap * 4) / 3)
    readonly property real reelHeight: Math.floor(reelWidth * 1.45)

    Component.onCompleted: page.refreshCredits()

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge * 2

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Игровой автомат")
                // titleColor: "#FF9000"
            }

            Column {
                spacing: Theme.paddingSmall

                Label {
                    x: Theme.horizontalPageMargin
                    text: qsTr("Кредиты: %1").arg(page.credits)
                    color: "#FF9000"
                    font.pixelSize: Theme.fontSizeExtraLarge
                }

                Label {
                    x: Theme.horizontalPageMargin
                    text: page.betAmount > 0
                          ? qsTr("Ставка: %1 кредитов").arg(page.betAmount)
                          : qsTr("Ставка не выбрана")
                    color: "#9E9E9E"
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            Item {
                width: parent.width
                height: page.reelHeight + page.reelGap * 2

                Rectangle {
                    anchors.centerIn: parent
                    width: reelsRow.width + page.reelGap * 2
                    height: reelsRow.height + page.reelGap * 2
                    radius: Theme.paddingLarge
                    color: "#0D0D0D"
                    border.width: page.hasResult && page.lastWinnings > 0 ? 3 : 0
                    border.color: page.hasResult && page.lastWinnings > 0
                              ? "#FF9000"
                              : "rgba(255, 255, 255, 0.05)"
                }

                Row {
                    id: reelsRow
                    anchors.centerIn: parent
                    spacing: page.reelGap

                    Repeater {
                        id: reelsRepeater
                        model: 3

                        delegate: Rectangle {
                            id: reel

                            property int reelIndex: index
                            property bool settling: false

                            signal stopped()
                            onStopped: page.onReelStopped()

                            readonly property real rowH: height / 3
                            readonly property real cycleH: rowH * page.symbolCount

                            width: page.reelWidth
                            height: page.reelHeight
                            radius: Theme.paddingMedium
                            color: "#0D0D0D"
                            clip: true

                            ListView {
                                id: stripView
                                anchors.fill: parent
                                clip: true
                                interactive: false
                                boundsBehavior: Flickable.StopAtBounds
                                cacheBuffer: reel.rowH * 4
                                model: page.symbolCount * 8

                                delegate: Item {
                                    width: stripView.width
                                    height: reel.rowH

                                    Image {
                                        anchors.centerIn: parent
                                        width: Math.min(parent.width, parent.height) * 0.8
                                        height: width
                                        source: "../images/"
                                                    + page.symbolNames[index % page.symbolCount]
                                                    + ".png"
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                    }
                                }
                            }

                            NumberAnimation { id: idleSpin; target: stripView; property: "contentY"; duration: 800; loops: Animation.Infinite; easing.type: Easing.Linear }
                            NumberAnimation { id: stopSpinAnim; target: stripView; property: "contentY"; duration: 800; easing.type: Easing.OutCubic; onStopped: { if (!reel.settling) return; reel.settling = false; stripView.contentY = stripView.contentY % reel.cycleH; reel.stopped() } }

                            Component.onCompleted: stripView.contentY = phaseFor(reel.reelIndex)
                            function phaseFor(symbolIndex) { var n = page.symbolCount; var normalized = ((symbolIndex - 1) % n + n) % n; return normalized * rowH }
                            function startSpin() { settling = false; stopSpinAnim.stop(); stripView.contentY = stripView.contentY + 2 * cycleH; idleSpin.from = stripView.contentY; idleSpin.to = stripView.contentY + 2 * cycleH; idleSpin.start() }
                            function stopSpin(symbolIndex) { idleSpin.stop(); var base = stripView.contentY; var phase = phaseFor(symbolIndex); var cyclesAhead = Math.ceil((base + 2 * cycleH - phase) / cycleH); var target = phase + cyclesAhead * cycleH; settling = true; stopSpinAnim.from = base; stopSpinAnim.to = target; stopSpinAnim.start() }
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall

                // Строка с кнопками по 100
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.paddingMedium

                    Button {
                        width: (page.width - Theme.horizontalPageMargin * 2 - Theme.paddingMedium) / 2
                        height: Theme.itemSizeMedium
                        text: "-100"
                        enabled: !page.spinning && page.betAmount > 0
                        onClicked: page.addBet(-100)
                        backgroundColor: "#161616"
                        color: "#FF9000"
                        highlightBackgroundColor: "#FFB24D"
                        highlightColor: "#0D0D0D"
                        border.color: "#FF9000"
                    }

                    Button {
                        width: (page.width - Theme.horizontalPageMargin * 2 - Theme.paddingMedium) / 2
                        height: Theme.itemSizeMedium
                        text: "+100"
                        enabled: !page.spinning
                        onClicked: page.addBet(100)
                        backgroundColor: "#161616"
                        color: "#FF9000"
                        highlightBackgroundColor: "#FFB24D"
                        highlightColor: "#0D0D0D"
                        border.color: "#FF9000"
                    }
                }

                // Строка с кнопками по 1000
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.paddingMedium

                    Button {
                        width: (page.width - Theme.horizontalPageMargin * 2 - Theme.paddingMedium) / 2
                        height: Theme.itemSizeMedium
                        text: "-1000"
                        enabled: !page.spinning && page.betAmount > 0
                        onClicked: page.addBet(-1000)
                        backgroundColor: "#161616"
                        color: "#FF9000"
                        highlightBackgroundColor: "#FFB24D"
                        highlightColor: "#0D0D0D"
                        border.color: "#FF9000"
                    }

                    Button {
                        width: (page.width - Theme.horizontalPageMargin * 2 - Theme.paddingMedium) / 2
                        height: Theme.itemSizeMedium
                        text: "+1000"
                        enabled: !page.spinning
                        onClicked: page.addBet(1000)
                        backgroundColor: "#161616"
                        color: "#FF9000"
                        highlightBackgroundColor: "#FFB24D"
                        highlightColor: "#0D0D0D"
                        border.color: "#FF9000"
                    }
                }

                // Крутить
                Button {
                    x: Theme.horizontalPageMargin
                    width: page.width - Theme.horizontalPageMargin * 2
                    height: Theme.itemSizeMedium
                    text: page.spinning ? qsTr("Крутится…") : qsTr("Крутить")
                    enabled: !page.spinning && page.betAmount > 0 && page.credits >= page.betAmount
                    onClicked: page.spin()
                    backgroundColor: "#FF9000"
                    color: "#0D0D0D"
                    highlightBackgroundColor: "#FFB24D"
                    highlightColor: "#0D0D0D"
                    border.color: "transparent"
                    implicitHeight: Theme.itemSizeMedium
                }

                Label {
                    x: Theme.horizontalPageMargin
                    width: page.width - Theme.horizontalPageMargin * 2
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: page.spinning
                          ? qsTr("Барабаны крутятся…")
                          : page.hasResult
                            ? (page.lastWinnings > 0
                               ? qsTr("Выигрыш: %1 кредитов!").arg(page.lastWinnings)
                               : qsTr("Выигрыша нет. Попробуйте ещё раз."))
                            : (page.betAmount <= 0
                               ? qsTr("Выберите ставку")
                               : page.credits < page.betAmount
                                  ? qsTr("Недостаточно кредитов — уменьшите ставку")
                                  : qsTr("Нажмите «Крутить»"))
                    color: page.hasResult && page.lastWinnings > 0 ? "#FF9000" : "#9E9E9E"
                    font.pixelSize: Theme.fontSizeMedium
                }
            }
        }
    }

    Timer { id: reelStopTimer1; interval: 700; onTriggered: page.stopReel(0) }
    Timer { id: reelStopTimer2; interval: 1050; onTriggered: page.stopReel(1) }
    Timer { id: reelStopTimer3; interval: 1400; onTriggered: page.stopReel(2) }

    function refreshCredits() { page.credits = slotMachine.getCredits() }
    function addBet(delta) {
        if (page.spinning) return
        page.betAmount = Math.max(0, page.betAmount + delta)
        page.hasResult = false; page.lastWinnings = 0
    }
    function spin() {
        if (page.spinning) return
        if (page.betAmount <= 0) return
        if (page.credits < page.betAmount) return
        page.spinning = true; page.hasResult = false; page.lastWinnings = 0; page.pendingColumns = []; page.reelsStopped = 0
        for (var i = 0; i < reelsRepeater.count; ++i) reelsRepeater.itemAt(i).startSpin()
        slotMachine.bet(page.betAmount); slotMachine.spin()
        page.pendingColumns = slotMachine.getScreen(); page.lastWinnings = slotMachine.getLastWinnings()
        // page.refreshCredits() УБРАНО отсюда — баланс не обновляется до остановки барабанов
        reelStopTimer1.start(); reelStopTimer2.start(); reelStopTimer3.start()
    }
    function stopReel(reelIndex) {
        if (reelIndex >= page.pendingColumns.length) return
        var centerId = page.pendingColumns[reelIndex][1]
        var reelItem = reelsRepeater.itemAt(reelIndex)
        if (reelItem) reelItem.stopSpin(centerId - 1)
    }
    function onReelStopped() {
        page.reelsStopped += 1
        if (page.reelsStopped >= 3) {
            page.spinning = false
            page.hasResult = true
            page.refreshCredits()  // Обновляем баланс только после остановки всех барабанов
        }
    }
}
