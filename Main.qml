pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 340
    height: 560
    visible: true
    title: "Calculator"
    color: palette.window

    // qmllint disable unqualified
    property bool hideKeypad: false
    readonly property var backend: Backend
    property string currentCalculation: "0"
    property string currentResult: ""
    property bool showingHistory: false
    property bool showingScientific: false

    readonly property int marginXs: 5
    readonly property int marginSm: 10
    readonly property int marginMd: 20
    readonly property int marginLg: 30

    SystemPalette {
        id: palette
        colorGroup: SystemPalette.Active
    }

    ListModel {
        id: historyModel
    }

    function isOperator(value) {
        return value === "+" || value === "-" || value === "*" || value === "/" || value === "^";
    }

    function normalizeExpression(expression) {
        return expression.replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-").replace(/\s/g, "");
    }

    function lastCharacter() {
        return normalizeExpression(currentCalculation).charAt(normalizeExpression(currentCalculation).length - 1);
    }

    function currentNumberHasDecimal() {
        const expression = normalizeExpression(currentCalculation);
        for (let i = expression.length - 1; i >= 0; --i) {
            const character = expression.charAt(i);
            if (character === ".")
                return true;
            if (isOperator(character))
                return false;
        }
        return false;
    }

    function replaceEquation(value) {
        currentCalculation = value.length > 0 ? value : "0";
        expressionField.cursorPosition = currentCalculation.length;
        currentResult = "";
    }

    function insertText(text) {
        expressionField.forceActiveFocus();

        if (currentCalculation === "0" && text !== "." && !isOperator(text)) {
            currentCalculation = text;
            expressionField.cursorPosition = currentCalculation.length;
        } else if (expressionField.selectedText.length > 0) {
            expressionField.remove(expressionField.selectionStart, expressionField.selectionEnd);
            expressionField.insert(expressionField.cursorPosition, text);
            currentCalculation = expressionField.text;
        } else {
            expressionField.insert(expressionField.cursorPosition, text);
            currentCalculation = expressionField.text;
        }

        currentResult = "";
    }

    function appendDigit(digit) {
        if (currentCalculation === "Error")
            replaceEquation(digit === "." ? "0." : digit);
        else if (digit === "." && currentNumberHasDecimal())
            return;
        else if (digit === "." && isOperator(lastCharacter()))
            insertText("0.");
        else
            insertText(digit);
    }

    function appendFunction(functionName) {
        insertText(functionName + "(");
    }

    function appendConstant(constant) {
        insertText(constant);
    }

    function appendOperator(operator) {
        if (currentCalculation === "Error")
            replaceEquation("0");

        const normalized = normalizeExpression(currentCalculation);
        const last = normalized.charAt(normalized.length - 1);
        if (isOperator(last) && expressionField.cursorPosition === currentCalculation.length) {
            if (operator === "-" && last !== "-")
                insertText(operator);
            else
                replaceEquation(currentCalculation.slice(0, -1) + operator);
            return;
        }

        insertText(operator);
    }

    function clearAll() {
        currentCalculation = "0";
        currentResult = "";
        expressionField.cursorPosition = currentCalculation.length;
        expressionField.forceActiveFocus();
    }

    function backspace() {
        expressionField.forceActiveFocus();
        if (expressionField.selectedText.length > 0) {
            expressionField.remove(expressionField.selectionStart, expressionField.selectionEnd);
            currentCalculation = expressionField.text.length > 0 ? expressionField.text : "0";
        } else if (currentCalculation.length <= 1) {
            currentCalculation = "0";
        } else if (expressionField.cursorPosition > 0) {
            const position = expressionField.cursorPosition;
            expressionField.remove(position - 1, position);
            currentCalculation = expressionField.text.length > 0 ? expressionField.text : "0";
            expressionField.cursorPosition = Math.max(0, position - 1);
        }
        currentResult = "";
    }

    function toggleSign() {
        if (currentCalculation === "0" || currentCalculation === "Error")
            return;
        let start = currentCalculation.length - 1;
        while (start >= 0 && !isOperator(normalizeExpression(currentCalculation.charAt(start))))
            --start;

        if (start >= 0 && currentCalculation.charAt(start) === "-" && (start === 0 || isOperator(normalizeExpression(currentCalculation.charAt(start - 1)))))
            currentCalculation = currentCalculation.slice(0, start) + currentCalculation.slice(start + 1);
        else
            currentCalculation = currentCalculation.slice(0, start + 1) + "-" + currentCalculation.slice(start + 1);

        expressionField.cursorPosition = currentCalculation.length;
        currentResult = "";
    }

    function historyText(expression, result) {
        return expression + " = " + result;
    }

    function calculate() {
        const expression = currentCalculation.trim();
        const result = root.backend.evaluateExpression(expression);
        currentResult = result;

        if (result !== "Error") {
            historyModel.insert(0, {
                "expression": expression,
                "result": result
            });
        }

        expressionField.forceActiveFocus();
        expressionField.cursorPosition = currentCalculation.length;
    }

    Shortcut {
        sequences: ["Return", "Enter"]
        onActivated: root.calculate()
    }

    Shortcut {
        sequence: StandardKey.Delete
        onActivated: root.clearAll()
    }

    Shortcut {
        sequence: "Esc"
        onActivated: root.clearAll()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: root.marginSm

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                ScreenButton {
                    id: scientificModeButton
                    text: root.showingScientific ? "󰪚" : "󰡱"
                    ToolTip.text: root.showingScientific ? "Hide scientific keypad" : "Show scientific keypad"
                    onClicked: root.showingScientific = !root.showingScientific
                }
                ScreenButton {
                    id: historyButton
                    text: root.showingHistory ? "" : ""
                    ToolTip.text: root.showingHistory ? "Show keypad" : "Show history"
                    onClicked: root.showingHistory = !root.showingHistory
                }
                ScreenButton {
                    id: hideKeypadButton
                    text: root.hideKeypad ? "" : ""
                    ToolTip.text: root.showingHistory ? "Hide keypad" : "Show keypad"
                    onClicked: root.hideKeypad = !root.hideKeypad
                }
            }

            Rectangle {
                id: screen
                radius: 10
                Layout.preferredHeight: 122
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: palette.base

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: root.marginSm / 2

                    TextField {
                        id: expressionField
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        text: root.currentCalculation
                        selectByMouse: true
                        horizontalAlignment: TextInput.AlignRight
                        font.pixelSize: 40
                        background: Item {}
                        inputMethodHints: Qt.ImhNoPredictiveText
                        onTextEdited: {
                            root.currentCalculation = text.length > 0 ? text : "0";
                            root.currentResult = "";
                        }
                        onAccepted: root.calculate()

                        Component.onCompleted: {
                            forceActiveFocus();
                            cursorPosition = text.length;
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 30
                        radius: 5
                        Layout.fillWidth: true
                        color: palette.alternateBase
                        Label {
                            anchors.fill: parent
                            anchors.margins: 2
                            text: root.currentResult.length > 0 ? "= " + root.currentResult : " "
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideLeft
                            font.pixelSize: 22
                            color: root.currentResult === "Error" ? "#ef4444" : palette.highlight
                        }
                    }
                }
            }
        }

        PadWrapper {
            id: keypad
            visible: !root.showingHistory && !root.hideKeypad
            RowLayout {
                anchors.fill: parent
                spacing: Root.marginMd

                GridLayout {
                    visible: root.showingScientific
                    Layout.preferredWidth: 300
                    Layout.fillHeight: true
                    columns: 4

                    Repeater {
                        model: [
                            {
                                "label": "sin",
                                "insert": "sin(",
                                "kind": "text"
                            },
                            {
                                "label": "cos",
                                "insert": "cos(",
                                "kind": "text"
                            },
                            {
                                "label": "tan",
                                "insert": "tan(",
                                "kind": "text"
                            },
                            {
                                "label": "√",
                                "insert": "sqrt(",
                                "kind": "text"
                            },
                            {
                                "label": "log",
                                "insert": "log(",
                                "kind": "text"
                            },
                            {
                                "label": "ln",
                                "insert": "ln(",
                                "kind": "text"
                            },
                            {
                                "label": "π",
                                "insert": "pi",
                                "kind": "text"
                            },
                            {
                                "label": "e",
                                "insert": "e",
                                "kind": "text"
                            },
                            {
                                "label": "x²",
                                "insert": "^2",
                                "kind": "text"
                            },
                            {
                                "label": "xʸ",
                                "insert": "^",
                                "kind": "operator"
                            },
                            {
                                "label": "(",
                                "insert": "(",
                                "kind": "text"
                            },
                            {
                                "label": ")",
                                "insert": ")",
                                "kind": "text"
                            },
                            {
                                "label": "abs",
                                "insert": "abs(",
                                "kind": "text"
                            },
                            {
                                "label": "n!",
                                "insert": "!",
                                "kind": "text"
                            },
                            {
                                "label": "exp",
                                "insert": "exp(",
                                "kind": "text"
                            },
                            {
                                "label": "%",
                                "insert": "%",
                                "kind": "text"
                            }
                        ]
                        delegate: Button {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: modelData.label
                            onClicked: {
                                if (modelData.kind === "operator")
                                    root.appendOperator(modelData.insert);
                                else
                                    root.insertText(modelData.insert);
                            }
                        }
                    }
                }

                GridLayout {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    columns: 4

                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "⌫"
                        onClicked: root.backspace()
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "C"
                        onClicked: root.clearAll()
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "󱓉"
                        onClicked: root.toggleSign()
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "÷"
                        onClicked: root.appendOperator("/")
                    }

                    Repeater {
                        model: ["7", "8", "9"]
                        delegate: Button {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: modelData
                            onClicked: root.appendDigit(modelData)
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "×"
                        onClicked: root.appendOperator("*")
                    }

                    Repeater {
                        model: ["4", "5", "6"]
                        delegate: Button {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: modelData
                            onClicked: root.appendDigit(modelData)
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "−"
                        onClicked: root.appendOperator("-")
                    }

                    Repeater {
                        model: ["1", "2", "3"]
                        delegate: Button {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            text: modelData
                            onClicked: root.appendDigit(modelData)
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "+"
                        onClicked: root.appendOperator("+")
                    }

                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.columnSpan: 2
                        text: "0"
                        onClicked: root.appendDigit("0")
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "."
                        onClicked: root.appendDigit(".")
                    }
                    Button {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: "="
                        highlighted: true
                        onClicked: root.calculate()
                    }
                }
            }
        }

        PadWrapper {
            id: history
            visible: root.showingHistory && !root.hideKeypad
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: root.marginSm

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        Layout.fillWidth: true
                        text: "History"
                        font.pixelSize: 18
                        font.bold: true
                        color: palette.text
                    }

                    Button {
                        text: "Clear"
                        enabled: historyModel.count > 0
                        onClicked: historyModel.clear()
                    }
                }

                Label {
                    visible: historyModel.count === 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: "No calculations yet"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: palette.mid
                }

                ScrollView {
                    visible: historyModel.count > 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ListView {
                        id: historyList
                        model: historyModel
                        spacing: root.marginSm

                        delegate: Rectangle {
                            id: historyDelegate

                            required property string expression
                            required property string result

                            width: historyList.width
                            implicitHeight: historyEntryLayout.implicitHeight + 16
                            radius: 8
                            color: palette.window
                            border.color: palette.mid

                            RowLayout {
                                id: historyEntryLayout
                                anchors.fill: parent
                                anchors.margins: root.marginSm
                                spacing: root.marginSm

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: root.marginXs

                                    Label {
                                        Layout.fillWidth: true
                                        text: historyDelegate.expression
                                        elide: Text.ElideLeft
                                        horizontalAlignment: Text.AlignRight
                                        color: palette.text
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: "= " + historyDelegate.result
                                        elide: Text.ElideLeft
                                        horizontalAlignment: Text.AlignRight
                                        font.pixelSize: 18
                                        color: palette.highlight
                                    }
                                }

                                Button {
                                    text: "Copy"
                                    onClicked: root.backend.copyToClipboard(root.historyText(historyDelegate.expression, historyDelegate.result))
                                }

                                Button {
                                    text: "Use"
                                    onClicked: {
                                        root.currentCalculation = historyDelegate.expression;
                                        root.currentResult = historyDelegate.result;
                                        root.showingHistory = false;
                                        expressionField.forceActiveFocus();
                                        expressionField.cursorPosition = root.currentCalculation.length;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    component ScreenButton: Button {
        id: screenButton
        Layout.preferredWidth: 40
        Layout.fillHeight: true
        ToolTip.visible: hovered
    }

    component PadWrapper: Item {
        Layout.minimumHeight: parent.height * 0.7
        Layout.fillWidth: true
    }
}
