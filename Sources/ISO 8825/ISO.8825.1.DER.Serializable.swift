public import ISO_8824

extension ISO.`8825`.`1`.DER {
    public protocol Serializable {
        associatedtype ASN1Failure: ISO.`8825`.`1`.Failure = ISO.`8824`.`1`.Error

        func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ASN1Failure)
    }
}
