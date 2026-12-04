public import ISO_8824

extension ISO.`8825`.DER {

    public protocol ImplicitlyTaggable: ISO.`8825`.DER.Parseable, ISO.`8825`.DER.Serializable {

        static var defaultIdentifier: ISO.`8824`.Identifier { get }

        init(
            derEncoded: ISO.`8825`.Node,
            withIdentifier identifier: ISO.`8824`.Identifier
        ) throws(ISO.`8824`.Error)

        func serialize(
            into coder: inout ISO.`8825`.DER.Serializer,
            withIdentifier identifier: ISO.`8824`.Identifier
        ) throws(ISO.`8824`.Error)
    }
}

extension ISO.`8825`.DER.ImplicitlyTaggable {

    @inlinable
    public init(
        derEncoded sequenceNodeIterator: inout ISO.`8825`.Node.Collection.Iterator,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        guard let node = sequenceNodeIterator.next() else {
            throw ISO.`8824`.Error.invalidASN1Object(
                reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"
            )
        }

        try self.init(derEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    public init(
        derEncoded: [UInt8],
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: ISO.`8825`.DER.parse(derEncoded), withIdentifier: identifier)
    }

    @inlinable
    public init(
        derEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: ISO.`8825`.DER.parse(derEncoded), withIdentifier: identifier)
    }

    @inlinable
    public init(derEncoded: ISO.`8825`.Node) throws(ISO.`8824`.Error) {
        try self.init(derEncoded: derEncoded, withIdentifier: Self.defaultIdentifier)
    }

    @inlinable
    public func serialize(into coder: inout ISO.`8825`.DER.Serializer) throws(ISO.`8824`.Error) {
        try self.serialize(into: &coder, withIdentifier: Self.defaultIdentifier)
    }
}
