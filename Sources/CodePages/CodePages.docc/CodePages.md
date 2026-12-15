# ``CodePages``

Decode text in Windows code pages and MIME charsets, the same way on every platform.

## Overview

Old Windows files and email store text in code pages: MAPI's PidTagMessageCodepage, RTF's `\ansicpg`, TNEF's attOemCodepage and the `charset` of a MIME part. ``CodePages/CodePages`` decodes them.

```swift
CodePages.decode(bytes, codePage: 1250)
CodePages.decode(bytes, charset: "iso-8859-2")
CodePages.decodeLeniently(bytes, codePage: messageCodePage)
```

Single-byte code pages are decoded from built-in tables that follow the WHATWG Encoding Standard, so they give the same text everywhere. Multi-byte code pages, such as Shift JIS and GBK, are decoded by Foundation on Apple platforms and by iconv on Linux.

## Topics

### Decoding

- ``CodePages/CodePages``
