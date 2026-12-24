public import ISO_8824

extension ISO.`8825`.`1` {
    public struct Members<T: ISO.`8825`.`1`.DER.Parseable> {
        @usableFromInline
        var wrapped: Wrapped

        @inlinable
        package init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }
    }
}

extension ISO.`8825`.`1`.Members {
    @usableFromInline
    package typealias Wrapped = LazyMapSequence<
        LazySequence<(ISO.`8825`.`1`.Node.Collection)>.Elements, Result<T, T.ASN1Failure>
    >
}

extension ISO.`8825`.`1`.Members: Swift.Sequence {
    public typealias Element = Result<T, T.ASN1Failure>

    @inlinable
    public func makeIterator() -> Iterator {
        .init(wrapped.makeIterator())
    }
}

@available(*, unavailable)
extension ISO.`8825`.`1`.Members: Sendable {}
