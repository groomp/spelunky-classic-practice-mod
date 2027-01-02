function scrRandomizerBossPool(_includeOlmec = false) {
    // debug: RANDOMIZER mod - the "boss tier" used by scrInitLevel.gml's
    // enemy sweep for two special cases: (1) a slot that was originally
    // oHawkman gets forced to one of these (non-Olmec, per request), and
    // (2) a slot that was originally one of these bosses can ALSO become
    // oOlmec (_includeOlmec=true) - those spawn spots are roomy enough for
    // his much bigger 62x64 collision box, unlike a typical small enemy's
    // spot (see scrRandomizerEnemyPool()'s own comment on why he's
    // excluded from the general pool entirely)
    var _bosses = [oYetiKing, oAlienBoss, oTombLord];
    if (_includeOlmec) return array_concat(_bosses, [oOlmec]);
    return _bosses;
}
