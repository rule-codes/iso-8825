public import ISO_8824

extension ISO.`8825`.Members {
    public struct Iterator {
        @usableFromInline
        var wrapped: Wrapped.Iterator

        @inlinable
        package init(_ wrapped: Wrapped.Iterator) {
            self.wrapped = wrapped
        }
    }
}

extension ISO.`8825`.Members.Iterator: IteratorProtocol {
    @inlinable
    public mutating func next() -> Result<T, ISO.`8824`.Error>? {
        wrapped.next()
    }
}

@available(*, unavailable)
extension ISO.`8825`.Members.Iterator: Sendable {}
