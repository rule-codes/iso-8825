public import ISO_8824

extension ISO.`8825`.`1`.DER {
    public struct Serializer: Sendable {
        @usableFromInline
        var _serializedBytes: [UInt8]

        @inlinable
        public init() {

            self._serializedBytes = []
        }
    }
}

extension ISO.`8825`.`1`.DER.Serializer {
    @inlinable
    public var serializedBytes: [UInt8] {
        self._serializedBytes
    }

    @inlinable
    public mutating func appendPrimitiveNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        _ contentWriter: (inout [UInt8]) throws(E) -> Void
    ) throws(E) {
        try self._appendNode(identifier: identifier, constructed: false) {
            (serializer: inout Self) throws(E) in
            try contentWriter(&serializer._serializedBytes)
        }
    }

    @inlinable
    public mutating func appendConstructedNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        _ contentWriter: (inout Self) throws(E) -> Void
    ) throws(E) {
        try self._appendNode(identifier: identifier, constructed: true, contentWriter)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T
    ) throws(T.ASN1Failure) {
        try node.serialize(into: &self)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T,
        explicitlyTaggedWithTagNumber tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class
    ) throws(T.ASN1Failure) {
        let identifier = ISO.`8824`.`1`.Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
        return try self.serialize(node, explicitlyTaggedWithIdentifier: identifier)
    }

    @inlinable
    public mutating func serialize<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T,
        explicitlyTaggedWithIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(T.ASN1Failure) {
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(T.ASN1Failure) in
            try coder.serialize(node)
        }
    }

    @inlinable
    public mutating func serializeOptionalImplicitlyTagged<T: ISO.`8825`.`1`.DER.Serializable>(
        _ node: T?
    ) throws(T.ASN1Failure) {
        if let node {
            try self.serialize(node)
        }
    }

    @inlinable
    public mutating func serializeOptionalImplicitlyTagged<T: ISO.`8825`.`1`.DER.ImplicitlyTaggable>(
        _ node: T?,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(T.ASN1Failure) {
        if let node {
            try node.serialize(into: &self, withIdentifier: identifier)
        }
    }

    @inlinable
    public mutating func serialize<E: Swift.Error>(
        explicitlyTaggedWithTagNumber tagNumber: UInt,
        tagClass: ISO.`8824`.`1`.Identifier.Class,
        _ block: (inout Self) throws(E) -> Void
    ) throws(E) {
        let identifier = ISO.`8824`.`1`.Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(E) in
            try block(&coder)
        }
    }

    @inlinable
    public mutating func serializeSequenceOf<Elements: Swift.Sequence>(
        _ elements: Elements,
        identifier: ISO.`8824`.`1`.Identifier = .sequence
    ) throws(Elements.Element.ASN1Failure) where Elements.Element: ISO.`8825`.`1`.DER.Serializable {
        try self.appendConstructedNode(identifier: identifier) {
            (coder: inout Self) throws(Elements.Element.ASN1Failure) in
            for element in elements {
                try coder.serialize(element)
            }
        }
    }

    @inlinable
    public mutating func serializeSetOf<Elements: Swift.Sequence>(
        _ elements: Elements,
        identifier: ISO.`8824`.`1`.Identifier = .set
    ) throws(Elements.Element.ASN1Failure) where Elements.Element: ISO.`8825`.`1`.DER.Serializable {

        var intermediateSerializer = ISO.`8825`.`1`.DER.Serializer()
        let serializedRanges = try elements.map {
            (element: Elements.Element) throws(Elements.Element.ASN1Failure) -> Range<Int> in
            let startIndex = intermediateSerializer.serializedBytes.endIndex
            try intermediateSerializer.serialize(element)
            let endIndex = intermediateSerializer.serializedBytes.endIndex

            return startIndex..<endIndex
        }

        let serializedBytes = intermediateSerializer.serializedBytes

        let sortedRanges = serializedRanges.sorted { lhs, rhs in
            asn1SetElementLessThan(serializedBytes[lhs], serializedBytes[rhs])
        }

        self.appendConstructedNode(identifier: identifier) { serializer in
            for range in sortedRanges {
                serializer.serializeRawBytes(serializedBytes[range])
            }
        }
    }

    @inlinable
    public mutating func serialize(_ node: ISO.`8825`.`1`.Node) {
        let identifier = node.identifier
        let constructed: Bool

        constructed =
            if case .constructed = node.content {
                true
            } else {
                false
            }

        self._appendNode(identifier: identifier, constructed: constructed) { coder in
            switch node.content {
            case .constructed(let nodes):
                for node in nodes {
                    coder.serialize(node)
                }

            case .primitive(let baseData):
                coder.serializeRawBytes(baseData)
            }
        }
    }

    @inlinable
    public mutating func serializeRawBytes<Bytes: Swift.Sequence>(_ bytes: Bytes)
    where Bytes.Element == UInt8 {
        self._serializedBytes.append(contentsOf: bytes)
    }

    @inlinable
    package mutating func _appendNode<E: Swift.Error>(
        identifier: ISO.`8824`.`1`.Identifier,
        constructed: Bool,
        _ contentWriter: (inout Self) throws(E) -> Void
    ) throws(E) {

        self._serializedBytes.writeIdentifier(identifier, constructed: constructed)

        self._serializedBytes.append(0)

        let originalEndIndex = self._serializedBytes.endIndex
        let lengthIndex = self._serializedBytes.index(before: originalEndIndex)

        try contentWriter(&self)

        let contentLength = self._serializedBytes.distance(
            from: originalEndIndex,
            to: self._serializedBytes.endIndex
        )
        let lengthBytesNeeded = contentLength._bytesNeededToEncode
        if lengthBytesNeeded == 1 {

            assert(contentLength <= 0x7F)
            self._serializedBytes[lengthIndex] = UInt8(contentLength)
            return
        }

        self._serializedBytes._moveRange(
            offset: lengthBytesNeeded - 1,
            range: originalEndIndex..<self._serializedBytes.endIndex
        )

        self._serializedBytes[lengthIndex] = 0x80 | UInt8(lengthBytesNeeded - 1)

        let lengthBytes = ISO.`8824`.`1`.Integer.Bytes(UInt(contentLength))
        assert(lengthBytes.count == lengthBytesNeeded - 1)
        let lengthStart = self._serializedBytes.index(after: lengthIndex)
        let lengthEnd = self._serializedBytes.index(lengthStart, offsetBy: lengthBytes.count)
        self._serializedBytes.replaceSubrange(lengthStart..<lengthEnd, with: lengthBytes)
    }
}

extension ISO.`8825`.`1`.DER.Serializer: Swift.Equatable {}
extension ISO.`8825`.`1`.DER.Serializer: Swift.Hashable {}
