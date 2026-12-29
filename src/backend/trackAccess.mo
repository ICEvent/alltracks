import Principal "mo:base/Principal";

module {
  // A group ID is a client-provided label, not a sharing grant.
  public func visible(caller : Principal, track : { isPublic : Bool; createdBy : Principal }) : Bool {
    track.isPublic or (not Principal.isAnonymous(caller) and caller == track.createdBy)
  };
};
