//
//  UnicodeCodePage.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The Unicode code pages, decoded by the standard library.
internal enum UnicodeCodePage {
    case utf8
    case utf16(bigEndian: Bool)
    case utf32(bigEndian: Bool)
    /// UTF-16 or UTF-32 with a byte order mark saying which byte order, or big-endian without one ([RFC 2781] 4.3).
    case marked(utf32: Bool)

    /// 65001 UTF-8, 1200 and 1201 UTF-16LE and BE, and 12000 and 12001 UTF-32LE and BE.
    init?(_ codePage: UInt32) {
        switch codePage {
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

    /// The text of `bytes`, or nil if they aren't valid: if a sequence is malformed, or UTF-16 or UTF-32 bytes don't
    /// divide into whole code units.
    func decode(_ bytes: UnsafeBufferPointer<UInt8>) -> String? {
        switch self {
        case .utf8:
            // String(validating:) needs Swift 6's standard library. String(decoding:) replaces each invalid sequence
            // with U+FFFD, so its UTF-8 is the bytes themselves only if they are valid.
            let string = String(decoding: bytes, as: UTF8.self)
            var copy = string
            let same = copy.withUTF8 { utf8 in
                utf8.count == bytes.count && (bytes.isEmpty || memcmp(utf8.baseAddress!, bytes.baseAddress!, bytes.count) == 0)
            }
            return same ? string : nil
        case let .utf16(bigEndian):
            guard bytes.count % 2 == 0 else {
                return nil
            }
            return Self.decode(Self.units(bytes, size: 2, bigEndian: bigEndian).map { UInt16($0) }, as: UTF16.self)
        case let .utf32(bigEndian):
            guard bytes.count % 4 == 0 else {
                return nil
            }
            return Self.decode(Self.units(bytes, size: 4, bigEndian: bigEndian), as: UTF32.self)
        case let .marked(utf32):
            let size = utf32 ? 4 : 2
            let mark = Array(bytes.prefix(size))
            let bigEndianMark: [UInt8] = utf32 ? [0x00, 0x00, 0xFE, 0xFF] : [0xFE, 0xFF]
            let littleEndianMark: [UInt8] = utf32 ? [0xFF, 0xFE, 0x00, 0x00] : [0xFF, 0xFE]
            let bigEndian = mark != littleEndianMark
            let body = mark == bigEndianMark || mark == littleEndianMark ? UnsafeBufferPointer(rebasing: bytes[size...]) : bytes
            return (utf32 ? UnicodeCodePage.utf32(bigEndian: bigEndian) : .utf16(bigEndian: bigEndian)).decode(body)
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

    /// The text of `units`, or nil if a sequence is malformed.
    private static func decode<Units: Collection, Codec: UnicodeCodec>(_ units: Units, as codec: Codec.Type) -> String?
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
                return nil
            }
        }
    }
}
