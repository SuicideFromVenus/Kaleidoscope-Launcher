.pragma library

// Scroll the nearest Flickable / GridView / ListView so `item` is fully in
// view. Called when an item gains keyboard focus.
function ensureVisible(item) {
    var p = item.parent
    while (p) {
        if (p.contentItem !== undefined && p.contentY !== undefined) {
            var pos = item.mapToItem(p.contentItem, 0, 0)
            if (pos.y < p.contentY)
                p.contentY = pos.y
            else if (pos.y + item.height > p.contentY + p.height)
                p.contentY = pos.y + item.height - p.height
            return
        }
        p = p.parent
    }
}

// Is `item` inside `ancestor`?
function isInside(item, ancestor) {
    for (var p = item; p; p = p.parent)
        if (p === ancestor) return true
    return false
}
