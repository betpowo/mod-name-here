import FlxSoundFilter;
import funkin.backend.utils.NativeAPI;

var t:FlxSound;
var crochet102;
var textGroup:FlxSpriteGroup;

function create() {

	FlxG.camera.bgColor = 0xFF000000;
	CoolUtil.playMusic('./${Main.pathBack}assets/music/freakyMenu.ogg');
	crochet102 = Conductor.crochet;
	t = FlxG.sound.music;
	t.pitch = 1;

	filter = new FlxSoundFilter(t);
    add(filter); //add so the filter will be destroyed automatically by the state (or destroy manually when not needed)
	
	import   effects.FlxSoundChorusEffect;
	var effect = new FlxSoundChorusEffect();
	filter.addEffect(effect);
	effect.depth = 0.3;
	effect.delay = 0.1;
	effect.phase = 54;

	import   effects.FlxSoundReverbEffect;
	var effect = new FlxSoundReverbEffect();
	filter.addEffect(effect);
	effect.decayTime = 1.2;
	effect.decayHFRatio = 0.25;
	effect.gain = 0.0;
	reverbEffect = effect;

	textGroup = new FlxSpriteGroup();
	add(textGroup);
}
var waitTime = 2;
var timer = 0;
var stupid = 0;
var fakeBeats = 0;
var startTimer = false;
function update(elapsed) {
	timer += elapsed;
	var e = elapsed * Math.min(71, timer * timer) * 7172;
	if (t != null && t.playing) {
		if (FlxG.random.bool(e * (1 / 7171))) {
			t.pitch = FlxG.random.float(0.717, 1.717);
		}
		if (fakeBeats >= 16) {
			t.pitch = FlxMath.bound(t.pitch - elapsed * FlxG.random.float(-0.1, 0.3), 0.1, 2.2);
		}
		if (FlxG.random.bool(e * (1 / 717))) {
			t.time = FlxMath.bound(t.time + Conductor.stepCrochet * FlxG.random.float(-2, 2), Conductor.stepCrochet, t.length - Conductor.stepCrochet);
		}
		if (waitTime < 0 && t.playing) {
			reverbEffect.decayTime = 0;
			t.stop();
			filter.destroy();
			t.destroy();
			FlxG.camera.visible = false;
			PlayState.loadSong('fword', PlayState.difficulty, null, false, false);
			FlxG.switchState(new PlayState());
		}
		stupid += elapsed;
		if (stupid > (crochet102 * 0.001)) {
			stupid = 0;
			fakeBeats += 1;
			fakeBeatHit(fakeBeats);
		}
	}
	if (startTimer) {
		waitTime -= elapsed;
	}
}

function fakeBeatHit(b) {
	if (b > 15) {
		showLine([for (i in 4...(4 + (b-13) * 3)) corruptRandomTr()]);
	}
	switch (b) {
		case 1:
			showLine(['ninjamuffin99', 'phantomArcade', 'kawaisprite', 'evilsk8er']);
		case 3:
			showLine([corrupt('ninjamuffin99', true), corrupt('phantomArcade', true), 'kawaisprite', 'evilsk8er', 'present']);
		case 4:
			showLine([]);
		case 5:
			showLine(['In association', 'with']);
		case 7:
			showLine([corrupt('In association', true), 'with', '################################################']);
		case 8:
			showLine([]);
		case 9:
			textGroup.blend = BlendMode.ADD; // make text blend together
			showLine([Std.string(FlxG.camera)]);
		case 10:
			showLine([Std.string(FlxG.camera), Std.string(timer)]);
		case 11:
			showLine([corrupt(Std.string(FlxG.camera)), Std.string(crochet102), Std.string(t.time)]);
		case 12:
			textGroup.moves = true;
			FlxTween.tween(textGroup.velocity, {y: -100}, 3);
			showLine([getRandomTr(), Std.string(fakeBeats), Std.string(t.time), translate('optionsTree.appearance-desc')]);
		case 13:
			showLine(['Friday']);
			FlxTween.tween(reverbEffect, {gain: 1.7}, 17);
		case 14:
			showLine([corrupt('Friday', true), 'Night', corruptRandomTr()]);
		case 15:
			FlxTween.tween(reverbEffect, {decayTime: 17}, 7);
			showLine([corrupt('Friday', true), corrupt('#####', true), corruptRandomTr(), corrupt("FunkinFunkinFunkin", true), corruptRandomTr()]);

		case 16 | 19:
			NativeAPI.showMessageBox('Error', 'Null Object Reference', 0x0);

		case 24:
			NativeAPI.showMessageBox(' ', 'Null Object Reference', 0x0);

		case 26:
			NativeAPI.showMessageBox(' ', ' ', 0x0);

		case 29:
			NativeAPI.showMessageBox(' ', corrupt('Hey...?'), 0x0);

		case 32:
			NativeAPI.showMessageBox(' ', 'Hey, Player?', 0x0);
			NativeAPI.showMessageBox(' ', 'You seem to have forgotten about the deal.', 0x0);

		case 37:
			NativeAPI.showMessageBox(' ', "Don't worry, I got you.", 0x0);
			NativeAPI.showMessageBox(' ', 'I just needed to remind you.', 0x0);

		case 39:
			NativeAPI.showMessageBox(' ', "I'll bring you back to where you were before,", 0x0);
			NativeAPI.showMessageBox(' ', '    so you can finish the job.', 0x0);

		case 44:
			NativeAPI.showMessageBox(' ', 'Do not fail me, player.', 0x0);
			startTimer = true;
	}
}

function corruptRandomTr(?noN) {
	noN ??= false;
	return corrupt(Std.string(getRandomTr()), noN);
}

function corrupt(s, ?noN) {
	noN ??= false;
	var og = s.split('');
	var i = 0;
	while (i < og.length) {
		if (FlxG.random.bool(25)) og[i] = String.fromCharCode(FlxG.random.int(32, 64));
		if (!noN && FlxG.random.bool(6)) og[i] = '\n';
		i += 1;
	}
	return og.join('');
}

function getRandomTr() {
	return TranslationUtil.stringMap[FlxG.random.getObject(TranslationUtil.stringMap.keys().array)];
}

function showLine(a) {
	var index = 0;
	while (index < Math.max(a.length, textGroup.members.length)) {
		var alp = textGroup.members[index];
		if (alp == null) {
			alp = new Alphabet(0, (textGroup.members.length * 60) + 200, a[index], 'bold');
			textGroup.add(alp);
		} else {
			if (alp.text != a[index]) alp.text = a[index];
		}
		alp.blend = textGroup.blend;
		alp.alignment = 1;
		alp.screenCenter(0x01);
		alp.x = Math.floor(alp.x);
		if (index >= a.length) {
			textGroup.remove(alp, true);
			alp.destroy();
		} else index += 1;
	}
}