import openfl.ui.Mouse;
import funkin.backend.chart.Chart;
var cam = new FlxCamera();
var bgAlpha = 0;
var phoneGroup = new FlxSpriteGroup();

function col2rgba(col) {
	return [
		((col >> 16) & 0xff) / 255,
		((col >> 8) & 0xff) / 255,
		((col >> 0) & 0xff) / 255,
		1
	];
}

var level = data.week;
final MAX_TITLE_WIDTH = 425;
var timeElapsed = 0;

function create() {
	Mouse.cursor = 'arrow';
	FlxG.cameras.add(cam, false);
	cameras = [cam];

	add(phoneGroup);

	var levelColor = CoolUtil.getColorFromDynamic(level.color);

	phoneBG = new FunkinSprite();
	phoneBG.loadSprite(Paths.image('menus/storymenu/phoneBG'));
	phoneBG.y = -10;
	phoneGroup.add(phoneBG);

	import Date;
	var d = Date.now();
	timeText = new FunkinText(100, 70);
	timeText.text = d.getHours() + ':' + (d.getMinutes() < 10 ? '0' : '') + d.getMinutes();
	timeText.size = 28;
	timeText.font = Paths.font('sillyfont.ttf');
	timeText.antialiasing = true;
	timeText.borderColor = timeText.color = 0xFF3f0048;
	timeText.borderSize = 0.5;
	timeText._defaultFormat.letterSpacing = 4;
	timeText.updateDefaultFormat();
	phoneGroup.add(timeText);

	titleText = new Alphabet(190, 180, translate('mnh.story.names.' + level.id, null, level.name), 'silly');
	var tgm = new CustomShader('gradientMap');
	var black = toBlue(col2rgba(levelColor));
	black.push(1);
	var white = toGreen(col2rgba(levelColor));
	white.push(1);
	tgm.black = black;
	tgm.white = white;
	tgm.mult = 1;
	titleText.shader = tgm;
	typingEffect = new CustomTypeEffect();
	typingEffect.speed = 1.25;
	typingEffect.interval = 0.05;
	typingEffect.offsetStart = -17;
	var ogOffsetEase = typingEffect.offsetEase;
	typingEffect.offsetEase = (t) -> {
		return FlxEase.expoOut(t / 20);
	}
	typingEffect.addSound('editors/charter/sustainAdd');
	typingEffect.addSound('editors/charter/sustainDelete');
	titleText.scale.set(0.6, 0.6);
	titleText.updateHitbox();
	if ((titleText.textWidth * titleText.scale.x) > MAX_TITLE_WIDTH) {
		titleText.scale.x = titleText.scale.y = MAX_TITLE_WIDTH / titleText.textWidth;
		titleText.updateHitbox();
	}
	titleText.y = 200 - ((titleText.textHeight * titleText.scale.y) * 0.5);
	titleText.visible = false;

	import funkin.menus.ui.effects.WaveEffect;
	wave_effect = new WaveEffect(0, 2, 5);
	wave_effect.speed = 3;
	titleText.effects.push(wave_effect);

	import funkin.savedata.FunkinSave;
	var scoreText = new FunkinText();
	scoreText.fieldWidth = MAX_TITLE_WIDTH + 50;
	scoreText.font = Paths.font('sillyfont.ttf');
	scoreText.size = 30;
	scoreText.text = translate('mnh.story.scoreFormat', [
		StringTools.lpad(Std.string(FunkinSave.getWeekHighscore(level.id, level.diff).score), '0', 10),
		(Math.floor(FunkinSave.getWeekHighscore(level.id, level.diff).accuracy * 10000) / 100)
	]);
	scoreText.setPosition(titleText.x, 230);
	scoreText.antialiasing = true;
	scoreText.color = 0x66cccc;
	scoreText.borderColor = 0xFFccffff;
	phoneGroup.add(scoreText);
	phoneGroup.add(titleText);

	location = new FunkinSprite();
	location.loadSprite(Paths.image('menus/storymenu/phoneUI'));
	location.addAnim('idle', 'location', 8, true);
	location.playAnim('idle', true);
	location.updateHitbox();
	location.setPosition(85, 160);
	phoneGroup.add(location);
	location.shader = new CustomShader('rgbPalette');
	var rgb = col2rgba(levelColor);
	location.shader.r = rgb;
	location.shader.g = toGreen(rgb.copy());
	location.shader.b = toBlue(rgb.copy());
	location.shader.mult = 1;
	location.antialiasing = true;

	var songs = level.songs.copy();

	for (k => i in songs) {
		if (i.hide) continue;
		var meta = Chart.loadChartMeta(i.name, level.diff);
		var square = new FunkinSprite();
		square.loadSprite(Paths.image('menus/storymenu/phoneUI'));
		square.addAnim('idle', 'song-icon-' + FlxG.random.int(1, 7), 8, true);
		square.playAnim('idle', true);
		square.updateHitbox();
		square.setPosition(90, 310 + (70 * k));
		square.shader = new CustomShader('rgbPalette');
		var songColor = CoolUtil.getColorFromDynamic(meta.color);
		var rgb = col2rgba(songColor);
		square.shader.r = rgb;
		square.shader.g = toGreen(rgb.copy());
		square.shader.b = toBlue(rgb.copy());
		square.shader.mult = 1;
		square.antialiasing = true;

		var _titleText = new Alphabet(180, square.y + 15, i.displayName ?? meta.displayName, 'silly');
		var gm = new CustomShader('gradientMap');
		var g = square.shader.g.copy();
		g.push(1);
		var b = square.shader.b.copy();
		b.push(1);
		gm.black = g;
		gm.white = b;
		gm.mult = 1;
		_titleText.shader = gm;
		_titleText.scale.set(0.4, 0.4);
		_titleText.updateHitbox();
		if ((_titleText.textWidth * _titleText.scale.x) > MAX_TITLE_WIDTH) {
			_titleText.scale.x = _titleText.scale.y = MAX_TITLE_WIDTH / _titleText.textWidth;
			_titleText.updateHitbox();
		}
		_titleText.y = square.y + 30 - ((_titleText.textHeight * _titleText.scale.y) * 0.5);

		var composerText = new FunkinText();
		composerText.fieldWidth = MAX_TITLE_WIDTH;
		composerText.font = Paths.font('sillyfont.ttf');
		composerText.size = 20;
		composerText.text = (meta?.customValues?.composer ?? 'Unknown').toLowerCase();
		composerText.setPosition(_titleText.x, square.y + 45);
		composerText.antialiasing = true;
		composerText.color = 0x66cccc;
		composerText.borderColor = 0xFFccffff;

		phoneGroup.add(square);
		phoneGroup.add(_titleText);
		phoneGroup.add(composerText);
	}

	noButton = new FunkinSprite();
	noButton.loadSprite(Paths.image('menus/storymenu/phoneButton'));
	noButton.addAnim('idle', 'button', 0, true, null, [0]);
	noButton.addAnim('press', 'button', 24, false);
	noButton.playAnim('idle', true);
	noButton.updateHitbox();
	noButton.setPosition(70, 520);
	noButton.antialiasing = true;
	phoneGroup.add(noButton);
	var gm = new CustomShader('gradientMap');
	gm.black = col2rgba(0x663366);
	gm.white = col2rgba(0xff3366);
	gm.mult = 1;
	noButton.shader = gm;

	yesButton = new FunkinSprite();
	yesButton.loadSprite(Paths.image('menus/storymenu/phoneButton'));
	yesButton.addAnim('idle', 'button', 0, true, null, [0]);
	yesButton.addAnim('press', 'button', 24, false);
	yesButton.playAnim('idle', true);
	yesButton.updateHitbox();
	yesButton.setPosition(phoneBG.width - yesButton.width - 80, 520);
	yesButton.antialiasing = true;
	phoneGroup.add(yesButton);
	var gm = new CustomShader('gradientMap');
	gm.black = col2rgba(0x336699);
	gm.white = col2rgba(0xccff66);
	gm.mult = 1;
	yesButton.shader = gm;

	noText = new Alphabet(noButton.x, noButton.y, translate('mnh.story.nah'), 'silly');
	noText.shader = noButton.shader;
	noText.scale.set(0.7, 0.7);
	noText.updateHitbox();
	phoneGroup.add(noText);

	noText.x += -6 + (noButton.width - (noText.textWidth * noText.scale.x)) * 0.5;
	noText.y += -6 + (noButton.height - (noText.textHeight * noText.scale.y)) * 0.5;

	yesText = new Alphabet(yesButton.x, yesButton.y, translate('mnh.story.yah'), 'silly');
	yesText.shader = yesButton.shader;
	yesText.scale.set(0.7, 0.7);
	yesText.updateHitbox();
	phoneGroup.add(yesText);

	yesText.x += -6 + (yesButton.width - (yesText.textWidth * yesText.scale.x)) * 0.5;
	yesText.y += -6 + (yesButton.height - (yesText.textHeight * yesText.scale.y)) * 0.5;

	FlxG.sound.play(Paths.sound('editors/windowClose')).pitch = 0.85;

	phoneGroup.screenCenter(0x01);
	phoneGroup.y = FlxG.height * 1.5;
	phoneGroup.cameras = [cam];

	FlxG.sound.music.fadeOut(0.3, 0.75);
}

function toGreen(c) {
	return [
		FlxMath.lerp(Math.min(c[0] * 1.25, 1), 1, 0.8),
		FlxMath.lerp(Math.min(c[1] * 1.67, 1), 1, 0.8),
		FlxMath.lerp(Math.min(c[2] * 1.45, 1), 1, 0.8)
	];
}

function toBlue(c) {
	return [c[0] * 0.5, c[1] * 0.3, c[2] * 0.6];
}

var transIn = true;
var transOut = false;
var choice = 0;
var req_cursor = 'arrow';

function update(elapsed) {
	timeElapsed += elapsed;
	bgAlpha = Math.min(bgAlpha + (elapsed * 4 * (transOut ? -1.3 : 1)), 0.6);
	cam.bgColor = FlxColor.fromRGBFloat(0, 0, 0, bgAlpha);
	if (transIn) {
		phoneGroup.y -= 5500 * elapsed;
		if (phoneGroup.y <= FlxG.height - 700) {
			phoneGroup.y = FlxG.height - 700;
			transIn = false;
		}
	} else if (transOut) {
		phoneGroup.acceleration.y = 3000 - (choice * 1000);
		if (phoneGroup.y >= FlxG.height + 100) {
			close();
			if (choice == 1) {
				import funkin.backend.MusicBeatTransition;
				MusicBeatTransition.script = 'data/states/StickerTransitionBlack';
				PlayState.loadWeek(level, level.diff);
				FlxG.switchState(new PlayState());
			}
		}
	} else {
		phoneGroup.y = lerp(phoneGroup.y, FlxG.height - 680, 0.1);
		if (!titleText.visible) {
			titleText.visible = true;
			titleText.effects.push(typingEffect);
		}
	}
	req_cursor = 'arrow';
	var mouse = touchPos(FlxG.mouse);
	if (Math.abs(mouse.x - (FlxG.width / 2)) < 300 && mouse.y > 500 && choice == 0) {
		if (FlxG.mouse.justPressed) {
			if (mouse.x > (FlxG.width / 2)) {
				choice = 1;
			} else {
				choice = -1;
			}
		}
		req_cursor = 'button';
	}
}

var actioned = false;

function postUpdate(elapsed) {
	if (timeElapsed > 0.3) {
		if (controls.BACK && choice == 0)
			choice = -1;
		if (controls.ACCEPT && choice == 0)
			choice = 1;
	}
	if (choice == -1 && !actioned) {
		transOut = true;
		CoolUtil.playMenuSFX(2);
		if (data.onClose != null)
			data.onClose();
		FlxG.state.persistentUpdate = true;
		actioned = true;
		FlxG.sound.music.fadeIn(0.3, FlxG.sound.music.volume);
		noButton.playAnim('press');
	} else if (choice == 1 && !actioned) {
		var sfx = CoolUtil.playMenuSFX(1);
		FlxG.sound.list.remove(sfx);
		sfx.persist = true;
		actioned = true;
		yesButton.playAnim('press');
		transOut = true;
		timeElapsed = 0;
		FlxTween.tween(FlxG.sound.music, {pitch: 0}, 0.3);
	}
	if (Mouse.cursor != req_cursor) {
		Mouse.cursor = req_cursor;
	}
}

function destroy() {
	if (FlxG.cameras.list.indexOf(cam) != -1)
		FlxG.cameras.remove(cam);
}

import funkin.menus.ui.effects.RegionEffect;

class CustomTypeEffect extends funkin.menus.ui.effects.RegionEffect {
	public var interval:Float = 0.075;

	var lastIndex:Int = -1;

	// These let you make the text do a cool fade in when it appears.
	public var alphaStart:Float = 1;
	public var alphaEase:EaseFunction = FlxEase.quadOut;
	// More stuff for fade in, this adds a y offset.
	public var offsetStart:Float = 0.0;
	public var offsetEase:EaseFunction = FlxEase.quadOut;
	// Funny noises. You just kinda `effect.addSound(PATH)` and boom.
	public var sounds:Array<flixel.sound.FlxSound> = [];
	public var randomSound:Bool = true; // do them in order or play a random one.

	var curSound:Int = -1;

	public function new() {
		super();
	}

	override function modify(index:Int, lineIndex:Int, renderData:AlphabetRenderData):Void {
		if (effectTime < interval * index) {
			renderData.alpha = 0.0;
			return;
		}

		if (index > lastIndex && sounds.length > 0) {
			lastIndex = index;
			curSound = (randomSound) ? FlxG.random.int(0, sounds.length - 1) : (curSound + 1) % sounds.length;
			sounds[curSound].time = 0;
			sounds[curSound].play();
		}

		var scale = Math.min((effectTime - interval * index) / interval, 1 / (interval)); // this line is the only change
		renderData.alpha *= FlxMath.lerp(alphaStart, 1.0, alphaEase(scale));
		renderData.offsetY += offsetStart * (1.0 - offsetEase(scale));
	}

	public function addSound(path:String) {
		sounds.push(FlxG.sound.load(Paths.sound(path)));
	}

	public function clearSounds() {
		sounds.splice(0, sounds.length);
	}

	public function resetTimer() {
		// mainly for sound playing.
		effectTime = 0;
		lastIndex = -1;
		curSound = -1;
	}
}
