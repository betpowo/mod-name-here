if (debugMode) {
	disableScript();
	return;
}
function onCharacterNoteHit(e) {
	if (!e.note.isSustainNote) return;
	if (!e.cancelled && !e.animCancelled) {
		for (i in e.characters) {
			if (i == this) {
				i.lastHit = Conductor.songPosition;
				continue;
			}
			i.playSingAnim(e.direction, e.animSuffix, 'SING', true);
		}
		e.animCancelled = true;
	}
}