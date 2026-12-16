import Foundation
import Observation

/// One owner per open page. Only one snapshot can be in flight.
@MainActor @Observable
final class Autosave {
    enum State { case saved, pending, saving, failed }
    private(set) var state = State.saved
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var committed = 0
    @ObservationIgnored private var revision: Int
    @ObservationIgnored private var pending: Task<Void, Never>?
    @ObservationIgnored private var deadline: Task<Void, Never>?
    @ObservationIgnored private var writing: Task<Bool, Never>?
    private let snapshot: () -> Data
    private let persist: (Int, Data) async throws -> Void
    private let delay: Duration
    private let limit: Duration

    init(revision: Int, delay: Duration = .milliseconds(450), limit: Duration = .seconds(3),
         snapshot: @escaping () -> Data,
         persist: @escaping (Int, Data) async throws -> Void) {
        self.revision = revision
        self.delay = delay
        self.limit = limit
        self.snapshot = snapshot
        self.persist = persist
    }

    func changed() {
        generation += 1
        if state != .failed { state = .pending }
        pending?.cancel()
        pending = schedule(delay)
        if deadline == nil { deadline = schedule(limit) }
    }

    private func schedule(_ duration: Duration) -> Task<Void, Never> {
        Task { [weak self] in
            do { try await Task.sleep(for: duration) } catch { return }
            _ = await self?.flush()
        }
    }

    func flush() async -> Bool {
        while generation != committed {
            if let writing {
                guard await writing.value else { return false }
                continue
            }
            pending?.cancel()
            deadline?.cancel()
            pending = nil
            deadline = nil
            let target = generation
            let bytes = snapshot()
            if state != .failed { state = .saving }
            let task = Task { @MainActor in
                defer { self.writing = nil }
                do {
                    try await self.persist(self.revision, bytes)
                    self.revision += 1
                    self.committed = target
                    self.state = self.generation == target ? .saved : .pending
                    return true
                } catch {
                    self.state = .failed
                    return false
                }
            }
            writing = task
            guard await task.value else { return false }
        }
        return true
    }
}
