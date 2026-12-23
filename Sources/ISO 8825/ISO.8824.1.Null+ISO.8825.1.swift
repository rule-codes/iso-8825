public import ISO_8824

extension ISO.`8824`.`1`.Null: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier, case .primitive(let content) = node.content else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard content.count == 0 else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "Null must be empty, received \(content.count) bytes"
            )
        }

        self.init()
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        try self.init(derEncoded: node, withIdentifier: identifier)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) {
        coder.appendPrimitiveNode(identifier: identifier, { _ in })
    }
}
