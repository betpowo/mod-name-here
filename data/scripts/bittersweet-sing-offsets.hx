if (debugMode) {
	disableScript();
	return;
}
var curOffsetX = 0;
var curOffsetY = 0;
var lastDirHit = -1;
function onPostCharacterNoteHit(e) {
	if (!e.cancelled && !e.animCancelled) {
		if (!e.note.isSustainNote || lastDirHit != e.note.strumID) {
			final shit = FlxMath.fastSinCos(FlxG.random.int(-90, 90));
			curOffsetX = shit.cos * FlxG.random.float(1, 5);
			curOffsetY = shit.sin * FlxG.random.float(1, 5);
		}
		this.offset.x += curOffsetX;
		this.offset.y += curOffsetY;
		lastDirHit = e.note.strumID;
	}
}