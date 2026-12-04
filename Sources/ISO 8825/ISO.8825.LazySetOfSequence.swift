public import ISO_8824

extension ISO.`8825` {
    public struct LazySetOfSequence<T> {
        @usableFromInline
        var wrapped: Wrapped

        @inlinable
        package init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}

extension ISO.`8825`.LazySetOfSequence {
    @usableFromInline
    package typealias Wrapped = LazyMapSequence<
        LazySequence<(ISO.`8825`.Node.Collection)>.Elements, Result<T, ISO.`8824`.Error>
    >
}

extension ISO.`8825`.LazySetOfSequence: Swift.Sequence {
    public typealias Element = Result<T, ISO.`8824`.Error>

    @inlinable
    public func makeIterator() -> Iterator {
        .init(wrapped.makeIterator())
    }
}

@available(*, unavailable)
extension ISO.`8825`.LazySetOfSequence: Sendable {}
