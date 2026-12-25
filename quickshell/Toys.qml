pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Little terminal programs for the launcher, scripts/toy starts them in the colors of the theme.
Singleton {
    id: root
    property string installed: ""
    readonly property var list: [
        { id: "matrix", name: "Matrix rain", words: "cmatrix green code", icon: "󰘨" },
        { id: "bonsai", name: "Bonsai tree", words: "cbonsai plant baum", icon: "󰌪" },
        { id: "aquarium", name: "Aquarium", words: "asciiquarium fish sea fische", icon: "󰈺" },
        { id: "bars", name: "Music bars", words: "cava visualizer equalizer spectrum musik", icon: "󰺢" },
        { id: "pipes", name: "Pipes", words: "pipes.sh rohre", icon: "󰟥" },
        { id: "train", name: "Steam train", words: "sl locomotive zug", icon: "󰔬" },
        { id: "clock", name: "Terminal clock", words: "tty-clock time uhr", icon: "󰥔" }
    ].filter(t => installed.split("\n").includes(t.id))

    // asked when the launcher opens, so a new one is there right away
    function refresh() { asker.running = true; }
    function start(toy) { UI.run([...(Config.s.terminal || "foot").split(/\s+/), "-e", Config.scripts + "toy", "run", toy.id]); }

    Process {
        id: asker
        command: [Config.scripts + "toy", "list"]
        stdout: StdioCollector { onStreamFinished: root.installed = text }
    }
}
