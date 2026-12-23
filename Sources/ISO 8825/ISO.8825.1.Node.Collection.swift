public import ISO_8824

extension ISO.`8825`.`1`.Node {
    public struct Collection {
        @usableFromInline var _nodes: ArraySlice<ISO.`8825`.`1`.TLV>

        @usableFromInline var _depth: Int

        @inlinable

        init(nodes: ArraySlice<ISO.`8825`.`1`.TLV>, depth: Int) {
            self._nodes = nodes
            self._depth = depth

            precondition(self._nodes.allSatisfy({ $0.depth > depth }))
            if let firstDepth = self._nodes.first?.depth {
                precondition(firstDepth == depth + 1)
            }
        }
    }
}

extension ISO.`8825`.`1`.Node.Collection: Hashable {}

extension ISO.`8825`.`1`.Node.Collection: Sendable {}

extension ISO.`8825`.`1`.Node.Collection: Swift.Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        return Iterator(nodes: self._nodes, depth: self._depth)
    }
}

extension ISO.`8825`.`1`.Node.Collection {
    @inlinable
    package func isOrderedAccordingToSetSemantics() -> Bool {
        var iterator = self.makeIterator()
        guard var previousElement = iterator.next() else {
            return true
        }

        while let nextElement = iterator.next() {
            guard previousElement.identifier._precedesInCanonicalOrder(nextElement.identifier)
            else {
                return false
            }
            previousElement = nextElement
        }

        return true
    }

    @inlinable
    package func isOrderedAccordingToSetOfSemantics() -> Bool {
        var iterator = self.makeIterator()
        guard let first = iterator.next() else {
            return true
        }

        var previousElement = first
        while let nextElement = iterator.next() {
            guard
                asn1SetElementLessThanOrEqual(
                    previousElement.encodedBytes,
                    nextElement.encodedBytes
                )
            else {
                return false
            }
            previousElement = nextElement
        }

        return true
    }
}

@inlinable
package func asn1SetElementLessThan(_ lhs: ArraySlice<UInt8>, _ rhs: ArraySlice<UInt8>) -> Bool {
    for (leftByte, rightByte) in zip(lhs, rhs) {
        if leftByte < rightByte {

            return true
        } else if rightByte < leftByte {

            return false
        }
    }

    let trailing = rhs.dropFirst(lhs.count)
    if trailing.allSatisfy({ $0 == 0 }) {

        return false
    }
    return true
}

@inlinable
package func asn1SetElementLessThanOrEqual(
    _ lhs: ArraySlice<UInt8>,
    _ rhs: ArraySlice<UInt8>
) -> Bool {

    !asn1SetElementLessThan(rhs, lhs)
}
