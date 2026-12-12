import std;
import doc_xml from "..";

fn main() {
    let s = "<r><a/>x&amp;y</r>"; var c = doc_xml::Cursor { .. }; var e = doc_xml::Element { .. };
    for i in 4 { assert(doc_xml::next_element(c, s, e)); if i == 2 { assert(s[e.start..e.end] == "x&amp;y"); } }
    assert(doc_xml::complete(c, s));
    var t = doc_xml::Cursor { .. }; assert(!doc_xml::next_element(t, "<!DOCTYPE x>", e) && t.offset == 0);
    print("E2E OK");
}
