//
//  UnicodeCodePage.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//


/// The Unicode code pages, decoded here and by the standard library.
internal enum UnicodeCodePage {
    case utf7
    case utf8
    case utf16(bigEndian: Bool)
    case utf32(bigEndian: Bool)
    /// UTF-16 or UTF-32 with a byte order mark saying which byte order, or big-endian without one ([RFC 2781] 4.3).
    case marked(utf32: Bool)

    /// 65000 UTF-7, 65001 UTF-8, 1200 and 1201 UTF-16LE and BE, and 12000 and 12001 UTF-32LE and BE.
    init?(_ codePage: UInt32) {
        switch codePage {
        case 65000: self = .utf7
        case 65001: self = .utf8
        case 1200: self = .utf16(bigEndian: false)
        case 1201: self = .utf16(bigEndian: true)
        case 12000: self = .utf32(bigEndian: false)
        case 12001: self = .utf32(bigEndian: true)
        default: return nil
        }
    }

    /// The charsets that don't say their byte order: utf-16, ucs-2 and utf-32.
    init?(unmarked charset: String) {
        switch charset {
        case "utf-16", "ucs-2", "iso-10646-ucs-2", "csunicode": self = .marked(utf32: false)
        case "utf-32", "iso-10646-ucs-4": self = .marked(utf32: true)
        default: return nil
        }
    }

    /// Whether text that isn't valid in this code page is better decoded in it anyway, with U+FFFD for what isn't valid,
    /// than as UTF-8 or Windows-1252: true for UTF-7, UTF-16 and UTF-32, which no other code page reads sensibly. Not for
    /// UTF-8, which text in a single-byte code page is often mislabelled as.
    var repairsWhenLenient: Bool {
        if case .utf8 = self {
            return false
        }
        return true
    }

    /// The text of `bytes`, or nil if they aren't valid: if a sequence is malformed, or UTF-16 or UTF-32 bytes don't
    /// divide into whole code units. If `repairing`, never nil: each invalid sequence, and a final partial code unit,
    /// gives U+FFFD.
    func decode(_ bytes: UnsafeBufferPointer<UInt8>, repairing: Bool = false) -> String? {
        switch self {
        case .utf7:
            return Self.decodeUTF7(bytes, repairing: repairing)
        case .utf8:
            if repairing {
                return String(decoding: bytes, as: UTF8.self)
            }
            // Checked first, rather than decoded with repairs and compared, so that text that isn't UTF-8 costs no string.
            // (String(validating:) needs Swift 6's standard library.)
            return Self.isValidUTF8(bytes) ? String(decoding: bytes, as: UTF8.self) : nil
        case let .utf16(bigEndian):
            guard bytes.count % 2 == 0 || repairing else {
                return nil
            }
            let units = Self.units(bytes, size: 2, bigEndian: bigEndian).map { UInt16($0) }
            return Self.decode(units, as: UTF16.self, repairing: repairing).map { bytes.count % 2 == 0 ? $0 : $0 + "\u{FFFD}" }
        case let .utf32(bigEndian):
            guard bytes.count % 4 == 0 || repairing else {
                return nil
            }
            let units = Self.units(bytes, size: 4, bigEndian: bigEndian)
            return Self.decode(units, as: UTF32.self, repairing: repairing).map { bytes.count % 4 == 0 ? $0 : $0 + "\u{FFFD}" }
        case let .marked(utf32):
            let size = utf32 ? 4 : 2
            let mark = Array(bytes.prefix(size))
            let bigEndianMark: [UInt8] = utf32 ? [0x00, 0x00, 0xFE, 0xFF] : [0xFE, 0xFF]
            let littleEndianMark: [UInt8] = utf32 ? [0xFF, 0xFE, 0x00, 0x00] : [0xFF, 0xFE]
            let bigEndian = mark != littleEndianMark
            let body = mark == bigEndianMark || mark == littleEndianMark ? UnsafeBufferPointer(rebasing: bytes[size...]) : bytes
            return (utf32 ? UnicodeCodePage.utf32(bigEndian: bigEndian) : .utf16(bigEndian: bigEndian))
                .decode(body, repairing: repairing)
        }
    }

    /// [RFC 2152] UTF-7: ASCII characters as themselves, and others as UTF-16 in a modified base64 between "+" and an
    /// optional "-". "+-" is "+".
    private static func decodeUTF7(_ bytes: UnsafeBufferPointer<UInt8>, repairing: Bool) -> String? {
        var units = [UInt16]()
        units.reserveCapacity(bytes.count)
        var index = 0
        while index < bytes.count {
            let byte = bytes[index]
            index += 1
            if byte >= 0x80 {
                guard repairing else {
                    return nil
                }
                units.append(0xFFFD)
                continue
            }
            guard byte == UInt8(ascii: "+") else {
                units.append(UInt16(byte))
                continue
            }

            if index < bytes.count, bytes[index] == UInt8(ascii: "-") {
                units.append(UInt16(UInt8(ascii: "+")))
                index += 1
                continue
            }

            var bits: UInt32 = 0
            var bitCount = 0
            let start = index
            while index < bytes.count, let value = base64Value(bytes[index]) {
                bits = bits << 6 | value
                bitCount += 6
                if bitCount >= 16 {
                    bitCount -= 16
                    units.append(UInt16(truncatingIfNeeded: bits >> bitCount))
                    bits &= (1 << bitCount) - 1
                }
                index += 1
            }
            // A "+" must start some base64, and the bits left over at its end must be fewer than six, and zero.
            if index == start || bitCount >= 6 || bits != 0 {
                guard repairing else {
                    return nil
                }
                units.append(index == start ? UInt16(UInt8(ascii: "+")) : 0xFFFD)
            }
            if index < bytes.count, bytes[index] == UInt8(ascii: "-") {
                index += 1
            }
        }

        return decode(units, as: UTF16.self, repairing: repairing)
    }

    private static func base64Value(_ byte: UInt8) -> UInt32? {
        switch byte {
        case UInt8(ascii: "A")...UInt8(ascii: "Z"): return UInt32(byte - UInt8(ascii: "A"))
        case UInt8(ascii: "a")...UInt8(ascii: "z"): return UInt32(byte - UInt8(ascii: "a") + 26)
        case UInt8(ascii: "0")...UInt8(ascii: "9"): return UInt32(byte - UInt8(ascii: "0") + 52)
        case UInt8(ascii: "+"): return 62
        case UInt8(ascii: "/"): return 63
        default: return nil
        }
    }

    private static func units(_ bytes: UnsafeBufferPointer<UInt8>, size: Int, bigEndian: Bool) -> [UInt32] {
        var units = [UInt32]()
        units.reserveCapacity(bytes.count / size)
        var unit: UInt32 = 0
        var index = 0
        for byte in bytes {
            let shift = bigEndian ? (size - 1 - index) * 8 : index * 8
            unit |= UInt32(byte) << shift
            index += 1
            if index == size {
                units.append(unit)
                unit = 0
                index = 0
            }
        }
        return units
    }

    /// The text of `units`, or nil if a sequence is malformed, unless `repairing`, when it gives U+FFFD.
    private static func decode<Units: Collection, Codec: UnicodeCodec>(_ units: Units, as codec: Codec.Type, repairing: Bool) -> String?
        where Units.Element == Codec.CodeUnit {
        var scalars = String.UnicodeScalarView()
        var iterator = units.makeIterator()
        var decoder = Codec()
        while true {
            switch decoder.decode(&iterator) {
            case let .scalarValue(scalar):
                scalars.append(scalar)
            case .emptyInput:
                return String(scalars)
            case .error:
                guard repairing else {
                    return nil
                }
                scalars.append("\u{FFFD}")
            }
        }
    }

    /// Whether the bytes are well-formed UTF-8, as the Unicode Standard's table 3-7 defines it: no overlong forms,
    /// surrogates, or values above U+10FFFF.
    static func isValidUTF8(_ bytes: UnsafeBufferPointer<UInt8>) -> Bool {
        func isContinuation(_ index: Int) -> Bool {
            return index < bytes.count && bytes[index] & 0xC0 == 0x80
        }
        func isIn(_ index: Int, _ range: ClosedRange<UInt8>) -> Bool {
            return index < bytes.count && range.contains(bytes[index])
        }

        let raw = UnsafeRawBufferPointer(bytes)
        var index = 0
        while index < bytes.count {
            // ASCII, eight bytes at a time.
            if index + 8 <= bytes.count, raw.loadUnaligned(fromByteOffset: index, as: UInt64.self) & 0x8080_8080_8080_8080 == 0 {
                index += 8
                continue
            }

            let lead = bytes[index]
            switch lead {
            case 0x00...0x7F:
                index += 1
            case 0xC2...0xDF:
                guard isContinuation(index + 1) else { return false }
                index += 2
            case 0xE0:
                guard isIn(index + 1, 0xA0...0xBF), isContinuation(index + 2) else { return false }
                index += 3
            case 0xE1...0xEC, 0xEE...0xEF:
                guard isContinuation(index + 1), isContinuation(index + 2) else { return false }
                index += 3
            case 0xED:
                guard isIn(index + 1, 0x80...0x9F), isContinuation(index + 2) else { return false }
                index += 3
            case 0xF0:
                guard isIn(index + 1, 0x90...0xBF), isContinuation(index + 2), isContinuation(index + 3) else { return false }
                index += 4
            case 0xF1...0xF3:
                guard isContinuation(index + 1), isContinuation(index + 2), isContinuation(index + 3) else { return false }
                index += 4
            case 0xF4:
                guard isIn(index + 1, 0x80...0x8F), isContinuation(index + 2), isContinuation(index + 3) else { return false }
                index += 4
            default:
                return false
            }
        }
        return true
    }
}
