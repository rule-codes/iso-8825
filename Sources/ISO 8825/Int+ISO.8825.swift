extension Int {
    @inlinable
    package var _bytesNeededToEncode: Int {

        guard self <= 0x7F else {

            return UInt(self).neededBytes &+ 1
        }
        return 1
    }
}
