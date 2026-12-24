import ISO_8825
import Testing

private protocol Job {
    associatedtype Failure

    func run() -> Failure
}

extension Int: Job {
    fileprivate func run() -> String { "mine" }
}

extension Bool: Job {
    fileprivate func run() -> String { "mine" }
}

extension ArraySlice<UInt8>: Job {
    fileprivate func run() -> String { "mine" }
}

@Suite
struct `ISO.8825.1.DER.Parseable Tests` {
    @Test
    func `the name Failure on standard types stays free for a user's own protocol`() {
        #expect(Int.Failure.self == String.self)
        #expect(Bool.Failure.self == String.self)
        #expect(ArraySlice<UInt8>.Failure.self == String.self)
        #expect([5.run(), true.run(), ([1] as ArraySlice<UInt8>).run()] == ["mine", "mine", "mine"])
    }
}
