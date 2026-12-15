//
//  Charsets.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

/// The Windows code pages of MIME charsets.
internal enum Charsets {
    /// The code page of each charset name and alias, lowercased: the WHATWG Encoding Standard's labels, and other names
    /// mail clients use. As the standard says, us-ascii and iso-8859-1 are read as Windows-1252,
    /// iso-8859-9 as Windows-1254 and iso-8859-11 as Windows-874, their supersets.
    static let codePages: [String: UInt32] = {
        var codePages = [String: UInt32]()
        func add(_ codePage: UInt32, _ names: String...) {
            for name in names {
                precondition(codePages[name] == nil, name)
                codePages[name] = codePage
            }
        }
        add(65000, "utf-7", "unicode-1-1-utf-7", "csunicode11utf7")
        add(65001, "utf-8", "utf8", "unicode-1-1-utf-8", "unicode11utf8", "unicode20utf8", "x-unicode20utf8")
        add(1200, "utf-16le", "unicodefeff")
        add(1201, "utf-16be", "unicodefffe")
        add(12000, "utf-32le")
        add(12001, "utf-32be")
        add(1252, "windows-1252", "cp1252", "x-cp1252", "us-ascii", "ascii", "ansi_x3.4-1968", "cp819", "csisolatin1", "ibm819",
            "iso-8859-1", "iso-ir-100", "iso8859-1", "iso88591", "iso_8859-1", "iso_8859-1:1987", "l1", "latin1", "us",
            "iso646-us", "csascii")
        add(1250, "windows-1250", "cp1250", "x-cp1250")
        add(1251, "windows-1251", "cp1251", "x-cp1251")
        add(1253, "windows-1253", "cp1253", "x-cp1253")
        add(1254, "windows-1254", "cp1254", "x-cp1254", "iso-8859-9", "iso-ir-148", "iso8859-9", "iso88599", "iso_8859-9",
            "iso_8859-9:1989", "l5", "latin5", "csisolatin5")
        add(1255, "windows-1255", "cp1255", "x-cp1255")
        add(1256, "windows-1256", "cp1256", "x-cp1256")
        add(1257, "windows-1257", "cp1257", "x-cp1257")
        add(1258, "windows-1258", "cp1258", "x-cp1258")
        add(874, "windows-874", "cp874", "dos-874", "iso-8859-11", "iso8859-11", "iso885911", "tis-620")
        add(866, "ibm866", "866", "cp866", "csibm866")
        add(437, "ibm437", "437", "cp437", "cspc8codepage437")
        add(850, "ibm850", "850", "cp850", "cspc850multilingual")
        add(852, "ibm852", "852", "cp852", "cspcp852")
        add(28592, "iso-8859-2", "csisolatin2", "iso-ir-101", "iso8859-2", "iso88592", "iso_8859-2", "iso_8859-2:1987", "l2",
            "latin2")
        add(28593, "iso-8859-3", "csisolatin3", "iso-ir-109", "iso8859-3", "iso88593", "iso_8859-3", "iso_8859-3:1988", "l3",
            "latin3")
        add(28594, "iso-8859-4", "csisolatin4", "iso-ir-110", "iso8859-4", "iso88594", "iso_8859-4", "iso_8859-4:1988", "l4",
            "latin4")
        add(28595, "iso-8859-5", "csisolatincyrillic", "cyrillic", "iso-ir-144", "iso8859-5", "iso88595", "iso_8859-5",
            "iso_8859-5:1988")
        add(28596, "iso-8859-6", "arabic", "asmo-708", "csiso88596e", "csiso88596i", "csisolatinarabic", "ecma-114",
            "iso-8859-6-e", "iso-8859-6-i", "iso-ir-127", "iso8859-6", "iso88596", "iso_8859-6", "iso_8859-6:1987")
        add(28597, "iso-8859-7", "csisolatingreek", "ecma-118", "elot_928", "greek", "greek8", "iso-ir-126", "iso8859-7",
            "iso88597", "iso_8859-7", "iso_8859-7:1987", "sun_eu_greek")
        add(28598, "iso-8859-8", "csiso88598e", "csisolatinhebrew", "hebrew", "iso-8859-8-e", "iso-ir-138", "iso8859-8",
            "iso88598", "iso_8859-8", "iso_8859-8:1988", "visual", "iso-8859-8-i", "csiso88598i", "logical")
        add(28600, "iso-8859-10", "csisolatin6", "iso-ir-157", "iso8859-10", "iso885910", "l6", "latin6")
        add(28603, "iso-8859-13", "iso8859-13", "iso885913")
        add(28604, "iso-8859-14", "iso8859-14", "iso885914")
        add(28605, "iso-8859-15", "csisolatin9", "iso8859-15", "iso885915", "iso_8859-15", "l9", "latin-9", "latin9")
        add(28606, "iso-8859-16", "latin10", "l10")
        add(20866, "koi8-r", "cskoi8r", "koi", "koi8", "koi8_r")
        add(21866, "koi8-u", "koi8-ru")
        add(10000, "macintosh", "csmacintosh", "mac", "x-mac-roman")
        add(10007, "x-mac-cyrillic", "x-mac-ukrainian")
        add(932, "shift_jis", "shift-jis", "csshiftjis", "ms932", "ms_kanji", "sjis", "windows-31j", "x-sjis", "cp932")
        add(51932, "euc-jp", "cseucpkdfmtjapanese", "x-euc-jp")
        add(50220, "iso-2022-jp", "csiso2022jp")
        add(936, "gbk", "chinese", "csgb2312", "csiso58gb231280", "gb2312", "gb_2312", "gb_2312-80", "iso-ir-58", "x-gbk",
            "cp936", "windows-936")
        add(54936, "gb18030")
        add(950, "big5", "big5-hkscs", "cn-big5", "csbig5", "x-x-big5", "cp950")
        add(50225, "iso-2022-kr", "csiso2022kr")
        add(949, "euc-kr", "cseuckr", "csksc56011987", "iso-ir-149", "korean", "ks_c_5601-1987", "ks_c_5601-1989", "ksc5601",
            "ksc_5601", "windows-949", "cp949", "uhc")
        return codePages
    }()

    /// Lowercased and trimmed, without an RFC 2231 language suffix ("utf-8*en") or quotes.
    static func normalize(_ charset: String) -> String {
        // Charset names are ASCII, so they're lowercased byte by byte. A name with anything else is lowercased by Unicode's
        // rules first, though it matches no charset.
        var bytes = Array(charset.utf8.allSatisfy { $0 < 0x80 } ? charset.utf8 : charset.lowercased().utf8)
        for index in bytes.indices where bytes[index] >= 0x41 && bytes[index] <= 0x5A {
            bytes[index] |= 0x20
        }

        var range = trimmed(bytes, 0..<bytes.count)
        if let star = bytes[range].firstIndex(of: UInt8(ascii: "*")) {
            range = trimmed(bytes, range.lowerBound..<star)
        }
        if range.count >= 2, bytes[range.lowerBound] == UInt8(ascii: "\""), bytes[range.upperBound - 1] == UInt8(ascii: "\"") {
            range = trimmed(bytes, range.lowerBound + 1..<range.upperBound - 1)
        }
        return String(decoding: bytes[range], as: UTF8.self)
    }

    private static func trimmed(_ bytes: [UInt8], _ range: Range<Int>) -> Range<Int> {
        func isSpace(_ byte: UInt8) -> Bool {
            return byte == 0x20 || byte == 0x09 || byte == 0x0D || byte == 0x0A
        }
        var lower = range.lowerBound
        var upper = range.upperBound
        while lower < upper, isSpace(bytes[lower]) {
            lower += 1
        }
        while upper > lower, isSpace(bytes[upper - 1]) {
            upper -= 1
        }
        return lower..<upper
    }
}
