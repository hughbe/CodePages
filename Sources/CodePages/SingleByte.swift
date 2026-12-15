//
//  SingleByte.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

/// Decodes single-byte code pages from the tables in SingleByteTables.swift.
internal struct SingleByte: Sendable {
    /// The UTF-8 of bytes 0x80-0xFF, packed into a UInt32 each: the length in the top byte, then up to three bytes.
    /// 0 marks a byte the code page doesn't define.
    private let utf8: [UInt32]

    private init(_ table: [UInt16]) {
        utf8 = table.map { value in
            if value == 0 {
                return 0
            } else if value < 0x800 {
                return 2 << 24 | UInt32(0xC0 | value >> 6) << 8 | UInt32(0x80 | value & 0x3F)
            } else {
                // The tables hold no surrogates, so every value of three bytes of UTF-8 is a character.
                return 3 << 24 | UInt32(0xE0 | value >> 12) << 16 | UInt32(0x80 | (value >> 6) & 0x3F) << 8 |
                    UInt32(0x80 | value & 0x3F)
            }
        }
    }

    /// The decoder of each code page in SingleByteTables.swift.
    static let codePages: [UInt32: SingleByte] = tables.mapValues(SingleByte.init)

    /// Windows-1252, which defines every byte.
    static let windows1252 = codePages[1252]!

    /// The text of `bytes`, or nil if one isn't defined in the code page.
    func decode(_ bytes: UnsafeBufferPointer<UInt8>) -> String? {
        // Each byte is at most three bytes of UTF-8.
        let capacity = bytes.count * 3
        var valid = true
        let string = String(unsafeUninitializedCapacity: Swift.max(capacity, 1)) { output in
            var length = 0
            for byte in bytes {
                if byte < 0x80 {
                    output[length] = byte
                    length += 1
                    continue
                }

                let packed = utf8[Int(byte &- 0x80)]
                switch packed >> 24 {
                case 2:
                    output[length] = UInt8(truncatingIfNeeded: packed >> 8)
                    output[length + 1] = UInt8(truncatingIfNeeded: packed)
                    length += 2
                case 3:
                    output[length] = UInt8(truncatingIfNeeded: packed >> 16)
                    output[length + 1] = UInt8(truncatingIfNeeded: packed >> 8)
                    output[length + 2] = UInt8(truncatingIfNeeded: packed)
                    length += 3
                default:
                    valid = false
                    return 0
                }
            }
            return length
        }
        return valid ? string : nil
    }
}
