public import ISO_8824

extension ISO.`8824`.`1`.BitString: ISO.`8825`.`1`.DER.ImplicitlyTaggable, ISO.`8825`.`1`.BER.ImplicitlyTaggable {
    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard case .primitive(let content) = node.content else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "BitString encoded with constructed encoding"
            )
        }

        guard let paddingBits = content.first, (0..<8).contains(paddingBits) else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "Unable to determine a valid number of padding bits for BitString"
            )
        }

        let bytes = content.dropFirst()

        if let finalByte = bytes.last {

            let mask = ~(UInt8.max << paddingBits)
            if (finalByte & mask) != 0 {
                throw ISO.`8824`.`1`.Error.invalidASN1Object(
                    reason:
                        "Invalid padding bits in BitString: \(paddingBits) of padding, \(finalByte) final byte"
                )
            }
        } else if paddingBits != 0 {

            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "Invalid number of padding bits for BitString: \(paddingBits)"
            )
        }

        try self.init(bytes: bytes, paddingBits: Cardinal(paddingBits))
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        switch node.content {
        case .constructed(let segments):
            var flattened: [UInt8] = []
            var paddingBits: Cardinal = 0
            for segment in segments {
                guard paddingBits == 0 else {
                    throw ISO.`8824`.`1`.Error.invalidASN1Object(
                        reason: "Unused bits in a BitString segment other than the last"
                    )
                }
                let substring = try ISO.`8824`.`1`.BitString(berEncoded: segment)
                flattened += substring.bytes
                paddingBits = substring.paddingBits
            }

            try self.init(bytes: ArraySlice(flattened), paddingBits: paddingBits)

        case .primitive:
            self = try Self(derEncoded: node, withIdentifier: identifier)
        }
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        coder.appendPrimitiveNode(identifier: identifier) { bytes in
            bytes.append(UInt8(truncatingIfNeeded: Int(clamping: self.paddingBits)))
            bytes.append(contentsOf: self.bytes)
        }
    }
}
