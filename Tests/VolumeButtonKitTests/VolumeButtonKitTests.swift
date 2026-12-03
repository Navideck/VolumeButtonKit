import Foundation
import Testing
@testable import VolumeButtonKit

@Test func releaseWindowBridgesInitialButtonRepeatDelay() {
    #expect(VolumeButtonListener.releaseInactivityInterval >= 0.7)
}

@Test @MainActor func pausesWhenInactiveDefaultsToTrue() {
    let listener = VolumeButtonListener()
    #expect(listener.pausesWhenInactive == true)
}

@Test @MainActor func pausesAndResumesAcrossInactiveLifecycleWhenEnabled() {
    let listener = VolumeButtonListener()
    listener.showsVolumeUi = true
    listener.volumeButtonPressed = { _ in }
    #expect(listener.listening() == true)

    listener.handleWillResignActive()
    #expect(listener.listening() == false)

    listener.handleDidBecomeActive()
    #expect(listener.listening() == true)
}

@Test @MainActor func manualPauseIsPreservedAcrossInactiveLifecycle() {
    let listener = VolumeButtonListener()
    listener.showsVolumeUi = true
    listener.volumeButtonPressed = { _ in }
    listener.pause()
    #expect(listener.listening() == false)

    listener.handleWillResignActive()
    listener.handleDidBecomeActive()
    #expect(listener.listening() == false)
}

@Test @MainActor func staysListeningWhenPausesWhenInactiveIsFalse() {
    let listener = VolumeButtonListener()
    listener.showsVolumeUi = true
    listener.pausesWhenInactive = false
    listener.volumeButtonPressed = { _ in }
    #expect(listener.listening() == true)

    listener.handleWillResignActive()
    #expect(listener.listening() == true)
}

@Test @MainActor func togglingPausesWhenInactiveWhileInactiveUpdatesListeningState() {
    let listener = VolumeButtonListener()
    listener.showsVolumeUi = true
    listener.volumeButtonPressed = { _ in }
    listener.handleWillResignActive()
    #expect(listener.listening() == false)

    listener.pausesWhenInactive = false
    #expect(listener.listening() == true)

    listener.pausesWhenInactive = true
    #expect(listener.listening() == false)
}

@Test @MainActor func resignActiveFlushesPendingRelease() {
    let listener = VolumeButtonListener()
    listener.showsVolumeUi = true
    var releasedButtons: [VolumeButtonDirection] = []
    listener.volumeButtonReleased = { releasedButtons.append($0) }

    let currentVolume = Float(listener.getVolume())
    let simulatedVolume: Float = currentVolume < 0.5 ? currentVolume + 0.1 : currentVolume - 0.1
    let expectedButton: VolumeButtonDirection = simulatedVolume > currentVolume ? .up : .down
    let notification = Notification(
        name: Notification.Name("SystemVolumeDidChange"),
        userInfo: [
            "Reason": "ExplicitVolumeChange",
            "Volume": simulatedVolume,
        ]
    )

    listener.handleSystemVolumeDidChange(notification)
    #expect(releasedButtons.isEmpty)

    listener.handleWillResignActive()
    #expect(releasedButtons == [expectedButton])
    #expect(listener.listening() == false)
}
