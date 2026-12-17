import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    readonly property bool isFocus: pomodoroManager ? pomodoroManager.sessionType === 0 : true
    readonly property bool isRunning: pomodoroManager ? pomodoroManager.isRunning : false
    readonly property bool isPaused: pomodoroManager ? pomodoroManager.isPaused : false

    readonly property bool breathingEnabled: settings ? settings.pomodoroBreathingEnabled : true
    readonly property real breathingSpeed: settings ? settings.pomodoroBreathingSpeed : 1.0
    readonly property real breathingIntensity: settings ? settings.pomodoroBreathingIntensity : 0.7

    property real breathFactor: 0.0

    // Fixed control dimensions - small, compact, consistent, never scales with widget size
    readonly property real buttonSize: 36
    readonly property real buttonRadius: 8
    readonly property real spacing: 8
    readonly property real padding: 10

    // Aspect-ratio threshold: landscape (width >= height) vs portrait (height > width)
    readonly property bool isLandscape: width >= height

    // Minimal overlay state: independent transparent background & translucent digits when idle
    readonly property bool minimalOverlayEnabled: (settings && settings.pomodoroMinimalOverlay) ? true : false

    // Hover & Inactivity countdown management
    property bool revealActive: false

    readonly property bool pointerInside: rootHoverHandler.hovered || fullPointerArea.containsMouse
    readonly property bool fullInterfaceVisible: !minimalOverlayEnabled || pointerInside || revealActive || (layoutController && layoutController.editing)
    readonly property bool isMinimalActive: minimalOverlayEnabled && !fullInterfaceVisible

    readonly property int cooldownMs: (settings && settings.inactivityTimeoutSeconds > 0)
        ? (settings.inactivityTimeoutSeconds * 1000)
        : 5000

    function triggerInteraction() {
        revealActive = true;
        cooldownTimer.restart();
        if (appController) {
            appController.reportActivity();
        }
    }

    onPointerInsideChanged: {
        if (pointerInside) {
            triggerInteraction();
        } else {
            cooldownTimer.restart();
        }
    }

    Timer {
        id: cooldownTimer
        interval: root.cooldownMs
        repeat: false
        onTriggered: {
            if (!root.pointerInside) {
                root.revealActive = false;
            } else {
                cooldownTimer.restart();
            }
        }
    }

    // Gentle breathing animation during active focus phase
    SequentialAnimation {
        id: breathAnim
        running: root.isFocus && root.isRunning && root.breathingEnabled
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "breathFactor"
            from: 0.0
            to: 1.0
            duration: Math.max(1200, Math.round(2800 / Math.max(0.2, root.breathingSpeed)))
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            target: root
            property: "breathFactor"
            from: 1.0
            to: 0.0
            duration: Math.max(1200, Math.round(2800 / Math.max(0.2, root.breathingSpeed)))
            easing.type: Easing.InOutSine
        }
    }

    onIsRunningChanged: {
        if (!isRunning) {
            breathFactor = 0.0;
        }
    }

    readonly property real effectiveBreath: breathingEnabled ? (breathFactor * breathingIntensity) : 0.0

    // --- PARENT-LEVEL HOVER & ACTIVITY TRACKING ---
    HoverHandler {
        id: rootHoverHandler
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        onHoveredChanged: {
            if (hovered) {
                root.triggerInteraction();
            } else {
                cooldownTimer.restart();
            }
        }
    }

    MouseArea {
        id: fullPointerArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        z: -1
        onPositionChanged: root.triggerInteraction()
        onEntered: root.triggerInteraction()
        onExited: cooldownTimer.restart()
    }

    // Right-click context handler for presets
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: {
            root.triggerInteraction();
            presetMenu.open();
        }
    }

    // --- LAYER 1: FROSTED BACKGROUND & BORDER CONTAINER ---
    Rectangle {
        id: bgPanel
        anchors.fill: parent
        radius: Math.min(14, Math.floor(Math.min(root.width, root.height) / 2))
        color: {
            var baseOpacity = 0.85;
            if (contrastManager.isDark) {
                if (isFocus) {
                    var g = 0.14 + 0.09 * effectiveBreath;
                    var r = 0.07 + 0.03 * effectiveBreath;
                    var b = 0.09 + 0.03 * effectiveBreath;
                    return Qt.rgba(r, g, b, baseOpacity);
                } else {
                    return Qt.rgba(0.07, 0.12, 0.22, baseOpacity);
                }
            } else {
                if (isFocus) {
                    return Qt.rgba(0.91, 0.97, 0.93, baseOpacity);
                } else {
                    return Qt.rgba(0.91, 0.95, 0.99, baseOpacity);
                }
            }
        }
        border.color: {
            if (isFocus) {
                return isRunning
                    ? (contrastManager.isDark ? Qt.rgba(0.55, 0.88, 0.65, 0.45 + 0.30 * effectiveBreath) : "#16a34a")
                    : (contrastManager.isDark ? Qt.rgba(0.45, 0.75, 0.55, 0.25) : Qt.rgba(0, 0, 0, 0.12));
            } else {
                return isRunning
                    ? (contrastManager.isDark ? Qt.rgba(0.50, 0.75, 0.98, 0.50) : "#2563eb")
                    : (contrastManager.isDark ? Qt.rgba(0.40, 0.65, 0.90, 0.25) : Qt.rgba(0, 0, 0, 0.12));
            }
        }
        border.width: isRunning ? 1.5 : 1
        clip: true

        // Normal widget opacity controls the background surface; in minimal mode it is completely hidden
        opacity: root.isMinimalActive ? 0.0 : ((settings && settings.pomodoroOpacity !== undefined) ? settings.pomodoroOpacity : 1.0)
        visible: opacity > 0.001

        Behavior on opacity {
            NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
        }

        FrostedBackground {
            targetItem: bgPanel
            radius: bgPanel.radius
            visible: bgPanel.opacity > 0.01
        }

        // Subtle bottom progress bar indicator (occupies 0 layout space)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 2
            color: contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
            visible: parent.height >= 40

            Rectangle {
                width: parent.width * (pomodoroManager ? pomodoroManager.progress : 0.0)
                height: parent.height
                color: root.isFocus
                    ? (contrastManager.isDark ? "#a6e3a1" : "#16a34a")
                    : (contrastManager.isDark ? "#89b4fa" : "#2563eb")

                Behavior on width {
                    NumberAnimation { duration: 150 }
                }
            }
        }
    }

    // --- MAIN CONTENT LAYOUT ---
    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: root.spacing

        // --- LAYER 2: EXPANDING TIMER DISPLAY (Consumes all remaining space) ---
        Item {
            id: timerArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitWidth: 0
            implicitHeight: 0
            clip: true

            Text {
                id: timerText
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: pomodoroManager ? pomodoroManager.formattedTime : "25:00"
                font.weight: Font.Bold
                font.family: (settings && settings.fontFamily) ? settings.fontFamily : "monospace"
                font.pixelSize: {
                    if (timerArea.width <= 0 || timerArea.height <= 0) return 12;
                    var maxByWidth = timerArea.width / 2.95;
                    var maxByHeight = timerArea.height * 0.90;
                    return Math.max(10, Math.floor(Math.min(maxByWidth, maxByHeight)));
                }
                fontSizeMode: Text.Fit
                minimumPixelSize: 8
                color: contrastManager.primaryTextColor

                // Minimal mode uses 0.45 opacity; full interface restores full 1.0 opacity
                opacity: root.isMinimalActive ? 0.45 : 1.0
                Behavior on opacity {
                    NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
                }
            }

            // Click timer to choose presets
            TapHandler {
                id: timerTap
                onTapped: {
                    root.triggerInteraction();
                    presetMenu.open();
                }
            }

            HoverHandler {
                id: timerHover
            }

            ToolTip.text: "Preset: " + (pomodoroManager ? pomodoroManager.currentPresetName : "Classic") + " (" + (pomodoroManager ? pomodoroManager.sessionTypeName : "Focus") + ") • Click to change"
            ToolTip.visible: timerHover.hovered && !root.isMinimalActive
        }

        // --- LAYER 3: FIXED-SIZE CONTROLS (Visually Independent Button Layer) ---
        GridLayout {
            id: controlsGrid
            columns: root.isLandscape ? 3 : 1
            rows: root.isLandscape ? 1 : 3
            columnSpacing: root.spacing
            rowSpacing: root.spacing
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.isLandscape ? (root.buttonSize * 3 + root.spacing * 2) : root.buttonSize
            Layout.preferredHeight: root.isLandscape ? root.buttonSize : (root.buttonSize * 3 + root.spacing * 2)

            // Buttons render at 1.0 opacity whenever full interface is visible, disappear entirely in minimal mode
            // Independent of the widget's background opacity slider
            opacity: root.isMinimalActive ? 0.0 : 1.0
            visible: opacity > 0.001
            Behavior on opacity {
                NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
            }

            // Button 1: Reset
            Button {
                id: resetBtn
                Layout.preferredWidth: root.buttonSize
                Layout.preferredHeight: root.buttonSize
                Layout.alignment: Qt.AlignCenter
                focusPolicy: Qt.NoFocus
                ToolTip.text: "Reset session"
                ToolTip.visible: hovered && !root.isMinimalActive
                onClicked: {
                    root.triggerInteraction();
                    if (pomodoroManager) pomodoroManager.reset();
                }

                background: Rectangle {
                    radius: root.buttonRadius
                    color: resetBtn.down
                        ? (contrastManager.isDark ? Qt.rgba(0.08, 0.09, 0.13, 0.95) : Qt.rgba(0.85, 0.86, 0.90, 0.95))
                        : (resetBtn.hovered
                            ? (contrastManager.isDark ? Qt.rgba(0.22, 0.24, 0.32, 0.90) : Qt.rgba(0.98, 0.98, 1.0, 0.95))
                            : (contrastManager.isDark ? Qt.rgba(0.12, 0.13, 0.18, 0.75) : Qt.rgba(0.92, 0.93, 0.96, 0.85)))
                    border.color: resetBtn.hovered
                        ? (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(0, 0, 0, 0.22))
                        : (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.12))
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }
                }

                contentItem: Item {
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: "qrc:/icons/lucide/rotate-ccw.svg"
                        isMask: true
                        implicitWidth: 16
                        implicitHeight: 16
                        width: 16
                        height: 16
                        color: resetBtn.down ? contrastManager.primaryTextColor : (resetBtn.hovered ? "#ffffff" : contrastManager.secondaryTextColor)
                    }
                }
            }

            // Button 2: Play / Pause
            Button {
                id: playPauseBtn
                Layout.preferredWidth: root.buttonSize
                Layout.preferredHeight: root.buttonSize
                Layout.alignment: Qt.AlignCenter
                focusPolicy: Qt.NoFocus
                ToolTip.text: root.isRunning ? "Pause timer" : "Start timer"
                ToolTip.visible: hovered && !root.isMinimalActive
                onClicked: {
                    root.triggerInteraction();
                    if (pomodoroManager) pomodoroManager.togglePlayPause();
                }

                background: Rectangle {
                    radius: root.buttonRadius
                    color: playPauseBtn.down
                        ? (contrastManager.isDark ? Qt.rgba(0.08, 0.09, 0.13, 0.95) : Qt.rgba(0.85, 0.86, 0.90, 0.95))
                        : (playPauseBtn.hovered
                            ? (contrastManager.isDark ? Qt.rgba(0.22, 0.24, 0.32, 0.90) : Qt.rgba(0.98, 0.98, 1.0, 0.95))
                            : (contrastManager.isDark ? Qt.rgba(0.12, 0.13, 0.18, 0.75) : Qt.rgba(0.92, 0.93, 0.96, 0.85)))
                    border.color: playPauseBtn.hovered
                        ? (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(0, 0, 0, 0.22))
                        : (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.12))
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }
                }

                contentItem: Item {
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: root.isRunning ? "qrc:/icons/lucide/pause.svg" : "qrc:/icons/lucide/play.svg"
                        isMask: true
                        implicitWidth: 16
                        implicitHeight: 16
                        width: 16
                        height: 16
                        color: playPauseBtn.down
                            ? contrastManager.accentColor
                            : (playPauseBtn.hovered ? "#ffffff" : (root.isRunning ? (root.isFocus ? (contrastManager.isDark ? "#a6e3a1" : "#16a34a") : (contrastManager.isDark ? "#89b4fa" : "#2563eb")) : contrastManager.primaryTextColor))
                    }
                }
            }

            // Button 3: Skip
            Button {
                id: skipBtn
                Layout.preferredWidth: root.buttonSize
                Layout.preferredHeight: root.buttonSize
                Layout.alignment: Qt.AlignCenter
                focusPolicy: Qt.NoFocus
                ToolTip.text: "Skip to next phase"
                ToolTip.visible: hovered && !root.isMinimalActive
                onClicked: {
                    root.triggerInteraction();
                    if (pomodoroManager) pomodoroManager.skip();
                }

                background: Rectangle {
                    radius: root.buttonRadius
                    color: skipBtn.down
                        ? (contrastManager.isDark ? Qt.rgba(0.08, 0.09, 0.13, 0.95) : Qt.rgba(0.85, 0.86, 0.90, 0.95))
                        : (skipBtn.hovered
                            ? (contrastManager.isDark ? Qt.rgba(0.22, 0.24, 0.32, 0.90) : Qt.rgba(0.98, 0.98, 1.0, 0.95))
                            : (contrastManager.isDark ? Qt.rgba(0.12, 0.13, 0.18, 0.75) : Qt.rgba(0.92, 0.93, 0.96, 0.85)))
                    border.color: skipBtn.hovered
                        ? (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(0, 0, 0, 0.22))
                        : (contrastManager.isDark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.12))
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }
                }

                contentItem: Item {
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        source: "qrc:/icons/lucide/skip-forward.svg"
                        isMask: true
                        implicitWidth: 16
                        implicitHeight: 16
                        width: 16
                        height: 16
                        color: skipBtn.down ? contrastManager.primaryTextColor : (skipBtn.hovered ? "#ffffff" : contrastManager.secondaryTextColor)
                    }
                }
            }
        }
    }

    // --- PRESETS POPUP MENU ---
    Menu {
        id: presetMenu
        title: "Timer Presets"

        Repeater {
            model: pomodoroManager ? pomodoroManager.presets : []
            MenuItem {
                text: modelData.name + " (" + modelData.focusDurationMinutes + "m / " + modelData.breakDurationMinutes + "m)"
                font.pixelSize: 11
                checked: pomodoroManager && pomodoroManager.activePresetIndex === index
                checkable: true
                onTriggered: {
                    root.triggerInteraction();
                    if (pomodoroManager) {
                        pomodoroManager.selectPreset(index);
                    }
                }
            }
        }
    }
}
