namespace doc_xml;

import std;

let XML_NAME_LUT: u8[256] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0,
    0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 3,
    0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
];

struct Cursor { offset: i64 = 0, depth: i64 = 0, names: u8[..63][32] = [default<u8[..63]>(); 32], root: bool = false }
struct Element { name: u8[..63] = "", kind: i64 = 0, start: i64 = 0, end: i64 = 0 }
inline fn name_ok(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 63 || (XML_NAME_LUT[s[0] as i64] & 2) == 0 { return false; }
    for j in 1..s.len { if XML_NAME_LUT[s[j] as i64] == 0 { return false; } }
    return true;
}
inline fn next_element(c: Cursor&, s: const u8[:], e: Element&) -> bool {
    let sn = s.len;
    if c.offset < 0 || c.offset >= sn { return false; }
    let pos = c.offset;
    if s[pos] != '<' {
        var end = pos; while end < sn && s[end] != '<' { end += 1; }
        if c.depth == 0 && trim(s[pos..end]).len > 0 { return false; }
        e = Element { "", 3, pos, end }; c.offset = end; return true;
    }
    var gt = pos + 1; while gt < sn && s[gt] != '>' { gt += 1; }
    if gt >= sn || gt == pos + 1 { return false; }
    let a = s[pos + 1..gt];
    let close = a[0] == '/'; let empty = a[a.len - 1] == '/';
    if close && empty { return false; }
    let name = trim(a[(if close { 1 } else { 0 })..(if empty { a.len - 1 } else { a.len })]);
    if !name_ok(name) { return false; }
    if close { if c.depth == 0 || c.names[c.depth - 1][..] != name { return false; } c.depth -= 1; }
    else {
        if c.depth >= 32 || (c.depth == 0 && c.root) { return false; }
        c.root = true; if !empty { c.names[c.depth & 31] = name; c.depth += 1; }
    }
    c.offset = gt + 1; e = Element { name, if close { 2 } else if empty { 1 } else { 0 }, pos, c.offset }; return true;
}
inline fn reset(c: Cursor&) { c.offset = 0; c.depth = 0; c.root = false; }
inline fn complete(c: Cursor&, s: const u8[:]) -> bool { return c.offset == s.len && c.depth == 0 && c.root; }
inline fn xml_diagnostic(c: Cursor&) -> u8[>..] { return str("byte ", c.offset, " depth ", c.depth); }

fn validate(s: const u8[:]) -> bool {
    var c = Cursor { .. }; var e = Element { .. };
    while c.offset < s.len { if !next_element(c, s, e) { return false; } }
    return complete(c, s);
}

fn count_elements(s: const u8[:]) -> i64 {
    var c = Cursor { .. }; var e = Element { .. }; var n: i64 = 0;
    while c.offset < s.len { if !next_element(c, s, e) { return -1; } n += 1; }
    return if complete(c, s) { n } else { -1 };
}

fn unescape_text(s: const u8[:], out: u8[>..]&) -> bool {
    var i: i64 = 0; let n = s.len;
    while i < n {
        if s[i] == '&' {
            if i + 4 < n && s[i..i + 5] == "&amp;" { out.push('&'); i += 5; continue; }
            if i + 3 < n && s[i..i + 4] == "&lt;" { out.push('<'); i += 4; continue; }
            if i + 3 < n && s[i..i + 4] == "&gt;" { out.push('>'); i += 4; continue; }
            if i + 5 < n && s[i..i + 6] == "&quot;" { out.push('"'); i += 6; continue; }
            if i + 5 < n && s[i..i + 6] == "&apos;" { out.push('\''); i += 6; continue; }
            return false;
        }
        out.push(s[i]); i += 1;
    }
    return true;
}
