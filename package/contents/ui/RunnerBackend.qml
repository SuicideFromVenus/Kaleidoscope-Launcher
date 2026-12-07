import QtQuick
import org.kaleidoscope.audio

// Thin wrapper so Shell.qml can load the KRunner search through a Loader and
// survive the helper plugin being absent.
Item {
    id: b
    property string query: ""
    readonly property bool available: src.available
    readonly property bool busy: src.busy
    readonly property var results: src.results
    signal updated()
    signal resultsArrived()

    function run(i) { return src.run(i) }
    function clear() { query = ""; src.clear() }
    onQueryChanged: src.query = query

    RunnerSource {
        id: src
        onResultsChanged: { b.updated(); b.resultsArrived() }
        onBusyChanged: b.updated()
    }
}
