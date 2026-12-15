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
        let capacity = Swift.max(bytes.count * 3, 1)
        if #available(macOS 11, iOS 14, tvOS 14, watchOS 7, *) {
            var valid = true
            let string = String(unsafeUninitializedCapacity: capacity) { output in
                let length = encode(bytes, into: output)
                valid = length != nil
                return length ?? 0
            }
            return valid ? string : nil
        }

        var output = [UInt8](repeating: 0, count: capacity)
        let length = output.withUnsafeMutableBufferPointer { encode(bytes, into: $0) }
        return length.map { String(decoding: output[..<$0], as: UTF8.self) }
    }

    /// Writes the UTF-8 of `bytes` to `output`, which has room for three bytes for each, and returns its length, or nil if a
    /// byte isn't defined in the code page.
    private func encode(_ bytes: UnsafeBufferPointer<UInt8>, into output: UnsafeMutableBufferPointer<UInt8>) -> Int? {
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
                return nil
            }
        }
        return length
    }
}
