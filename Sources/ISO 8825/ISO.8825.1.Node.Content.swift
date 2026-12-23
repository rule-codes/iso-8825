public import ISO_8824

extension ISO.`8825`.`1`.Node {

    public enum Content: Hashable, Sendable {

        case constructed(ISO.`8825`.`1`.Node.Collection)

        case primitive(ArraySlice<UInt8>)
    }
}
