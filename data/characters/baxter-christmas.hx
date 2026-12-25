if (PlayState.instance == null) {
	return disableScript();
}

var __cancelSing = false;
var rand = 3;

final FUCK_ARRAYS_I_HATE_ARRAYS = [];

function postCreate() {
	this.animation.onFinish.add((a) -> {
		__cancelSing = false;
	});
}

function onPlayAnim(e) {
	if (e.animName == 'dodge') {
		FUCK_ARRAYS_I_HATE_ARRAYS[0] = rand;
		rand = FlxG.random.int(1, 3, FUCK_ARRAYS_I_HATE_ARRAYS);
		e.animName = 'dodge' + Std.string(rand);
		__cancelSing = true;
	}
}

function onPlaySingAnim(e) {
	if (__cancelSing) e.cancel();
}

var lastDodgeTime = null;
function onDodgeHit(e) {
	if (!e.data.dodge.strumLine.characters.contains(this)) return;
	lastDodgeTime = e.data.dodge.time;
}

function onCharacterNoteHit(e) {
	if (!__cancelSing || lastDodgeTime == null || e.note.isSustainNote) return;
	if (Math.abs(lastDodgeTime - e.note.strumTime) >= Conductor.stepCrochet * 2) __cancelSing = false;
}