import qs.modules.common
import qs.modules.common.widgets
import qs
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris

Item {
    id: root

    property bool allowedByBar: true
    readonly property MprisPlayer zunoPlayer: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++) {
            if (players[i].dbusName === "org.mpris.MediaPlayer2.zuno")
                return players[i];
        }
        return null;
    }

    visible: allowedByBar && zunoPlayer !== null
    Layout.fillHeight: true
    implicitWidth: visible ? content.implicitWidth + 4 : 0
    implicitHeight: Appearance.sizes.barHeight
    Layout.maximumWidth: 132

    RowLayout {
        id: content
        anchors.fill: parent
        spacing: 2

        IconImage {
            source: "image://icon/zuno"
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 16
            implicitHeight: 16
        }

        RippleButton {
            implicitWidth: 20
            implicitHeight: 20
            enabled: root.zunoPlayer?.canGoPrevious ?? false
            onClicked: root.zunoPlayer.previous()
            contentItem: MaterialSymbol {
                text: "skip_previous"
                iconSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnLayer1
            }
        }

        RippleButton {
            implicitWidth: 20
            implicitHeight: 20
            enabled: root.zunoPlayer?.canTogglePlaying ?? false
            onClicked: root.zunoPlayer.togglePlaying()
            contentItem: MaterialSymbol {
                text: root.zunoPlayer?.isPlaying ? "pause" : "play_arrow"
                iconSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnLayer1
            }
        }

        RippleButton {
            implicitWidth: 20
            implicitHeight: 20
            enabled: root.zunoPlayer?.canGoNext ?? false
            onClicked: root.zunoPlayer.next()
            contentItem: MaterialSymbol {
                text: "skip_next"
                iconSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnLayer1
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.maximumWidth: 64
            visible: false
            elide: Text.ElideRight
            color: Appearance.colors.colOnLayer1
            text: {
                const title = root.zunoPlayer?.trackTitle ?? "";
                const artist = root.zunoPlayer?.trackArtist ?? "";
                return title + (artist.length > 0 ? " • " + artist : "");
            }
        }
    }
}
