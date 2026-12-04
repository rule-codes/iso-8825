public import ISO_8824

extension ISO.`8825`.BER {

    public protocol ImplicitlyTaggable: ISO.`8825`.BER.Parseable, ISO.`8825`.BER.Serializable, ISO.`8825`
            .DER.ImplicitlyTaggable
    {

        static var defaultIdentifier: ISO.`8824`.Identifier { get }

        init(
            berEncoded: ISO.`8825`.Node,
            withIdentifier identifier: ISO.`8824`.Identifier
        ) throws(ISO.`8824`.Error)
    }
}

extension ISO.`8825`.BER.ImplicitlyTaggable {

    @inlinable
    public init(
        berEncoded sequenceNodeIterator: inout ISO.`8825`.Node.Collection.Iterator,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        guard let node = sequenceNodeIterator.next() else {
            throw ISO.`8824`.Error.invalidASN1Object(
                reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"
            )
        }

        try self.init(berEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    public init(
        berEncoded: [UInt8],
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        try self.init(berEncoded: ISO.`8825`.BER.parse(berEncoded), withIdentifier: identifier)
    }

    @inlinable
    public init(
        berEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ISO.`8824`.Identifier = Self.defaultIdentifier
    ) throws(ISO.`8824`.Error) {
        try self.init(berEncoded: ISO.`8825`.BER.parse(berEncoded), withIdentifier: identifier)
    }

    @inlinable
    public init(berEncoded: ISO.`8825`.Node) throws(ISO.`8824`.Error) {
        try self.init(berEncoded: berEncoded, withIdentifier: Self.defaultIdentifier)
    }
}
