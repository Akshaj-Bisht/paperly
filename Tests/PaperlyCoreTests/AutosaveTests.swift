import Foundation
import Testing
@testable import PaperlyCore

@Test @MainActor func overlappingFlushesCaptureLatestEdit() async {
    var ink = Data([1])
    var writes: [Data] = []
    var revisions: [Int] = []
    var resume: CheckedContinuation<Void, Never>?
    let saver = Autosave(revision: 5, snapshot: { ink }) { revision, bytes in
        writes.append(bytes)
        revisions.append(revision)
        if revision == 5 { await withCheckedContinuation { resume = $0 } }
    }
    saver.changed()
    let first = Task { await saver.flush() }
    while resume == nil { await Task.yield() }
    ink = Data([2])
    saver.changed()
    let second = Task { await saver.flush() }
    resume?.resume()
    #expect(await first.value)
    #expect(await second.value)
    #expect(writes == [Data([1]), Data([2])])
    #expect(revisions == [5, 6])
    #expect(saver.state == .saved)
}

@Test @MainActor func failureIsDirtyUntilRetry() async {
    var attempts = 0
    let saver = Autosave(revision: 1, snapshot: { Data([1]) }) { revision, _ in
        #expect(revision == 1)
        attempts += 1
        if attempts == 1 { throw CocoaError(.fileWriteNoPermission) }
    }
    saver.changed()
    #expect(await saver.flush() == false)
    #expect(saver.state == .failed)
    #expect(await saver.flush())
    #expect(saver.state == .saved)
    #expect(attempts == 2)
}

@Test @MainActor func debounceAndMaximumDelay() async throws {
    for (delay, limit) in [(20, 5000), (5000, 20)] {
        var count = 0
        let saver = Autosave(revision: 0, delay: .milliseconds(delay), limit: .milliseconds(limit),
                             snapshot: { Data([1]) }) { _, _ in count += 1 }
        for _ in 0..<20 { saver.changed() }
        #expect(count == 0)
        for _ in 0..<100 where count == 0 { try await Task.sleep(for: .milliseconds(10)) }
        #expect(count == 1)
        #expect(saver.state == .saved)
    }
}
