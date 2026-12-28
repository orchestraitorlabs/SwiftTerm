#if os(macOS)
import AppKit
import Testing
@testable import SwiftTerm

/// A hidden view keeps reading output and draws it once, when it shows again.
@MainActor
struct HiddenViewDisplayTests {
    @Test func outputWaitsWhileHiddenAndIsTakenOnUnhide() {
        let parent = NSView(frame: CGRect(x: 0, y: 0, width: 400, height: 200))
        let view = TerminalView(frame: parent.bounds)
        parent.addSubview(view)
        view.updateDisplay()

        parent.isHidden = true
        view.getTerminal().feed(text: "hello")
        view.pendingDisplay = true
        view.scheduleDisplayFrame()
        #expect(view.pendingDisplay, "The update waits")
        #expect(view.getTerminal().getUpdateRange() != nil, "The changed rows are kept")
        #expect(view.getTerminal().getLine(row: 0)?.translateToString(trimRight: true) == "hello")

        parent.isHidden = false
        #expect(!view.pendingDisplay)
        #expect(view.getTerminal().getUpdateRange() == nil, "Taken once it shows")
    }

    @Test func turningOnChangeNotificationsReleasesAHeldUpdate() {
        let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 400, height: 200))
        view.isHidden = true
        view.getTerminal().feed(text: "hello")
        view.pendingDisplay = true
        view.scheduleDisplayFrame()
        #expect(view.pendingDisplay)
        view.notifyUpdateChanges = true
        #expect(!view.pendingDisplay, "Later output can queue an update again")
    }

    @Test func aDelegateFollowingChangesHearsOfThemWhileHidden() {
        let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 400, height: 200))
        view.notifyUpdateChanges = true
        view.isHidden = true
        view.getTerminal().feed(text: "hello")
        view.pendingDisplay = true
        view.scheduleDisplayFrame()
        #expect(!view.pendingDisplay)
    }
}
#endif
