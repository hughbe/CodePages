//
//  Platform.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

#if canImport(Darwin) && !CODEPAGES_ICONV
import Foundation
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Darwin)
import Darwin
#endif

/// Decodes the multi-byte code pages: with Foundation on Apple platforms, and with the C library's iconv elsewhere.
/// Building with `-D CODEPAGES_ICONV` uses iconv on Apple platforms too, so that the tests can check the two agree.
internal enum Platform {
    #if canImport(Darwin) && !CODEPAGES_ICONV
    /// Foundation's encodings for the multi-byte code pages. Only these are decoded, so that Foundation and iconv decode
    /// the same code pages.
    private static let encodings: [UInt32: CFStringEncodings] = [
        932: .dosJapanese,          // Shift JIS with Microsoft's extensions
        936: .dosChineseSimplif,    // GBK
        949: .dosKorean,            // Unified Hangul Code
        950: .dosChineseTrad,       // Big5 with Microsoft's extensions
        20932: .EUC_JP,
        51932: .EUC_JP,
        51936: .EUC_CN,
        51949: .EUC_KR,
        50220: .ISO_2022_JP,
        50221: .ISO_2022_JP,
        50222: .ISO_2022_JP,
        50225: .ISO_2022_KR,
        54936: .GB_18030_2000,
    ]

    static func isSupported(codePage: UInt32) -> Bool {
        return encodings[codePage] != nil
    }

    static func decode(_ bytes: UnsafeBufferPointer<UInt8>, codePage: UInt32) -> String? {
        return encodings[codePage].flatMap { decode(bytes, encoding: CFStringEncoding($0.rawValue)) }
    }

    private static func decode(_ bytes: UnsafeBufferPointer<UInt8>, encoding: CFStringEncoding) -> String? {
        if bytes.isEmpty {
            return ""
        }
        return String(bytes: bytes, encoding: String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(encoding)))
    }
    #else
    /// iconv's names for the multi-byte code pages, most specific first. Only these are decoded, so that Foundation and
    /// iconv decode the same code pages.
    private static let names: [UInt32: [String]] = [
        932: ["CP932", "WINDOWS-31J"],
        936: ["CP936", "GBK"],
        949: ["CP949", "UHC"],
        950: ["CP950", "BIG5"],
        20932: ["EUC-JP"],
        51932: ["EUC-JP"],
        51936: ["EUC-CN", "GB2312"],
        51949: ["EUC-KR"],
        50220: ["ISO-2022-JP"],
        50221: ["ISO-2022-JP"],
        50222: ["ISO-2022-JP"],
        50225: ["ISO-2022-KR"],
        54936: ["GB18030"],
    ]

    static func isSupported(codePage: UInt32) -> Bool {
        return iconvName(codePage) != nil
    }

    static func decode(_ bytes: UnsafeBufferPointer<UInt8>, codePage: UInt32) -> String? {
        return iconvName(codePage).flatMap { decode(bytes, from: $0) }
    }

    /// The first of each code page's names that iconv knows, found once.
    private static let available: [UInt32: String] = names.compactMapValues { $0.first(where: opens) }

    private static func iconvName(_ codePage: UInt32) -> String? {
        return available[codePage]
    }

    /// Whether iconv knows an encoding.
    private static func opens(_ name: String) -> Bool {
        let converter = iconv_open("UTF-8", name)
        guard isOpen(converter) else {
            return false
        }
        iconv_close(converter)
        return true
    }

    /// Whether iconv_open succeeded: it returns (iconv_t)-1 if it doesn't know an encoding. iconv_t is a raw pointer in
    /// Glibc and an opaque one in Darwin, so this compares its bits.
    private static func isOpen<Converter>(_ converter: Converter) -> Bool {
        let bits = unsafeBitCast(converter, to: Int.self)
        return bits != 0 && bits != -1
    }

    /// The bytes decoded from the encoding iconv calls `name`, or nil if iconv doesn't know it or the bytes aren't valid
    /// in it.
    private static func decode(_ bytes: UnsafeBufferPointer<UInt8>, from name: String) -> String? {
        if bytes.isEmpty {
            return ""
        }

        let converter = iconv_open("UTF-8", name)
        guard isOpen(converter) else {
            return nil
        }
        defer { iconv_close(converter) }

        var input = bytes.map { CChar(bitPattern: $0) }
        // A byte, or two bytes of a double-byte code page, is at most three bytes of UTF-8, and GB18030's four bytes are
        // at most four; shift sequences add none.
        var output = [CChar](repeating: 0, count: bytes.count * 3 + 16)
        var inputLeft = input.count
        var outputLeft = output.count
        let capacity = output.count
        let failed: Bool = input.withUnsafeMutableBufferPointer { source in
            output.withUnsafeMutableBufferPointer { destination in
                var inputPointer: UnsafeMutablePointer<CChar>? = source.baseAddress
                var outputPointer: UnsafeMutablePointer<CChar>? = destination.baseAddress
                if iconv(converter, &inputPointer, &inputLeft, &outputPointer, &outputLeft) == -1 {
                    return true
                }
                // Ends any shift sequence, as stateful encodings such as ISO-2022-JP need.
                return iconv(converter, nil, nil, &outputPointer, &outputLeft) == -1
            }
        }
        guard !failed else {
            return nil
        }
        return String(decoding: output[0 ..< capacity - outputLeft].map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }
    #endif
}
