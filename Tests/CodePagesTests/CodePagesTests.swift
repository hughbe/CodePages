//
//  CodePagesTests.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

import CodePages
import XCTest

final class CodePagesTests: XCTestCase {
    /// A phrase in each single-byte code page, encoded by Python's codecs.
    static let singleByte: [(UInt32, String, [UInt8])] = [
        (437, "Ç ü é ░▒▓ ½", [0x80, 0x20, 0x81, 0x20, 0x82, 0x20, 0xB0, 0xB1, 0xB2, 0x20, 0xAB]),
        (850, "Ç ü é ½ ß Ø", [0x80, 0x20, 0x81, 0x20, 0x82, 0x20, 0xAB, 0x20, 0xE1, 0x20, 0x9D]),
        (852, "Příliš žluťoučký kůň", [0x50, 0xFD, 0xA1, 0x6C, 0x69, 0xE7, 0x20, 0xA7, 0x6C, 0x75, 0x9C, 0x6F, 0x75, 0x9F, 0x6B, 0xEC, 0x20, 0x6B, 0x85, 0xE5]),
        (866, "Привет мир", [0x8F, 0xE0, 0xA8, 0xA2, 0xA5, 0xE2, 0x20, 0xAC, 0xA8, 0xE0]),
        (874, "ภาษาไทย", [0xC0, 0xD2, 0xC9, 0xD2, 0xE4, 0xB7, 0xC2]),
        (1250, "Příliš žluťoučký kůň úpěl ďábelské ódy", [0x50, 0xF8, 0xED, 0x6C, 0x69, 0x9A, 0x20, 0x9E, 0x6C, 0x75, 0x9D, 0x6F, 0x75, 0xE8, 0x6B, 0xFD, 0x20, 0x6B, 0xF9, 0xF2, 0x20, 0xFA, 0x70, 0xEC, 0x6C, 0x20, 0xEF, 0xE1, 0x62, 0x65, 0x6C, 0x73, 0x6B, 0xE9, 0x20, 0xF3, 0x64, 0x79]),
        (1251, "Съешь же ещё этих мягких французских булок", [0xD1, 0xFA, 0xE5, 0xF8, 0xFC, 0x20, 0xE6, 0xE5, 0x20, 0xE5, 0xF9, 0xB8, 0x20, 0xFD, 0xF2, 0xE8, 0xF5, 0x20, 0xEC, 0xFF, 0xE3, 0xEA, 0xE8, 0xF5, 0x20, 0xF4, 0xF0, 0xE0, 0xED, 0xF6, 0xF3, 0xE7, 0xF1, 0xEA, 0xE8, 0xF5, 0x20, 0xE1, 0xF3, 0xEB, 0xEE, 0xEA]),
        (1252, "“Smart quotes” – €5 café", [0x93, 0x53, 0x6D, 0x61, 0x72, 0x74, 0x20, 0x71, 0x75, 0x6F, 0x74, 0x65, 0x73, 0x94, 0x20, 0x96, 0x20, 0x80, 0x35, 0x20, 0x63, 0x61, 0x66, 0xE9]),
        (1253, "Ξεσκεπάζω την ψυχοφθόρα βδελυγμία", [0xCE, 0xE5, 0xF3, 0xEA, 0xE5, 0xF0, 0xDC, 0xE6, 0xF9, 0x20, 0xF4, 0xE7, 0xED, 0x20, 0xF8, 0xF5, 0xF7, 0xEF, 0xF6, 0xE8, 0xFC, 0xF1, 0xE1, 0x20, 0xE2, 0xE4, 0xE5, 0xEB, 0xF5, 0xE3, 0xEC, 0xDF, 0xE1]),
        (1254, "Pijamalı hasta yağız şoföre çabucak güvendi", [0x50, 0x69, 0x6A, 0x61, 0x6D, 0x61, 0x6C, 0xFD, 0x20, 0x68, 0x61, 0x73, 0x74, 0x61, 0x20, 0x79, 0x61, 0xF0, 0xFD, 0x7A, 0x20, 0xFE, 0x6F, 0x66, 0xF6, 0x72, 0x65, 0x20, 0xE7, 0x61, 0x62, 0x75, 0x63, 0x61, 0x6B, 0x20, 0x67, 0xFC, 0x76, 0x65, 0x6E, 0x64, 0x69]),
        (1255, "שלום עולם", [0xF9, 0xEC, 0xE5, 0xED, 0x20, 0xF2, 0xE5, 0xEC, 0xED]),
        (1256, "مرحبا بالعالم", [0xE3, 0xD1, 0xCD, 0xC8, 0xC7, 0x20, 0xC8, 0xC7, 0xE1, 0xDA, 0xC7, 0xE1, 0xE3]),
        (1257, "Ąčęėįšųūž", [0xC0, 0xE8, 0xE6, 0xEB, 0xE1, 0xF0, 0xF8, 0xFB, 0xFE]),
        (1258, "Đông", [0xD0, 0xF4, 0x6E, 0x67]),
        (10000, "café ™ ∑", [0x63, 0x61, 0x66, 0x8E, 0x20, 0xAA, 0x20, 0xB7]),
        (20866, "Привет мир", [0xF0, 0xD2, 0xC9, 0xD7, 0xC5, 0xD4, 0x20, 0xCD, 0xC9, 0xD2]),
        (21866, "Привіт світ", [0xF0, 0xD2, 0xC9, 0xD7, 0xA6, 0xD4, 0x20, 0xD3, 0xD7, 0xA6, 0xD4]),
        (28591, "café ÿ", [0x63, 0x61, 0x66, 0xE9, 0x20, 0xFF]),
        (28592, "Zażółć gęślą jaźń", [0x5A, 0x61, 0xBF, 0xF3, 0xB3, 0xE6, 0x20, 0x67, 0xEA, 0xB6, 0x6C, 0xB1, 0x20, 0x6A, 0x61, 0xBC, 0xF1]),
        (28595, "Привет", [0xBF, 0xE0, 0xD8, 0xD2, 0xD5, 0xE2]),
        (28597, "Ελληνικά", [0xC5, 0xEB, 0xEB, 0xE7, 0xED, 0xE9, 0xEA, 0xDC]),
        (28599, "Pijamalı hasta", [0x50, 0x69, 0x6A, 0x61, 0x6D, 0x61, 0x6C, 0xFD, 0x20, 0x68, 0x61, 0x73, 0x74, 0x61]),
        (28605, "€ Œ œ Š", [0xA4, 0x20, 0xBC, 0x20, 0xBD, 0x20, 0xA6]),
    ]

    /// Text in each multi-byte code page, encoded by Python's codecs. CI decodes these with Foundation on macOS, and with
    /// iconv on macOS and Linux, so they check that every platform decodes them alike.
    static let multiByte: [(UInt32, String, [UInt8])] = [
        (932, "日本語のテキスト、①Ⅱ㈱ｶﾀｶﾅ", [0x93, 0xFA, 0x96, 0x7B, 0x8C, 0xEA, 0x82, 0xCC, 0x83, 0x65, 0x83, 0x4C, 0x83, 0x58, 0x83, 0x67, 0x81, 0x41, 0x87, 0x40, 0x87, 0x55, 0x87, 0x8A, 0xB6, 0xC0, 0xB6, 0xC5]),
        (936, "简体中文，测试", [0xBC, 0xF2, 0xCC, 0xE5, 0xD6, 0xD0, 0xCE, 0xC4, 0xA3, 0xAC, 0xB2, 0xE2, 0xCA, 0xD4]),
        (949, "한국어 텍스트 똠방각하", [0xC7, 0xD1, 0xB1, 0xB9, 0xBE, 0xEE, 0x20, 0xC5, 0xD8, 0xBD, 0xBA, 0xC6, 0xAE, 0x20, 0x8C, 0x63, 0xB9, 0xE6, 0xB0, 0xA2, 0xC7, 0xCF]),
        (950, "繁體中文測試", [0xC1, 0x63, 0xC5, 0xE9, 0xA4, 0xA4, 0xA4, 0xE5, 0xB4, 0xFA, 0xB8, 0xD5]),
        (51932, "日本語のテキスト", [0xC6, 0xFC, 0xCB, 0xDC, 0xB8, 0xEC, 0xA4, 0xCE, 0xA5, 0xC6, 0xA5, 0xAD, 0xA5, 0xB9, 0xA5, 0xC8]),
        (20932, "漢字", [0xB4, 0xC1, 0xBB, 0xFA]),
        (50220, "日本語のテキスト", [0x1B, 0x24, 0x42, 0x46, 0x7C, 0x4B, 0x5C, 0x38, 0x6C, 0x24, 0x4E, 0x25, 0x46, 0x25, 0x2D, 0x25, 0x39, 0x25, 0x48, 0x1B, 0x28, 0x42]),
        (54936, "中文€", [0xD6, 0xD0, 0xCE, 0xC4, 0xA2, 0xE3]),
        (51936, "简体中文", [0xBC, 0xF2, 0xCC, 0xE5, 0xD6, 0xD0, 0xCE, 0xC4]),
        (51949, "한국어", [0xC7, 0xD1, 0xB1, 0xB9, 0xBE, 0xEE]),
        (50225, "한국어 텍스트", [0x1B, 0x24, 0x29, 0x43, 0x0E, 0x47, 0x51, 0x31, 0x39, 0x3E, 0x6E, 0x0F, 0x20, 0x0E, 0x45, 0x58,
                                0x3D, 0x3A, 0x46, 0x2E, 0x0F]),
    ]

    func testSingleByteCodePages() {
        for (codePage, text, bytes) in Self.singleByte {
            XCTAssertTrue(CodePages.isSupported(codePage: codePage), "\(codePage)")
            XCTAssertEqual(text, CodePages.decode(bytes, codePage: codePage), "\(codePage)")
        }
    }

    func testMultiByteCodePages() {
        for (codePage, text, bytes) in Self.multiByte {
            XCTAssertTrue(CodePages.isSupported(codePage: codePage), "\(codePage)")
            XCTAssertEqual(text, CodePages.decode(bytes, codePage: codePage), "\(codePage)")
        }
    }

    /// GB18030's four-byte sequences for characters outside the Basic Multilingual Plane. Foundation and Linux's iconv
    /// decode them; Apple's iconv, which only the tests use, doesn't.
    func testGB18030FourByteSequences() throws {
        #if CODEPAGES_ICONV && canImport(Darwin)
        throw XCTSkip("Apple's iconv doesn't decode GB18030's four-byte sequences")
        #else
        XCTAssertEqual("𠀀", CodePages.decode([0x95, 0x32, 0x82, 0x36], codePage: 54936))
        #endif
    }

    /// Every byte decodes the same way in every single-byte code page's ASCII half, and empty input is empty text.
    func testASCIIAndEmpty() {
        let ascii = Array(UInt8(0)...UInt8(0x7F))
        let expected = String(decoding: ascii, as: UTF8.self)
        for codePage: UInt32 in [437, 850, 852, 866, 874, 1250, 1251, 1252, 1253, 1254, 1255, 1256, 1257, 1258, 10000, 10007,
                                 20866, 21866, 28591, 28592, 28593, 28594, 28595, 28596, 28597, 28598, 28599, 28600, 28603,
                                 28604, 28605, 28606] {
            XCTAssertEqual(expected, CodePages.decode(ascii, codePage: codePage), "\(codePage)")
            XCTAssertEqual("", CodePages.decode([], codePage: codePage), "\(codePage)")
        }
        for codePage: UInt32 in [20127, 65001, 932, 936, 949, 950, 51932, 50220, 54936] {
            XCTAssertEqual("", CodePages.decode([], codePage: codePage), "\(codePage)")
        }
    }

    /// The WHATWG Encoding Standard's tables, which follow Windows, where Apple's Foundation is out of date.
    func testTablesFollowWindows() {
        XCTAssertEqual("\u{0679}", CodePages.decode([0x8A], codePage: 1256))  // Arabic letter tteh, added to Windows-1256 in 1998
        XCTAssertEqual("\u{20AC}", CodePages.decode([0xA4], codePage: 28597)) // euro sign, added to ISO 8859-7 in 2003
        XCTAssertEqual("\u{200E}", CodePages.decode([0xFD], codePage: 28598)) // left-to-right mark in ISO 8859-8
        XCTAssertEqual("\u{2019}", CodePages.decode([0xFF], codePage: 28603)) // right single quotation mark in ISO 8859-13
        XCTAssertEqual("\u{2219}", CodePages.decode([0x95], codePage: 20866)) // bullet operator in KOI8-R
    }

    /// A byte a code page doesn't define makes the text invalid, except in Windows-1252 and its relatives, which Windows
    /// decodes as C1 control characters.
    func testUndefinedBytes() {
        XCTAssertNil(CodePages.decode([0x41, 0xAA], codePage: 1253))
        XCTAssertNil(CodePages.decode([0xDB], codePage: 874))
        XCTAssertNil(CodePages.decode([0xA1], codePage: 28598))
        XCTAssertEqual("\u{81}\u{8D}\u{8F}\u{90}\u{9D}", CodePages.decode([0x81, 0x8D, 0x8F, 0x90, 0x9D], codePage: 1252))
        XCTAssertEqual("\u{81}", CodePages.decode([0x81], codePage: 1257))
    }

    func testWindows1252DecodesEveryByte() {
        let bytes = Array(UInt8(0)...UInt8(0xFF))
        let text = CodePages.decodeWindows1252(bytes)
        XCTAssertEqual(256, text.unicodeScalars.count)
        XCTAssertEqual(text, CodePages.decode(bytes, codePage: 1252))
        XCTAssertEqual("€\u{81}‚ƒ„…†‡ˆ‰Š‹Œ\u{8D}Ž\u{8F}", String(String.UnicodeScalarView(text.unicodeScalars.dropFirst(0x80).prefix(16))))
    }

    func testInvalidMultiByteText() {
        XCTAssertNil(CodePages.decode([0x93], codePage: 932))         // a lead byte without its trail byte
        XCTAssertNil(CodePages.decode([0xC6], codePage: 51932))
        XCTAssertNil(CodePages.decode([0x95, 0x32], codePage: 54936)) // half of a four-byte sequence
    }

    func testUnicodeCodePages() {
        XCTAssertEqual("é€𝄞", CodePages.decode([0xC3, 0xA9, 0xE2, 0x82, 0xAC, 0xF0, 0x9D, 0x84, 0x9E], codePage: 65001))
        XCTAssertNil(CodePages.decode([0xC3], codePage: 65001))
        XCTAssertNil(CodePages.decode([0xED, 0xA0, 0x80], codePage: 65001)) // an encoded surrogate
        XCTAssertNil(CodePages.decode([0xC0, 0x80], codePage: 65001))       // an overlong form
        XCTAssertNil(CodePages.decode([0xE0, 0x80, 0x80], codePage: 65001))
        XCTAssertNil(CodePages.decode([0xF4, 0x90, 0x80, 0x80], codePage: 65001)) // above U+10FFFF
        XCTAssertNil(CodePages.decode([0xE2, 0x82], codePage: 65001))       // a truncated sequence
        XCTAssertNil(CodePages.decode([0x80], codePage: 65001))
        XCTAssertEqual("\u{10FFFF}\u{FFFF}", CodePages.decode([0xF4, 0x8F, 0xBF, 0xBF, 0xEF, 0xBF, 0xBF], codePage: 65001))
        XCTAssertEqual("é€", CodePages.decode([0xE9, 0x00, 0xAC, 0x20], codePage: 1200))
        XCTAssertEqual("é€", CodePages.decode([0x00, 0xE9, 0x20, 0xAC], codePage: 1201))
        XCTAssertNil(CodePages.decode([0xE9, 0x00, 0xAC], codePage: 1200))   // half a code unit
        XCTAssertNil(CodePages.decode([0x00, 0xD8, 0x41, 0x00], codePage: 1200)) // an unpaired surrogate
        XCTAssertEqual("𝄞", CodePages.decode([0x1E, 0xD1, 0x01, 0x00], codePage: 12000))
        XCTAssertEqual("𝄞", CodePages.decode([0x00, 0x01, 0xD1, 0x1E], codePage: 12001))
        XCTAssertEqual("A", CodePages.decode([0x41], codePage: 20127))
        XCTAssertNil(CodePages.decode([0x80], codePage: 20127))
    }

    func testUnsupportedCodePages() {
        // Johab (1361) is left out: Foundation can't decode it, so only Linux could.
        for codePage: UInt32 in [0, 1, 42, 1259, 1361, 65002, .max] {
            XCTAssertFalse(CodePages.isSupported(codePage: codePage), "\(codePage)")
            XCTAssertNil(CodePages.decode([0x41], codePage: codePage), "\(codePage)")
        }
    }

    func testCharsets() {
        XCTAssertEqual("Zażółć", CodePages.decode([0x5A, 0x61, 0xBF, 0xF3, 0xB3, 0xE6], charset: "ISO-8859-2"))
        XCTAssertEqual("Zażółć", CodePages.decode([0x5A, 0x61, 0xBF, 0xF3, 0xB3, 0xE6], charset: " \"latin2\"*pl "))
        XCTAssertEqual("“quoted”", CodePages.decode([0x93, 0x71, 0x75, 0x6F, 0x74, 0x65, 0x64, 0x94], charset: "us-ascii"))
        XCTAssertEqual("“quoted”", CodePages.decode([0x93, 0x71, 0x75, 0x6F, 0x74, 0x65, 0x64, 0x94], charset: "iso-8859-1"))
        XCTAssertEqual("日本語", CodePages.decode([0x93, 0xFA, 0x96, 0x7B, 0x8C, 0xEA], charset: "Shift_JIS"))
        XCTAssertEqual("中文", CodePages.decode([0xD6, 0xD0, 0xCE, 0xC4], charset: "gb2312"))
        XCTAssertEqual("한국어", CodePages.decode([0xC7, 0xD1, 0xB1, 0xB9, 0xBE, 0xEE], charset: "ks_c_5601-1987"))
        XCTAssertEqual("Привет", CodePages.decode([0xF0, 0xD2, 0xC9, 0xD7, 0xC5, 0xD4], charset: "KOI8-R"))
        XCTAssertEqual("é", CodePages.decode([0xFE, 0xFF, 0x00, 0xE9], charset: "utf-16"))
        XCTAssertEqual("é", CodePages.decode([0xFF, 0xFE, 0xE9, 0x00], charset: "UTF-16"))
        XCTAssertEqual("é", CodePages.decode([0x00, 0xE9], charset: "utf-16"))    // big-endian without a mark
        XCTAssertEqual("é", CodePages.decode([0xFF, 0xFE, 0x00, 0x00, 0xE9, 0x00, 0x00, 0x00], charset: "utf-32"))
        XCTAssertEqual(1254, CodePages.codePage(charset: "ISO-8859-9"))
        XCTAssertEqual(1252, CodePages.codePage(charset: "iso-8859-1"))
        XCTAssertEqual(932, CodePages.codePage(charset: "windows-31j"))
        XCTAssertNil(CodePages.codePage(charset: "no-such-charset"))
        XCTAssertTrue(CodePages.isSupported(charset: "KOI8-R"))
        XCTAssertFalse(CodePages.isSupported(charset: "no-such-charset"))
        XCTAssertNil(CodePages.decode([0x41], charset: "no-such-charset"))
        // Charsets with no code page here aren't decoded, even where Foundation or iconv could.
        XCTAssertFalse(CodePages.isSupported(charset: "utf-7"))
        XCTAssertNil(CodePages.decode([0x41], charset: "hz-gb-2312"))
    }

    func testDecodingLeniently() {
        XCTAssertEqual("ř", CodePages.decodeLeniently([0xF8], codePage: 1250))
        XCTAssertEqual("é", CodePages.decodeLeniently([0xC3, 0xA9], codePage: 1253 + 1_000_000)) // unknown: UTF-8
        XCTAssertEqual("Aª", CodePages.decodeLeniently([0x41, 0xAA], codePage: 1253))     // invalid: Windows-1252
        XCTAssertEqual("é", CodePages.decodeLeniently([0xC3, 0xA9], codePage: nil))
        XCTAssertEqual("Ã", CodePages.decodeLeniently([0xC3], codePage: nil))
        XCTAssertEqual("é", CodePages.decodeLeniently([0xE9], charset: "no-such-charset"))
        XCTAssertEqual("é", CodePages.decodeLeniently([0xE9], charset: nil))
    }

    /// Random bytes in every code page never crash, and lenient decoding always gives text.
    func testRandomBytes() {
        var generator = SystemRandomNumberGenerator()
        let codePages: [UInt32] = [437, 850, 852, 866, 874, 932, 936, 949, 950, 1200, 1201, 1250, 1251, 1252, 1253, 1254,
                                   1255, 1256, 1257, 1258, 10000, 10007, 12000, 12001, 20127, 20866, 20932, 21866, 28591,
                                   28592, 28593, 28594, 28595, 28596, 28597, 28598, 28599, 28600, 28603, 28604, 28605,
                                   28606, 50220, 50221, 50222, 50225, 51932, 51936, 51949, 54936, 65001, 1361]
        for _ in 0..<200 {
            let bytes = (0..<Int.random(in: 0...64, using: &generator)).map { _ in UInt8.random(in: 0...255, using: &generator) }
            for codePage in codePages {
                _ = CodePages.decode(bytes, codePage: codePage)
                XCTAssertFalse(CodePages.decodeLeniently(bytes, codePage: codePage).isEmpty && !bytes.isEmpty, "\(codePage)")
            }
        }
    }

    /// Every two-byte sequence agrees with the standard library's own UTF-8 check.
    func testUTF8ValidationMatchesTheStandardLibrary() {
        for first in UInt8(0)...UInt8(0xFF) {
            for second in UInt8(0)...UInt8(0xFF) {
                for bytes in [[first, second], [first, second, 0x80], [first, second, 0x80, 0x80]] {
                    var iterator = bytes.makeIterator()
                    var decoder = UTF8()
                    var valid = true
                    loop: while true {
                        switch decoder.decode(&iterator) {
                        case .scalarValue: continue
                        case .emptyInput: break loop
                        case .error: valid = false; break loop
                        }
                    }
                    XCTAssertEqual(valid, CodePages.decode(bytes, codePage: 65001) != nil, "\(bytes)")
                }
            }
        }
    }

    /// Decodes a slice and other collections, not only arrays.
    func testCollections() {
        let bytes: [UInt8] = [0x00, 0xF8, 0xEC, 0x00]
        XCTAssertEqual("ře", CodePages.decode(bytes[1..<3].map { $0 }.prefix(1) + [0x65], codePage: 1250))
        XCTAssertEqual("řě", CodePages.decode(bytes[1..<3], codePage: 1250))
        XCTAssertEqual("řě", CodePages.decode(bytes.dropFirst().dropLast(), codePage: 1250))
    }
}
