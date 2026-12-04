import QtQuick
import org.kaleidoscope.audio

// Runs a program with an argument list (never through a shell) and hands the
// result to a callback: exec("wpctl", ["get-volume", "..."], (code, out, err) => ...)
// code is the exit code; -1 = crashed or timed out; -2 = program not installed.
Item {
    id: cmd

    property var pending: ({})

    CommandRunner {
        id: runner
        onFinished: (id, exitCode, out, err) => {
            var cb = cmd.pending[id]
            if (cb) {
                delete cmd.pending[id]
                cb(exitCode, out, err)
            }
        }
    }

    function exec(program, args, callback, timeoutMs) {
        var id = runner.run(program, args || [], timeoutMs || 8000)
        if (callback) pending[id] = callback
        return id
    }

    // Start something that keeps running on its own (a settings window...).
    function detach(program, args) {
        return runner.startDetached(program, args || [])
    }
}
