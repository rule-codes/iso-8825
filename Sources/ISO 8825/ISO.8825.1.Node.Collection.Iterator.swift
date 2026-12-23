public import ISO_8824

extension ISO.`8825`.`1`.Node.Collection {
    public struct Iterator: Sendable {
        @usableFromInline
        var _nodes: ArraySlice<ISO.`8825`.`1`.TLV>

        @usableFromInline
        var _depth: Int

        @inlinable

        init(nodes: ArraySlice<ISO.`8825`.`1`.TLV>, depth: Int) {
            self._nodes = nodes
            self._depth = depth
        }
    }
}

extension ISO.`8825`.`1`.Node.Collection.Iterator: IteratorProtocol {
    @inlinable
    public mutating func next() -> ISO.`8825`.`1`.Node? {
        guard let nextNode = self._nodes.popFirst() else {
            return nil
        }

        assert(nextNode.depth == self._depth + 1)
        guard nextNode.isConstructed else {
            return ISO.`8825`.`1`.Node(
                identifier: nextNode.identifier,
                content: .primitive(nextNode.dataBytes),
                encodedBytes: nextNode.encodedBytes
            )
        }

        let nodeCollection = self._nodes.prefix { $0.depth > nextNode.depth }
        self._nodes = self._nodes.dropFirst(nodeCollection.count)
        return ISO.`8825`.`1`.Node(
            identifier: nextNode.identifier,
            content: .constructed(.init(nodes: nodeCollection, depth: nextNode.depth)),
            encodedBytes: nextNode.encodedBytes
        )
    }
}

extension ISO.`8825`.`1`.Node.Collection.Iterator: Swift.Equatable {}
extension ISO.`8825`.`1`.Node.Collection.Iterator: Swift.Hashable {}
