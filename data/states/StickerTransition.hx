import funkin.backend.MusicBeatTransition;
import funkin.backend.utils.FunkinParentDisabler;
import haxe.io.Path;
import flixel.util.FlxSignal1;
import funkin.savedata.FunkinSave;

static var _______________st__icke___r_______Trans___Da_t______________________a = [
	/*
		{
			// timing is based on array index
			image: 'sticker-set-1/bfSticker1'
			x: 69,
			y: 420,
			angle: 3
		}
	 */
];

var grpStickers = new FlxSpriteGroup();

var set = {
	stickers: {}
}

var soundKeys = [
	for (i in Paths.getFolderContent('sounds/stickers/', true))
		Paths.sound(Path.withoutExtension(StringTools.replace(i, 'sounds/', '')))
];

var sounds = [];
var _stickerSet = null;
var onStickerSpawn = new FlxSignal1();

function create(e) {
	_stickerSet = PlayState.SONG?.meta?.customValues?.stickers ?? getDefault();
	set = Json.parse(Assets.getText(Paths.json('stickerpacks/' + _stickerSet)));

	for (i in soundKeys) {
		// trace(i);
		var snd = FlxG.sound.load(i);
		sounds.push(snd);
		FlxG.sound.list.remove(snd);
	}

	if (e.transOut) {
		_______________st__icke___r_______Trans___Da_t______________________a = [];
		fillStickers();
	}
	add(grpStickers);
	makeStickers(e.transOut);

	e.cancel();

	// kill itself
	if (!e.transOut) {
		MusicBeatTransition.script = '';
	}
}

function postCreate(e) {
	if (members[0] is FunkinParentDisabler) {
		for (s in members[0].__sounds) {
			s.play();
		}
	}
}

// TODO: automate this maybe??
function getDefault() {
	var s = 'bf';
	var u = '';
	if (currentUI == 'mnh') u = '-mnh';
	if (PlayState.difficulty.toLowerCase() == 'pico') s = 'pico';
	
	return s + u;
}

function getStickers(set) {
	final res = [];
	var chosenChars:Array<String> = set.stickerPacks.all; // TODO: make it changeable
	if (FunkinSave.getSongHighscore('weird-song', 'normal').score <= 0) chosenChars.remove('josephine');
	for (s in chosenChars) {
		var poop = Reflect.field(set.stickers, s);
		if (poop == null) {
			FlxG.log.warn('"$s" is missing from the stickers obj yo');
			continue;
		}
		if (poop is Int) {
			for (i in 0...poop) {
				res.push('stickers/' + (set?.folder ?? _stickerSet) + '/${s}Sticker${i + 1}');
			}
		} else if (poop is Array) {
			res = res.concat(poop);
		} else if (poop is String) {
			res.push(poop);
		}
	}
	return res;
}

function fillStickers() {
	var xPos:Float = -500;
	var yPos:Float = -100;
	var interval:Int = FlxG.random.int(70, 100);
	var __stickers = getStickers(set);
	while (xPos <= FlxG.width + 500) {
		var stickerPath = FlxG.random.getObject(__stickers);

		xPos += (FlxG.width / interval);
		yPos = FlxG.random.int(0, FlxG.height);

		_______________st__icke___r_______Trans___Da_t______________________a.push({
			image: stickerPath,
			x: xPos,
			y: yPos,
			angle: FlxG.random.int(-60, 70),
			scale: FlxG.random.float(0.97, 1.02)
		});
	}

	FlxG.random.shuffle(_______________st__icke___r_______Trans___Da_t______________________a);

	var last = CoolUtil.last(_______________st__icke___r_______Trans___Da_t______________________a);
	last.x = FlxG.width * 0.5;
	last.y = FlxG.height * 0.5;
	last.angle = 0;
	last.scale = 1;
}

function makeStickers(o) {
	var out = o;
	var total = _______________st__icke___r_______Trans___Da_t______________________a.length - 1;
	for (k => i in _______________st__icke___r_______Trans___Da_t______________________a) {
		var sticker = new FunkinSprite();
		sticker.loadSprite(Paths.image(i.image));
		sticker.updateHitbox();
		sticker.setPosition(i.x, i.y);
		sticker.x -= sticker.frameWidth * 0.5;
		sticker.y -= sticker.frameHeight * 0.5;
		sticker.antialiasing = true;
		sticker.visible = !out;
		grpStickers.add(sticker);

		sticker.angle = i.angle;

		if (sticker.visible) {
			sticker.scale.x = sticker.scale.y = i.scale;
		}

		new FlxTimer().start(Math.max(k / total, 0.001), (_) -> {
			sticker.visible = !sticker.visible;
			// KILL
			new FlxTimer().start(1 / 24, (__) -> {
				sticker.scale.x = sticker.scale.y = i.scale;
			});
			var sound = FlxG.random.getObject(sounds);
			sound.pan = (i.x - FlxG.width * 0.5) / (FlxG.width * 0.6);
			sound.play();

			onStickerSpawn.dispatch(sticker);
		});
	}
	new FlxTimer().start(2, (_) -> {
		finish();
	});
}

function onFinish(e) {
	if (!e.cancelled) {
		e.cancel();

		if (newState != null)
			FlxG.switchState(newState);
		else close();

		transitionScript.call('onPostFinish');
	}
}
