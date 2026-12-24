public import ISO_8824

extension ISO.`8825`.`1`.BER {

    public protocol ImplicitlyTaggable: ISO.`8825`.`1`.BER.Parseable, ISO.`8825`.`1`.BER.Serializable, ISO.`8825`
            .DER.ImplicitlyTaggable
    {

        static var defaultIdentifier: ISO.`8824`.`1`.Identifier { get }

        init(
            berEncoded: ISO.`8825`.`1`.Node,
            withIdentifier identifier: ISO.`8824`.`1`.Identifier
        ) throws(ASN1Failure)
    }
}

extension ISO.`8825`.`1`.BER.ImplicitlyTaggable {

    @inlinable
    public init(
        berEncoded sequenceNodeIterator: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        guard let node = sequenceNodeIterator.next() else {
            throw ASN1Failure(.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode"))
        }

        try self.init(berEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    @_disfavoredOverload
    public init(
        berEncoded: [UInt8],
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        try self.init(berEncoded: ArraySlice(berEncoded), withIdentifier: identifier)
    }

    @inlinable
    @_disfavoredOverload
    public init(
        berEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier = Self.defaultIdentifier
    ) throws(ASN1Failure) {
        try self.init(berEncoded: ASN1Failure.encoding { () throws(ISO.`8824`.`1`.Error) in try ISO.`8825`.`1`.BER.parse(berEncoded) }, withIdentifier: identifier)
    }

    @inlinable
    public init(berEncoded: ISO.`8825`.`1`.Node) throws(ASN1Failure) {
        try self.init(berEncoded: berEncoded, withIdentifier: Self.defaultIdentifier)
    }
}
