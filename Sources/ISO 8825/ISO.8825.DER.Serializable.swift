public import ISO_8824

extension ISO.`8825`.DER {
    public protocol Serializable {

        func serialize(into coder: inout ISO.`8825`.DER.Serializer) throws(ISO.`8824`.Error)
    }
}
