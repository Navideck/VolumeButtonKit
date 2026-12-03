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
