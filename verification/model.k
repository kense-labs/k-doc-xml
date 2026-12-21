import std;
import doc_xml from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { let s = str("<a", i / 8, "></a", i % 8, ">"); var c = doc_xml::Cursor { .. }; var e = doc_xml::Element { .. };
        assert(doc_xml::next_element(c, s, e)); let ok = doc_xml::next_element(c, s, e);
        law(i, i / 8 == i % 8, ok, if ok { doc_xml::complete(c, s) && e.kind == 2 } else { c.offset == 4 && c.depth == 1 && e.kind == 0 }); }
    var u: u8[>..] = [];
    let uok = doc_xml::unescape_text("x&amp;y&lt;z&gt;", u);
    law(64, true, doc_xml::validate("<r><a/>x&amp;y</r>"), doc_xml::count_elements("<r><a/>x&amp;y</r>") == 4 && uok && u == "x&y<z>");
}
