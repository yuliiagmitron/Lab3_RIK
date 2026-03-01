import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Controls.Material 2.15
import QtQuick.Layouts 1.15
import QtQuick.Dialogs 1.3

ApplicationWindow {
    id: root
    visible: true
    width: 580
    height: 560
    minimumWidth: 500
    minimumHeight: 500
    title: "Калькулятор кредиту та депозиту"

    Material.theme: Material.Light
    Material.accent: Material.Teal
    Material.primary: Material.BlueGrey

    color: "#f5f5f5"

    header: TabBar {
        id: tabBar
        Material.background: Material.primary
        Material.foreground: "white"

        TabButton {
            text: "Кредит"
            font.pixelSize: 15
            font.bold: tabBar.currentIndex === 0
        }
        TabButton {
            text: "Депозит"
            font.pixelSize: 15
            font.bold: tabBar.currentIndex === 1
        }
    }

    StackLayout {
        anchors.fill: parent
        anchors.margins: 16
        currentIndex: tabBar.currentIndex

        // ===================== Кредит =====================
        Flickable {
            clip: true
            contentHeight: creditCol.implicitHeight
            ColumnLayout {
                id: creditCol
                width: parent.width
                spacing: 14

                Pane {
                    Layout.fillWidth: true
                    Material.elevation: 2
                    Material.background: "white"
                    padding: 20

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 6

                        Label {
                            text: "Вхідні дані"
                            font.pixelSize: 16
                            font.bold: true
                            color: Material.color(Material.BlueGrey)
                        }

                        Rectangle { height: 1; Layout.fillWidth: true; color: "#e0e0e0" }

                        GridLayout {
                            columns: 2
                            columnSpacing: 16
                            rowSpacing: 12
                            Layout.fillWidth: true
                            Layout.topMargin: 8

                            Label { text: "Сума кредиту (грн):"; font.pixelSize: 14 }
                            SpinBox {
                                id: creditAmount
                                from: 1; to: 1000000000; value: 100000
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                            }

                            Label { text: "Річна ставка (%):"; font.pixelSize: 14 }
                            SpinBox {
                                id: creditRate
                                from: 1; to: 10000; value: 1800
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                                property real realValue: value / 100
                                textFromValue: function(value, locale) {
                                    return (value / 100).toFixed(2)
                                }
                                valueFromText: function(text, locale) {
                                    return Math.round(parseFloat(text) * 100)
                                }
                            }

                            Label { text: "Термін (місяців):"; font.pixelSize: 14 }
                            SpinBox {
                                id: creditMonths
                                from: 1; to: 600; value: 12
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                            }
                        }
                    }
                }

                RowLayout {
                    spacing: 12
                    Layout.fillWidth: true

                    Button {
                        text: "Розрахувати"
                        Layout.fillWidth: true
                        Material.background: Material.Teal
                        Material.foreground: "white"
                        font.pixelSize: 14
                        font.bold: true
                        onClicked: backend.calculateCredit(
                            creditAmount.value,
                            creditRate.realValue,
                            creditMonths.value
                        )
                    }
                    Button {
                        text: "Зберегти у файл"
                        Layout.fillWidth: true
                        Material.background: Material.BlueGrey
                        Material.foreground: "white"
                        font.pixelSize: 14
                        onClicked: creditFileDialog.open()
                    }
                }

                Pane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 160
                    Material.elevation: 2
                    Material.background: "white"
                    padding: 16

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 6

                        Label {
                            text: "Результат"
                            font.pixelSize: 16
                            font.bold: true
                            color: Material.color(Material.BlueGrey)
                        }

                        Rectangle { height: 1; Layout.fillWidth: true; color: "#e0e0e0" }

                        TextArea {
                            id: creditResultArea
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            readOnly: true
                            wrapMode: TextArea.Wrap
                            text: backend.creditResult
                            font.family: "monospace"
                            font.pixelSize: 13
                            placeholderText: "Натисніть «Розрахувати»..."
                            background: Rectangle { color: "transparent" }
                        }
                    }
                }
            }
        }

        // ===================== Депозит =====================
        Flickable {
            clip: true
            contentHeight: depositCol.implicitHeight
            ColumnLayout {
                id: depositCol
                width: parent.width
                spacing: 14

                Pane {
                    Layout.fillWidth: true
                    Material.elevation: 2
                    Material.background: "white"
                    padding: 20

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 6

                        Label {
                            text: "Вхідні дані"
                            font.pixelSize: 16
                            font.bold: true
                            color: Material.color(Material.BlueGrey)
                        }

                        Rectangle { height: 1; Layout.fillWidth: true; color: "#e0e0e0" }

                        GridLayout {
                            columns: 2
                            columnSpacing: 16
                            rowSpacing: 12
                            Layout.fillWidth: true
                            Layout.topMargin: 8

                            Label { text: "Сума депозиту (грн):"; font.pixelSize: 14 }
                            SpinBox {
                                id: depositAmount
                                from: 1; to: 1000000000; value: 50000
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                            }

                            Label { text: "Річна ставка (%):"; font.pixelSize: 14 }
                            SpinBox {
                                id: depositRate
                                from: 1; to: 10000; value: 1200
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                                property real realValue: value / 100
                                textFromValue: function(value, locale) {
                                    return (value / 100).toFixed(2)
                                }
                                valueFromText: function(text, locale) {
                                    return Math.round(parseFloat(text) * 100)
                                }
                            }

                            Label { text: "Термін (місяців):"; font.pixelSize: 14 }
                            SpinBox {
                                id: depositMonths
                                from: 1; to: 600; value: 12
                                editable: true
                                Layout.fillWidth: true
                                font.pixelSize: 14
                            }
                        }
                    }
                }

                RowLayout {
                    spacing: 12
                    Layout.fillWidth: true

                    Button {
                        text: "Розрахувати"
                        Layout.fillWidth: true
                        Material.background: Material.Teal
                        Material.foreground: "white"
                        font.pixelSize: 14
                        font.bold: true
                        onClicked: backend.calculateDeposit(
                            depositAmount.value,
                            depositRate.realValue,
                            depositMonths.value
                        )
                    }
                    Button {
                        text: "Зберегти у файл"
                        Layout.fillWidth: true
                        Material.background: Material.BlueGrey
                        Material.foreground: "white"
                        font.pixelSize: 14
                        onClicked: depositFileDialog.open()
                    }
                }

                Pane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 160
                    Material.elevation: 2
                    Material.background: "white"
                    padding: 16

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 6

                        Label {
                            text: "Результат"
                            font.pixelSize: 16
                            font.bold: true
                            color: Material.color(Material.BlueGrey)
                        }

                        Rectangle { height: 1; Layout.fillWidth: true; color: "#e0e0e0" }

                        TextArea {
                            id: depositResultArea
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            readOnly: true
                            wrapMode: TextArea.Wrap
                            text: backend.depositResult
                            font.family: "monospace"
                            font.pixelSize: 13
                            placeholderText: "Натисніть «Розрахувати»..."
                            background: Rectangle { color: "transparent" }
                        }
                    }
                }
            }
        }
    }

    // ===================== Діалоги збереження =====================

    FileDialog {
        id: creditFileDialog
        title: "Зберегти результат кредиту"
        folder: shortcuts.desktop
        selectExisting: false
        nameFilters: ["Текстові файли (*.txt)"]
        onAccepted: backend.saveToFile(fileUrl, "credit")
    }

    FileDialog {
        id: depositFileDialog
        title: "Зберегти результат депозиту"
        folder: shortcuts.desktop
        selectExisting: false
        nameFilters: ["Текстові файли (*.txt)"]
        onAccepted: backend.saveToFile(fileUrl, "deposit")
    }
}
