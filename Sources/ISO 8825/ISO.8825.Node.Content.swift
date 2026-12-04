public import ISO_8824

extension ISO.`8825`.Node {

    public enum Content: Hashable, Sendable {

        case constructed(ISO.`8825`.Node.Collection)

        case primitive(ArraySlice<UInt8>)
    }
}
