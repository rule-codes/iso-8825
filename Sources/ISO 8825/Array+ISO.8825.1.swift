extension Array where Element == UInt8 {
    @inlinable
    package mutating func _moveRange(offset: Int, range: Range<Index>) {

        precondition(offset > 0)

        let distanceFromEndOfRangeToEndOfSelf = self.distance(
            from: range.endIndex,
            to: self.endIndex
        )
        if distanceFromEndOfRangeToEndOfSelf < offset {

            for _ in 0..<(offset - distanceFromEndOfRangeToEndOfSelf) {
                self.append(0)
            }
        }

        for index in range.reversed() {
            self[index + offset] = self[index]
        }
    }
}
