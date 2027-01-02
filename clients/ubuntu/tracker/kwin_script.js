// Выполняется внутри KWin и сообщает трекеру об активном окне.
let current = null;

function call(method, ...args) {
    callDBus("local.TimeTracker", "/Tracker", "local.TimeTracker", method, ...args);
}

function onCaption() {
    if (current) {
        call("Title", String(current.caption));
    }
}

function onActivated(window) {
    if (current) {
        try {
            current.captionChanged.disconnect(onCaption);
        } catch (e) {
            // окно уже закрыто
        }
    }
    current = window;
    if (window) {
        window.captionChanged.connect(onCaption);
        call("Window", String(window.desktopFileName || window.resourceClass || "unknown"),
             String(window.caption));
    } else {
        call("NoWindow");
    }
}

workspace.windowActivated.connect(onActivated);
onActivated(workspace.activeWindow);
