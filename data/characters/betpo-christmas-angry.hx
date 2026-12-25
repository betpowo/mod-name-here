if (PlayState.instance == null) {
	return disableScript();
}

var useAltUp = false;
var useAltRight = false;

function playSingAnimUnsafe(e) {
	if (e.direction == 3) {
		e.animName += '-' + (useAltRight ? '2' : '1');
	}
	if (e.direction == 2) {
		e.animName += '-' + (useAltUp ? '2' : '1');
	}
}
var lastDirection = -1;
function onCharacterNoteHit(e) {
	if (e.note.isSustainNote) return;
	useAltRight = useAltUp || lastDirection == 0;
	useAltUp = lastDirection % 2 == 1; // 1 or 3
	lastDirection = e.direction;
}

function onDance(e) {
	useAltRight = false;
	useAltUp = false;
	lastDirection = -1;
}