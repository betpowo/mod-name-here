if (PlayState.instance == null) {
	return disableScript();
}

var useAltUp = false;
var rand = 0;
final FUCK_ARRAYS_I_HATE_ARRAYS = [];

function onPlayAnim(e) {
	if (e.animName == 'throwing') {
		FUCK_ARRAYS_I_HATE_ARRAYS[0] = rand;
		rand = FlxG.random.int(1, 2, FUCK_ARRAYS_I_HATE_ARRAYS);
		e.animName = 'throwing' + Std.string(rand);
	}
}
function playSingAnimUnsafe(e) {
	if (e.direction == 2) {
		e.animName += '-' + (useAltUp ? '2' : '1');
	}
}
var lastDirection = -1;
function onCharacterNoteHit(e) {
	if (e.note.isSustainNote) return;
	useAltUp = lastDirection == 3;
	lastDirection = e.direction;
}

function onDance(e) {
	useAltUp = false;
	lastDirection = -1;
}