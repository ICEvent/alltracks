import Access "../src/backend/trackAccess";
import Principal "mo:base/Principal";

let anonymous = Principal.fromText("2vxsx-fae");
let owner = Principal.fromText("rrkah-fqaaa-aaaaa-aaaaq-cai");
let other = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
let hidden = { isPublic = false; createdBy = owner; groupId = ?"group" };
let published = { hidden with isPublic = true };
assert Access.visible(owner, hidden);
assert not Access.visible(anonymous, hidden);
assert not Access.visible(other, hidden);
assert not Access.visible(anonymous, { hidden with createdBy = anonymous });
assert Access.visible(owner, published);
assert Access.visible(other, published);
assert Access.visible(anonymous, published);
