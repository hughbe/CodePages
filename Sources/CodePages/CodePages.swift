//
//  CodePages.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

/// Decodes text in Windows code pages and MIME charsets, giving the same text on every platform.
///
/// Code pages are numbered as Windows numbers them, as in MAPI's PidTagMessageCodepage, RTF's `\ansicpg` and TNEF's
/// attOemCodepage. Charsets are named as MIME names them, as in a `Content-Type`'s `charset` parameter.
///
/// - Single-byte code pages, such as Windows-1250 to 1258, the ISO 8859 family, KOI8 and the DOS code pages, are decoded
///   from built-in tables, so they give the same text everywhere. The tables follow the WHATWG Encoding Standard, which
///   records what Windows does, so the bytes Windows-1252 and its relatives leave undefined decode as the C1 control
///   characters, as they do in Windows.
/// - UTF-8, UTF-16 and UTF-32 are decoded by the standard library, and UTF-7 here.
/// - Multi-byte code pages, such as Shift JIS (932), GBK (936), Korean (949), Big5 (950), EUC-JP, ISO-2022-JP,
///   ISO-2022-KR and GB18030, are decoded by Foundation on Apple platforms and by the C library's iconv on Linux, which
///   agree on them. Only code pages that every platform decodes are decoded at all.
public enum CodePages {
    /// Decodes bytes in a Windows code page.
    ///
    /// - Returns: The text, or nil if the code page isn't one this can decode or the bytes aren't valid in it.
    public static func decode<Bytes: Collection>(_ bytes: Bytes, codePage: UInt32) -> String? where Bytes.Element == UInt8 {
        return withBuffer(bytes) { decode($0, codePage: codePage) }
    }

    /// Whether ``decode(_:codePage:)`` can decode text in a Windows code page.
    public static func isSupported(codePage: UInt32) -> Bool {
        return SingleByte.codePages[codePage] != nil || UnicodeCodePage(codePage) != nil || codePage == ascii ||
            Platform.isSupported(codePage: codePage)
    }

    /// Whether ``decode(_:codePage:)`` can decode text in a Windows code page and the code page is a multibyte one, as
    /// Windows' `MultiByteToWideChar` takes: every code page but UTF-16 (1200, 1201) and UTF-32 (12000, 12001).
    ///
    /// Text in a multibyte code page has no zero bytes except for NUL itself, so it is the kind of code page an 8-bit
    /// string that ends at a zero byte can be in, such as a MAPI PtypString8 or RTF's `\ansicpg`.
    public static func isMultiByte(codePage: UInt32) -> Bool {
        switch codePage {
        case 1200, 1201, 12000, 12001:
            return false
        default:
            return isSupported(codePage: codePage)
        }
    }

    /// Decodes bytes in a MIME charset, such as `"iso-8859-2"` or `"Shift_JIS"`, ignoring case.
    ///
    /// As mail readers and browsers do, following the WHATWG Encoding Standard, `us-ascii` and `iso-8859-1` are read as
    /// Windows-1252, their superset: text labelled with them often uses Windows-1252's curly quotes and dashes in
    /// 0x80-0x9F. `utf-16` and `utf-32` without a byte order mark are read as big-endian, as RFC 2781 says.
    ///
    /// Only the charsets of the code pages decoded here are known, under their names and aliases in the WHATWG Encoding
    /// Standard, so that a charset decodes the same way on every platform.
    ///
    /// - Returns: The text, or nil if the charset isn't one this can decode or the bytes aren't valid in it.
    public static func decode<Bytes: Collection>(_ bytes: Bytes, charset: String) -> String? where Bytes.Element == UInt8 {
        return withBuffer(bytes) { decode($0, charset: charset) }
    }

    /// Whether ``decode(_:charset:)`` can decode text in a MIME charset.
    public static func isSupported(charset: String) -> Bool {
        let name = Charsets.normalize(charset)
        return Charsets.codePages[name].map(isSupported(codePage:)) ?? (UnicodeCodePage(unmarked: name) != nil)
    }

    /// The Windows code page of a MIME charset, such as 1250 for `"windows-1250"` or 28592 for `"iso-8859-2"`, or nil if
    /// it has none known here. `us-ascii` and `iso-8859-1` give 1252, as ``decode(_:charset:)`` reads them.
    public static func codePage(charset: String) -> UInt32? {
        return Charsets.codePages[charset] ?? Charsets.codePages[Charsets.normalize(charset)]
    }

    /// Decodes bytes in a Windows code page, never failing: if there's no code page, it isn't one this can decode, or
    /// the bytes aren't valid in it, they are read as UTF-8 if they are valid UTF-8, and as Windows-1252 otherwise.
    ///
    /// The exceptions are UTF-7, UTF-16 and UTF-32, which no other code page reads sensibly: bytes not valid in them are
    /// decoded in them anyway, with U+FFFD for each invalid sequence and for a final partial code unit.
    public static func decodeLeniently<Bytes: Collection>(_ bytes: Bytes, codePage: UInt32?) -> String where Bytes.Element == UInt8 {
        return withBuffer(bytes) { buffer in
            codePage.flatMap { decode(buffer, codePage: $0) } ??
                repair(buffer, codePage.flatMap(UnicodeCodePage.init)) ?? decodeUTF8OrWindows1252(buffer)
        }
    }

    /// Decodes bytes in a MIME charset, never failing: if there's no charset, it isn't one this can decode, or the bytes
    /// aren't valid in it, they are read as UTF-8 if they are valid UTF-8, and as Windows-1252 otherwise.
    ///
    /// As in ``decodeLeniently(_:codePage:)``, text in UTF-7, UTF-16 or UTF-32 that isn't valid is decoded in it anyway,
    /// with U+FFFD for what isn't valid.
    public static func decodeLeniently<Bytes: Collection>(_ bytes: Bytes, charset: String?) -> String where Bytes.Element == UInt8 {
        return withBuffer(bytes) { buffer in
            charset.flatMap { decode(buffer, charset: $0) } ??
                repair(buffer, charset.flatMap { unicodeCodePage(charset: Charsets.normalize($0)) }) ?? decodeUTF8OrWindows1252(buffer)
        }
    }

    /// Decodes bytes as Windows-1252, which never fails: it defines all but five bytes, and those five (0x81, 0x8D,
    /// 0x8F, 0x90 and 0x9D) decode as the C1 control characters, as Windows decodes them.
    public static func decodeWindows1252<Bytes: Collection>(_ bytes: Bytes) -> String where Bytes.Element == UInt8 {
        return withBuffer(bytes) { SingleByte.windows1252.decode($0)! }
    }

    private static let ascii: UInt32 = 20127

    /// Calls `body` with the bytes in contiguous memory, copying them only if they aren't already: the decoders work on
    /// buffers so that they needn't be specialized for each caller's collection to be fast.
    private static func withBuffer<Bytes: Collection, Result>(_ bytes: Bytes, _ body: (UnsafeBufferPointer<UInt8>) -> Result) -> Result
        where Bytes.Element == UInt8 {
        if let result = bytes.withContiguousStorageIfAvailable(body) {
            return result
        }
        return Array(bytes).withUnsafeBufferPointer(body)
    }

    private static func decode(_ bytes: UnsafeBufferPointer<UInt8>, codePage: UInt32) -> String? {
        // Most text in email and messages is ASCII, which every code page but these decodes as itself.
        if isASCII(bytes) {
            switch codePage {
            case 65000, 1200, 1201, 12000, 12001:
                break // UTF-7 and UTF-16 and UTF-32
            case 50220, 50221, 50222, 50225:
                break // ISO-2022, whose ESC, SO and SI bytes switch character sets
            default:
                return isSupported(codePage: codePage) ? String(decoding: bytes, as: UTF8.self) : nil
            }
        }

        if let singleByte = SingleByte.codePages[codePage] {
            return singleByte.decode(bytes)
        }
        if let unicode = UnicodeCodePage(codePage) {
            return unicode.decode(bytes)
        }
        if codePage == ascii {
            return bytes.allSatisfy({ $0 < 0x80 }) ? String(decoding: bytes, as: UTF8.self) : nil
        }

        return Platform.decode(bytes, codePage: codePage)
    }

    private static func decode(_ bytes: UnsafeBufferPointer<UInt8>, charset: String) -> String? {
        if let codePage = Charsets.codePages[charset] {
            return decode(bytes, codePage: codePage)
        }
        let name = Charsets.normalize(charset)
        if let codePage = Charsets.codePages[name] {
            return decode(bytes, codePage: codePage)
        }
        return UnicodeCodePage(unmarked: name)?.decode(bytes)
    }

    /// Whether every byte is below 0x80, checked eight at a time.
    private static func isASCII(_ bytes: UnsafeBufferPointer<UInt8>) -> Bool {
        guard let base = bytes.baseAddress else {
            return true
        }
        let raw = UnsafeRawPointer(base)
        var offset = 0
        while offset + 8 <= bytes.count {
            if raw.loadUnaligned(fromByteOffset: offset, as: UInt64.self) & 0x8080_8080_8080_8080 != 0 {
                return false
            }
            offset += 8
        }
        while offset < bytes.count {
            if bytes[offset] >= 0x80 {
                return false
            }
            offset += 1
        }
        return true
    }

    private static func unicodeCodePage(charset name: String) -> UnicodeCodePage? {
        return Charsets.codePages[name].flatMap(UnicodeCodePage.init) ?? UnicodeCodePage(unmarked: name)
    }

    /// The bytes decoded in a UTF-7, UTF-16 or UTF-32 code page with U+FFFD for what isn't valid, or nil for others.
    private static func repair(_ bytes: UnsafeBufferPointer<UInt8>, _ unicode: UnicodeCodePage?) -> String? {
        guard let unicode = unicode, unicode.repairsWhenLenient else {
            return nil
        }
        return unicode.decode(bytes, repairing: true)
    }

    private static func decodeUTF8OrWindows1252(_ bytes: UnsafeBufferPointer<UInt8>) -> String {
        return UnicodeCodePage.utf8.decode(bytes) ?? SingleByte.windows1252.decode(bytes)!
    }
}
