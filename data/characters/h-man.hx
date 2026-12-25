var ts = this;
var trackedBPM:Float = 0;

function postCreate() {
	ts.playAnim('idle-still', true, 'LOCK');
	bah(Conductor.bpm);
}

function bah(bpm) {
	// trace('bleh ' + bpm);
	ts.animation._animations.get('idle').frameRate = 1 / (0.5 * (60 / bpm));
}

function onPlayAnim(e) {
	if (e.animName == 'idle') {
		e.startingFrame = FlxG.random.int(0, ts.animation._animations.get('idle').numFrames);
		if (trackedBPM != Conductor.bpm) {
			bah(trackedBPM = Conductor.bpm);
		}
	}
}