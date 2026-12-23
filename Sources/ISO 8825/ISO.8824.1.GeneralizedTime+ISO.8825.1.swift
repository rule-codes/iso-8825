public import ISO_8824

extension ISO.`8824`.`1`.GeneralizedTime: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let content = try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier).bytes
        self = try ISO.`8825`.`1`.Time.generalizedTimeFromBytes(content)
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {

        let content = try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier).bytes
        self = try ISO.`8825`.`1`.Time.generalizedTimeFromBytes(content)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        coder.appendPrimitiveNode(identifier: identifier) { bytes in
            bytes.append(self)
        }
    }
}
