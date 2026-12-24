public import ISO_8824

extension ISO.`8825`.`1`.Integer {

    public protocol Representable: ISO.`8824`.`1`.Integer.Representable, ISO.`8825`.`1`.DER.ImplicitlyTaggable,
        ISO.`8825`.`1`.BER.ImplicitlyTaggable
    where ASN1Failure == ISO.`8824`.`1`.Error {

        init(derIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error)

        init(berIntegerBytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error)
    }
}

extension ISO.`8825`.`1`.Integer.Representable {
    @inlinable
    @_disfavoredOverload
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier {
        .integer
    }

    @inlinable
    public init(
        derEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard case .primitive(var dataBytes) = node.content else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "INTEGER encoded with constructed encoding"
            )
        }

        guard dataBytes.count > 0 else {
            throw ISO.`8824`.`1`.Error.invalidASN1IntegerEncoding(
                reason: "INTEGER encoded with zero bytes"
            )
        }

        if let first = dataBytes.first, let second = dataBytes.dropFirst().first {
            if (first == 0xFF) && second._topBitSet || (first == 0x00) && !second._topBitSet {
                throw ISO.`8824`.`1`.Error.invalidASN1IntegerEncoding(
                    reason: "INTEGER not encoded in fewest number of octets"
                )
            }
        }

        if !Self.isSigned, let first = dataBytes.first {
            if first == 0x00 {
                dataBytes = dataBytes.dropFirst()
            } else if first & 0x80 == 0x80 {
                throw ISO.`8824`.`1`.Error.invalidASN1IntegerEncoding(
                    reason: "INTEGER encoded with top bit set!"
                )
            }
        }

        self = try Self(derIntegerBytes: dataBytes)
    }

    @inlinable
    public init(
        berEncoded node: ISO.`8825`.`1`.Node,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier == identifier else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }

        guard case .primitive(var dataBytes) = node.content else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(
                reason: "INTEGER encoded with constructed encoding"
            )
        }

        guard dataBytes.count > 0 else {
            throw ISO.`8824`.`1`.Error.invalidASN1IntegerEncoding(
                reason: "INTEGER encoded with zero bytes"
            )
        }

        if !Self.isSigned, let first = dataBytes.first {
            if first == 0x00 {
                dataBytes = dataBytes.dropFirst()
            } else if first & 0x80 == 0x80 {
                throw ISO.`8824`.`1`.Error.invalidASN1IntegerEncoding(
                    reason: "INTEGER encoded with top bit set!"
                )
            }
        }

        self = try Self(berIntegerBytes: dataBytes)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        coder.appendPrimitiveNode(identifier: identifier) { bytes in
            self.withBigEndianIntegerBytes { integerBytes in
                guard !integerBytes.isEmpty else {
                    bytes.append(0)
                    return
                }

                let needsSignOctet = !Self.isSigned && integerBytes[0]._topBitSet
                if needsSignOctet {
                    bytes.append(0)
                }

                for index in (needsSignOctet ? 0 : integerBytes._leadingExcessCount)..<integerBytes.count {
                    bytes.append(integerBytes[index])
                }
            }
        }
    }
}

extension ISO.`8825`.`1`.Integer.Representable where Self: FixedWidthInteger {
    @inlinable
    @_disfavoredOverload
    public init(derIntegerBytes bytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {

        self = try Self(bigEndianBytes: bytes)

        if Self.isSigned, let first = bytes.first, first._topBitSet {
            for shift in stride(
                from: self.bitWidth - self.leadingZeroBitCount,
                to: self.bitWidth,
                by: 8
            ) {
                self |= 0xFF << shift
            }
        }
    }

    @inlinable
    @_disfavoredOverload
    public init(berIntegerBytes bytes: ArraySlice<UInt8>) throws(ISO.`8824`.`1`.Error) {
        try self.init(derIntegerBytes: bytes)
    }

    @inlinable
    public func serialize(
        into coder: inout ISO.`8825`.`1`.DER.Serializer,
        withIdentifier identifier: ISO.`8824`.`1`.Identifier
    ) throws(ISO.`8824`.`1`.Error) {
        let magnitudeBits = Self.bitWidth - (self < 0 ? ~self : self).leadingZeroBitCount
        coder.appendPrimitiveNode(identifier: identifier) { bytes in
            for octet in (0...magnitudeBits / 8).reversed() {
                bytes.append(UInt8(truncatingIfNeeded: self >> (octet * 8)))
            }
        }
    }
}

extension Int8: ISO.`8825`.`1`.Integer.Representable {}

extension UInt8: ISO.`8825`.`1`.Integer.Representable {}

extension Int16: ISO.`8825`.`1`.Integer.Representable {}

extension UInt16: ISO.`8825`.`1`.Integer.Representable {}

extension Int32: ISO.`8825`.`1`.Integer.Representable {}

extension UInt32: ISO.`8825`.`1`.Integer.Representable {}

extension Int64: ISO.`8825`.`1`.Integer.Representable {}

extension UInt64: ISO.`8825`.`1`.Integer.Representable {}

extension Int: ISO.`8825`.`1`.Integer.Representable {}

extension UInt: ISO.`8825`.`1`.Integer.Representable {}
