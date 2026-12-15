# CodePages

Decodes text in Windows code pages and MIME charsets in Swift, giving the same text on every platform.

Old Windows files and email store text in code pages: MAPI's PidTagMessageCodepage, RTF's `\ansicpg`, TNEF's attOemCodepage, and the `charset` of a MIME part. Foundation decodes most of them on Apple platforms but few on Linux, and its tables for some are out of date. CodePages decodes them the same way everywhere.

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/hughbe/CodePages", from: "1.0.0"),
],
targets: [
    .target(name: "MyTarget", dependencies: ["CodePages"]),
]
```

It needs Swift 5.9 or later, and builds in the Swift 6 language mode with Swift 6.

## Usage

```swift
import CodePages

CodePages.decode(bytes, codePage: 1250)            // String?, nil if the bytes aren't valid in the code page
CodePages.decode(bytes, charset: "iso-8859-2")     // the same, by MIME charset name, ignoring case
CodePages.isSupported(codePage: 932)
CodePages.isMultiByte(codePage: 1200)              // false: UTF-16 can't be the code page of NUL-terminated 8-bit text
CodePages.codePage(charset: "Shift_JIS")           // 932

// Never fails: the code page or charset if it decodes the bytes, otherwise UTF-8 if they are valid UTF-8, otherwise
// Windows-1252, which decodes any bytes. Text in UTF-7, UTF-16 or UTF-32 that isn't valid is decoded in it anyway, with
// U+FFFD for what isn't valid, since no other code page reads it sensibly.
CodePages.decodeLeniently(bytes, codePage: messageCodePage)
CodePages.decodeLeniently(bytes, charset: contentType.charset)
CodePages.decodeWindows1252(bytes)
```

## What it decodes, and how

| Code pages | Decoded by |
|---|---|
| Single-byte: Windows-874 and 1250 to 1258, ISO 8859-1 to 8859-16, KOI8-R and KOI8-U, Mac Roman and Mac Cyrillic, DOS 437, 850, 852 and 866 | Built-in tables, the same on every platform |
| UTF-8 (65001), UTF-16 (1200, 1201), UTF-32 (12000, 12001) and ASCII (20127) | The Swift standard library |
| UTF-7 (65000) | Built in ([RFC 2152](https://www.rfc-editor.org/rfc/rfc2152)) |
| Multi-byte: Shift JIS (932), GBK (936), Korean (949), Big5 (950), EUC-JP (20932, 51932), EUC-CN (51936), EUC-KR (51949), ISO-2022-JP (50220 to 50222), ISO-2022-KR (50225) and GB18030 (54936) | Foundation on Apple platforms, the C library's iconv on Linux |

Only code pages that every platform decodes, and decodes alike, are decoded at all, so text never decodes on one platform and fails on another. Johab (1361) is left out for that reason: Foundation can't decode it.

The single-byte tables follow the [WHATWG Encoding Standard](https://encoding.spec.whatwg.org/), which records what Windows and browsers do. So the bytes that Windows-1252 and its relatives leave undefined decode as the C1 control characters, as Windows decodes them, and Windows-1252 decodes any bytes. Where the standard has no table (the DOS code pages 437, 850 and 852, and ISO 8859-9), the tables come from the Unicode Consortium's, as Python's codecs give them. `Scripts/generate_tables.py` writes the tables from the standard's index files.

Charset names follow the standard's labels too: `us-ascii` and `iso-8859-1` are read as Windows-1252, their superset, as mail readers and browsers read them, since text labelled with them often uses Windows-1252's curly quotes and dashes. `utf-16` and `utf-32` without a byte order mark are big-endian ([RFC 2781](https://www.rfc-editor.org/rfc/rfc2781)). Charsets that no code page here decodes, such as HZ, aren't decoded, again so that every platform gives the same text.

## Testing

`swift test` tests the decoders for the platform. On macOS, to test the iconv decoder that Linux uses:

```bash
swift test -Xswiftc -DCODEPAGES_ICONV -Xlinker -liconv
```

CI runs both on macOS, and the tests on Linux with Swift 5.9 and the latest Swift.
