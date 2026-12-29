#!/usr/bin/env bash
# Run after test-object-guest.sh on its disposable local replica.
set -euo pipefail
owner=$(dfx identity get-principal)
create_track() {
  local id="$1" visibility="$2"
  dfx canister call backend createTrack "(record {
    id = \"$id\"; name = \"$id\"; description = \"ACL fixture\";
    length = 1.0; elevation = 0.0; duration = 1.0;
    startime = 1; isPublic = $visibility; groupId = opt \"acl-group\";
    trackfile = record { fileType = \"gpx\"; url = \"\" };
    startPoint = record { latitude = 0.0; longitude = 0.0 };
    trackType = variant { hike }
  })" | grep -q 'ok'
}
create_track acl-visible true
create_track acl-hidden false
check_access() {
  dfx canister call backend getTrack '("acl-hidden")' --query | grep -q acl-hidden
  for identity in anonymous unrelated; do
    dfx --identity "$identity" canister call backend getTrack '("acl-hidden")' --query | grep -q null
    dfx --identity "$identity" canister call backend getTrack '("acl-visible")' --query | grep -q acl-visible
    for filter in "user = principal \"$owner\"" 'group = "acl-group"'; do
      args="(variant { $filter }, 0, 1)"
      dfx canister call backend getTracks "$args" --query | grep -q acl-hidden
      dfx --identity "$identity" canister call backend getTracks "$args" --query | grep -q acl-visible
      rows=$(dfx --identity "$identity" canister call backend getTracks "(variant { $filter }, 0, 100)" --query)
      [[ "$rows" != *acl-hidden* ]]
    done
  done
}
check_access
dfx canister install backend --mode upgrade --wasm-memory-persistence keep
check_access
