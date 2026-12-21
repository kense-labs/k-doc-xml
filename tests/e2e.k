import std;
import doc_xml from "..";

fn main() {
    let s = "<r><a/>x&amp;y</r>"; var c = doc_xml::Cursor { .. }; var e = doc_xml::Element { .. };
    for i in 4 { assert(doc_xml::next_element(c, s, e)); if i == 2 { assert(s[e.start..e.end] == "x&amp;y"); } }
    assert(doc_xml::complete(c, s));
    var t = doc_xml::Cursor { .. }; assert(!doc_xml::next_element(t, "<!DOCTYPE x>", e) && t.offset == 0);
    assert(doc_xml::validate(s) && !doc_xml::validate("<a></b>"));
    assert(doc_xml::count_elements(s) == 4 && doc_xml::count_elements("<a>") == -1);
    doc_xml::reset(c); assert(c.offset == 0 && c.depth == 0 && !c.root);
    var u: u8[>..] = [];
    assert(doc_xml::unescape_text("x&amp;y&lt;z&gt;&quot;&apos;", u) && u == "x&y<z>\"'");
    assert(!doc_xml::unescape_text("bad&unknown;", u));
    print("E2E OK");
}
