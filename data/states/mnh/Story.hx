import funkin.backend.chart.Chart;
import openfl.ui.Mouse;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import flixel.FlxObject;
import flixel.util.FlxSort;
import funkin.backend.utils.XMLUtil;
import FlxSoundFilter;
import Xml;
var weeks = [
	/*{
		id: "-",
		name: "parse failed!",
		icons: ['dad'],
		diff: 'normal',
		songs: [{
			name: 'question-mark',
			displayName: '(error here)',
			hide: false
		}],
		color: 0xb20069,
		x: 720,
		y: 360
	}*/
];

var camOverlay:FlxCamera = new FlxCamera();
var cameraTracker:FlxObject = new FlxObject(0, 0, 0, 0);
var iconGroup = new FlxSpriteGroup();
var levelGroup = new FlxSpriteGroup();
var stageGroup = new FlxSpriteGroup();
var npcGroup = new FlxSpriteGroup();

var npcArrow = new FunkinSprite(0, 0, Paths.image('menus/storymenu/npc-arrow'));
npcArrow.addAnim('idle', 'npc arrow', 12, true);
npcArrow.playAnim('idle', true);
npcArrow.antialiasing = true;
npcArrow.alpha = 0;

var curSelected = -1;
var solids = [];
var containers = [];
var iconHitboxThatIHate = new FlxObject(0, 0, 50, 50);
var distortedMusic;

function create() {
	loadXMLs();

	FlxG.camera.bgColor = 0xff717199;
	FlxG.cameras.add(camOverlay, false);
	camOverlay.bgColor = 0x00000000;
	cameraTracker.x = iconX;
	cameraTracker.y = iconY;
	FlxG.camera.follow(cameraTracker, null, 0.07);

	fuck = new Alphabet(25, 25, translate('mnh.story.title'), 'silly');
	add(fuck).camera = camOverlay;
	var gm = new CustomShader('gradientMap');
	gm.black = getRGBArray(0xff3f0048);
	gm.white = getRGBArray(0xfff1f7ff);
	gm.mult = 1;
	fuck.shader = gm;
	import funkin.menus.ui.effects.WaveEffect;
	effect = new WaveEffect(0, 4, 2);
	effect.speed = 2;
	fuck.effects.push(effect);
	fuck.scale.set(0.7, 0.7);
	fuck.updateHitbox();

	backButton = new FunkinSprite();
	backButton.loadSprite(Paths.image('menus/storymenu/back'));
	backButton.setPosition(FlxG.width - backButton.width - 20, 20);
	backButton.moves = false;
	backButton.antialiasing = true;
	add(backButton).camera = camOverlay;

	var warn = new Alphabet(25, 85, translate('mnh.story.bottomText'), 'silly');
	add(warn).camera = camOverlay;
	warn.scale.set(0.25, 0.25);
	warn.updateHitbox();
	warn.screenCenter();
	warn.y = FlxG.height - 70;
	warn.alpha = 0.6;
	FlxTween.tween(warn, {alpha: 0}, 4, {ease: FlxEase.sineIn, startDelay: 3});

	add(stageGroup);
	add(npcGroup);
	add(iconGroup);
	add(levelGroup);
	add(npcArrow);

	icon = makeIcon('baxter');
	icon.setPosition(iconX, iconY);

	var addY = 0;
	var addAngle = 0;
	icon.onDraw = (i) -> {
		var bounce = Math.sin(Conductor.curBeatFloat * Math.PI * 2);
		addY = (isMoving ? Math.abs(bounce * 20 * moveAccel) : lerp(addY, 0, 0.3));
		addAngle = (isMoving ? (bounce * 6 * moveAccel) : lerp(addAngle, 0, 0.15));
		var shadow = i.extra.get('shadow');
		if (shadow != null) {
			shadow.setGraphicSize((icon.width * icon.scale.x) - (addY * 0.9), (25 - (addY * 0.25)));
			shadow.updateHitbox();
			shadow.setPosition(iconX - (shadow.width * 0.5), iconY + 25 + (addY * 0.125));
		}
		i.frameOffset.y += addY;
		i.angle += addAngle;
		if (shadow != null)
			shadow.draw();
		i.draw();
		i.angle -= addAngle;
		i.frameOffset.y -= addY;
	}

	for (i in weeks) {
		makeLevel(i);
	}

	npcGroup.scrollFactor.set(1, 1);

	// for (i in solids) {
	//	Collisions.solids.push(i);
	// }

	importScript('data/scripts/forceFPSshadow');

	CoolUtil.playMenuSong();
	distortedMusic = FlxG.sound.load(Paths.music('freakyMenu'));
	distortedMusic.looped = true;
	distortedMusic.volume = 0;
	distortedMusic.pitch = 2;
	distortedMusic.play();

	filter = new FlxSoundFilter(distortedMusic);
    filter.filterType = FlxSoundFilterType.BANDPASS;
    filter.gainLF = 1.3;
	filter.gainHF = 0.2;
    add(filter); //add so the filter will be destroyed automatically by the state (or destroy manually when not needed)
	
	/*import   effects.FlxSoundChorusEffect;
	var effect = new FlxSoundChorusEffect();
	filter.addEffect(effect);
	effect.depth = 25;
	effect.delay = 0.5;
	effect.phase = 50;*/

	import   effects.FlxSoundDistortionEffect;
	var effect = new FlxSoundDistortionEffect();
	filter.addEffect(effect);
	effect.edge = 6;
	effect.gain = 500;
	effect.eqBandwidth = 10000;
	effect.eqCenter = 10400;
	//distortEffect = effect;

	import   effects.FlxSoundReverbEffect;
	var effect = new FlxSoundReverbEffect();
	filter.addEffect(effect);
	effect.decayTime = 3;
	effect.decayHFRatio = 0.25;
	reverbEffect = effect;

	FlxG.sound.music.pitch = 1; // ???
	// trace('\n'+weeks.join('\n'));

	iconHitboxThatIHate.setPosition(iconX - (iconHitboxThatIHate.width * 0.5), iconY - (iconHitboxThatIHate.height * 0.5));
}

var shadowShader = new CustomShader('engine/circleProfilePicture');

function makeIcon(b) {
	final scl = 0.6;
	var i = new HealthIcon(b);
	i.scrollFactor.set(1, 1);
	i.scale.x *= scl;
	i.scale.y *= scl;
	i.defaultScale *= scl;
	i.updateHitbox();
	i.offset.subtractPoint(i.extraOffsets);
	i.offset.add(i.extraOffsets.x * scl, i.extraOffsets.y * scl);
	i.origin.add(i.extraOffsets.x, i.extraOffsets.y);
	i.bump = () -> {
		var iconScale = 1.1;
		i.scale.set(i.defaultScale * iconScale, i.defaultScale * iconScale);
	}
	i.updateBump = () -> {
		var iconLerp = 0.17;
		i.scale.set(lerp(i.scale.x, i.defaultScale, iconLerp), lerp(i.scale.y, i.defaultScale, iconLerp));
	}
	var shadow = new FlxSprite();
	shadow.makeGraphic(32, 32, 0xffffffff);
	shadow.moves = false;
	shadow.antialiasing = true;
	shadow.colorTransform.color = 0xffffff;
	shadow.blend = BlendMode.SUBTRACT;
	shadow.alpha = 0.75;
	shadow.shader = shadowShader;
	i.onDraw = (i) -> {
		shadow.setGraphicSize((i.width * i.scale.x), 25);
		shadow.updateHitbox();
		shadow.setPosition(i.x + ((i.width - shadow.width) * 0.5), i.y + (i.height * 0.5) + 25);
		shadow.draw();
		i.draw();
	}

	i.extra.set('shadow', shadow);
	i.extra.set('hovered', false);
	iconGroup.add(i);
	return i;
}

var iconX = 640;
var iconY = 360;
var moveDegrees = 0;
var moveSpeed = 300;
var moveAccel = 0;
var isMoving = false;
var canMove = true;
final MIN_LENGTH = 66;
var accepted = false;
var curNPC = null;

function doDistortion(elapsed) {
	final m = distortedMusic;
	if (FlxG.random.bool(elapsed * 71)) reverbEffect.decayTime = FlxMath.lerp(1.2, 7.17, Math.pow(FlxG.random.float(0.0, 1.0), 3));
	if (FlxG.random.bool(elapsed * 71)) reverbEffect.decayHFRatio = Math.pow(FlxG.random.float(0.1, 0.7), 3);
	if (FlxG.random.bool(elapsed * 71)) reverbEffect.gainHF = Math.pow(FlxG.random.float(0.0, 0.8), 3);
	if (FlxG.random.bool(elapsed * 20)) m.volume = FlxG.random.float(0.0, 3.14) * Options.volumeMusic;
	if (FlxG.random.bool(elapsed * 80)) m.pitch = Math.max(m.pitch + FlxG.random.float(-0.4, 0.5), 0.4);
	if (FlxG.random.bool(elapsed * 50)) m.pitch = FlxG.random.float(0.4, 1.25);
	if (FlxG.random.bool(elapsed * 17)) m.time = Conductor.songPosition;
	if (FlxG.random.bool(elapsed * 17)) m.time = CoolUtil.bound(m.time + FlxG.random.int(-6000, 3000), 0, m.length - 500);
	if (FlxG.random.bool(elapsed * 17)) m.time = FlxG.random.int(0, Conductor.stepCrochet * 32);
}
final frick_you = [];
function update(elapsed) {
	var req_cursor = 'arrow';
	effect.effectTime = Conductor.songPosition * 0.001 * effect.speed;
	accepted = controls.ACCEPT;
	var last_isMoving = isMoving;
	isMoving = enableControls && FlxG.mouse.pressed;
	curSelected = -1;
	iconGroup.sort(FlxSort.byY);
	iconGroup.forEach((i) -> {
		i.updateBump();
	});
	levelGroup.forEach((l) -> {
		var handler = l.members[0];
		var popup = handler.extra.get('popup');

		var dx = l.x - iconX;
		var dy = l.y - iconY;
		var length = Math.sqrt((dx * dx) + (dy * dy));
		var iconAmount = handler.extra.get('icons')?.length ?? 1;
		var hovering = length <= (MIN_LENGTH * 1.5) + ((iconAmount - 1) * 20);
		var isLocked = handler.extra.get('locked') != null;
		var data = handler.extra.get('data');

		popup.alpha = lerp(popup.alpha, ((length <= (MIN_LENGTH * 2.5)) ? 1 : 0), 0.3);
		popup.effects[0].intensityX = lerp(popup.effects[0].intensityX, (hovering ? (isLocked ? FlxG.random.float(-10, 10) : 0) : 0), (isLocked && hovering) ? 0.5 : 0.05);
		popup.effects[0].intensityY = lerp(popup.effects[0].intensityY, (hovering ? (isLocked ? FlxG.random.float(-10, 10) : 3) : 0), (isLocked && hovering) ? 0.5 : 0.05);
		popup.y = lerp(popup.y, l.y + (hovering ? -100 : -80), 0.1);

		if (hovering && isLocked) {
			popup.effects[0].effectTime += FlxG.random.float(-60, 60) * Math.pow(FlxG.elapsed, 2);
		}

		if (handler.extra.get('icons') != null) {
			for (i in handler.extra.get('icons')) {
				i.extra.set('hovered', hovering);
			}
		}

		if (handler.extra.get('hovering') != hovering) {
			handler.extra.set('hovering', hovering);
			popup.shader.black = getRGBArray((hovering ? (isLocked ? data.color : 0xf1f7ff) : 0x3f0048) + 0xff000000);
			popup.shader.white = getRGBArray((hovering ? (isLocked ? 0x3f0048 : data.color) : 0xf1f7ff) + 0xff000000);

			if (hovering) {
				CoolUtil.playMenuSFX(0, 0.8).pitch = FlxG.random.float(1, 1.25);
			}
		}

		if (isLocked) {
			var lock = handler.extra.get('locked');
			lock.setPosition(l.x + FlxG.random.float(-1, 1), l.y + FlxG.random.float(-1, 1));
			lock.x -= lock.width * 0.5; lock.y -= lock.height * 0.5;
		}

		var mdx = l.x - FlxG.mouse.x;
		var mdy = l.y - FlxG.mouse.y;
		var mlength = Math.sqrt((mdx * mdx) + (mdy * mdy));
		if (hovering) {
			curSelected = data.ID;
			if (mlength < MIN_LENGTH) {
				req_cursor = 'button';
				accepted = accepted || FlxG.mouse.justPressed;
			}
		}
	});
	for (n in npcGroup.members) {
		var dx = n.extra['data'].x - iconX;
		var dy = n.extra['data'].y - iconY;
		var length = Math.sqrt((dx * dx) + (dy * dy));

		var mdx = n.extra['data'].x - FlxG.mouse.x;
		var mdy = n.extra['data'].y - FlxG.mouse.y;
		var mlength = Math.sqrt((mdx * mdx) + (mdy * mdy));
		if (length <= MIN_LENGTH * 2) {
			curSelected = -2;
			curNPC = n;
			if (mlength <= MIN_LENGTH * 2) {
				req_cursor = 'button';
				accepted = accepted || FlxG.mouse.justPressed;
			}
			break;
		}
	};

	if (curNPC != null) {
		npcArrow.x = lerp(npcArrow.x, curNPC.extra['data'].x - npcArrow.width * 0.5, 0.1);
		npcArrow.y = lerp(npcArrow.y, curNPC.extra['data'].y - npcArrow.height - 50, 0.1);
	}
	npcArrow.alpha = lerp(npcArrow.alpha, ((curSelected == -2) && enableControls) ? 1 : 0, 0.2);
	if (npcArrow.alpha < 0.005) {
		npcArrow.x = iconX - npcArrow.width * 0.5;
		npcArrow.y = iconY - npcArrow.height - 50;
	}

	var isLocked = (curSelected > -1 && weeks[curSelected].locked);
	distortedMusic.volume = lerp(distortedMusic.volume, (isLocked ? 1.2 : 0) * Options.volumeMusic, 0.04);
	FlxG.sound.music.volume = lerp(FlxG.sound.music.volume, (isLocked ? 0 : 1) * (enableControls ? 1 : 0.6), 0.04);
	if (isLocked) {
		doDistortion(elapsed * 3);
	}

	var dx = FlxG.mouse.x - iconX;
	var dy = FlxG.mouse.y - iconY;
	var angleTo = Math.atan2(dy, dx);
	var length = Math.sqrt((dx * dx) + (dy * dy));
	moveSpeed = FlxMath.bound(150 + (length - MIN_LENGTH) * 2, 150, 350);
	if (!enableControls || Math.abs(length) < MIN_LENGTH)
		isMoving = false;

	if (enableControls && (controls.LEFT || controls.DOWN || controls.UP || controls.RIGHT)) {
		isMoving = true;
		angleTo = 0;
		moveSpeed = 300;
		if (controls.UP) {
			angleTo = -90;
			if (controls.LEFT)
				angleTo -= 45;
			if (controls.RIGHT)
				angleTo += 45;
		} else if (controls.DOWN) {
			angleTo = 90;
			if (controls.LEFT)
				angleTo += 45;
			if (controls.RIGHT)
				angleTo -= 45;
		} else if (controls.LEFT)
			angleTo = 180;
		else if (controls.RIGHT)
			angleTo = 0;
		angleTo *= (Math.PI / 180); // not doing allat
	}
	if (!canMove)
		isMoving = false;
	if (isMoving) {
		moveDegrees = angleTo;
		icon.flipX = Math.abs(moveDegrees) < ((Math.PI * 0.7) / 2);
	}

	moveAccel = lerp(moveAccel, (isMoving ? 1 : 0), 0.15);
	iconHitboxThatIHate.x += (moveSpeed * moveAccel) * elapsed * FlxMath.fastCos(moveDegrees);
	iconHitboxThatIHate.y += (moveSpeed * moveAccel) * elapsed * FlxMath.fastSin(moveDegrees);
	for (i in solids) {
		FunkinAABB.collision(iconHitboxThatIHate, i, false, frick_you);
	}
	// unstable, dont use yet
	for (i in containers) {
		FunkinAABB.contain(iconHitboxThatIHate, i, false, frick_you);
	}
	iconX = iconHitboxThatIHate.x + (iconHitboxThatIHate.width * 0.5);
	iconY = iconHitboxThatIHate.y + (iconHitboxThatIHate.height * 0.5);
	icon.setPosition(iconX - (icon.width * 0.5), iconY - (icon.height * 0.5));

	cameraTracker.setPosition(lerp(cameraTracker.x, iconX, 0.6), lerp(cameraTracker.y, iconY, 0.6));
	if (coolZoom) {
		cameraTracker.setPosition(curNPC.extra['data'].x, curNPC.extra['data'].y);
	} else if (!mobile) {
		camera.targetOffset.set(((FlxG.mouse.x - (camera.width * 0.5)) * 0.01), ((FlxG.mouse.y - (camera.height * 0.5)) * 0.01));
	}

	camera.zoom = lerp(camera.zoom, coolZoom ? 1.2 : 1, 0.06);

	if (Mouse.cursor != req_cursor) {
		Mouse.cursor = req_cursor;
	}

	if (last_isMoving != isMoving) {
		if (isMoving)
			playWalk();
	}

	if (lockedShader != null) getRGBArray(FlxColor.fromHSB(Conductor.curBeatFloat * 60, 0.5, 1), true, lockedShader.data.r.value);
}

var walkSFX = FlxG.sound.load(Paths.sound('story-walk'), 0.7);

function stepHit() {
	if (!(isMoving && curStep % 2 == 0))
		return;
	playWalk();
}

function playWalk() {
	walkSFX.play(true);
	walkSFX.pitch = FlxG.random.float(0.9, 1.6);
}

function beatHit(b) {
	iconGroup.forEach((i) -> {
		if (i.extra.get('hovered'))
			i.bump();
	});
	if (curSelected >= 0) {
		var curLevelGroup = levelGroup.members[curSelected];
		if (curLevelGroup.members[0].extra.get('locked') == null && curLevelGroup.members[0].extra.get('hovering')) {
			curLevelGroup.members[0].extra.get('popup').effects[0].intensityY += 4;
			curLevelGroup.members[0].extra.get('popup').effects[0].intensityX += 2;
		}
	}
}
var enableControls:Bool = true;
var coolZoom:Bool = false;
function postUpdate(elapsed) {
	if (!enableControls) return;
	var back = controls.BACK || FlxG.mouse.justPressedRight;
	var mouse = touchPos(FlxG.mouse);
	if (FlxG.mouse.justPressed && mouse.x >= (backButton.x - 30) && mouse.y <= (backButton.y + backButton.height + 30)) {
		back = true;
	}
	mouse.put();
	if (back && !accepted) {
		FlxG.switchState(new MainMenuState());
		persistentUpdate = false;
		Mouse.cursor = 'arrow';
	}
	if (accepted) {
		if (curSelected == -1) {
			accepted = false;
			return;
		}
		// npc
		if (curSelected == -2) {
			accepted = false;
			enableControls = false;
			persistentUpdate = true;
			coolZoom = true;
			for (i in [fuck, backButton]) {
				FlxTween.cancelTweensOf(i);
				FlxTween.tween(i, {alpha: 0}, 0.1);
			}
			openSubState(new ModSubState('mnh/StoryDialogue', {
				npc: curNPC,
				onClose: () -> {
					enableControls = true;
					coolZoom = false;
					for (i in [fuck, backButton]) {
						FlxTween.cancelTweensOf(i);
						FlxTween.tween(i, {alpha: 1}, 0.5);
					}
				}
			}));
			return;
		}
		if (weeks[curSelected].locked) {
			CoolUtil.playMenuSFX(2);
			FlxG.camera.shake(3 / FlxG.camera.width, 0.23);
			accepted = false;
			return;
		}
		canMove = false;
		persistentUpdate = false;
		openSubState(new ModSubState('mnh/StorySelect', {
			week: weeks[curSelected],
			onClose: () -> {
				accepted = false;
				canMove = true;
			}
		}));
	}
}

import funkin.backend.assets.ModsFolder;
function loadXMLs() {
	var _weeks = CoolUtil.coolTextFile(Paths.txt('weeks/weeks/LIB_' + ModsFolder.currentModFolder));

	for (k => v in _weeks) {
		var week = null;
		try {
			week = Xml.parse(Assets.getText(Paths.xml('weeks/weeks/' + v))).firstElement();
		} catch (e:Dynamic) {
			trace('Error while parsing ' + v + '.xml: ' + Std.string(e));
		}
		if (week == null)
			continue;
		//////////////////////////////////////
		var songs = [];
		var spritesNode = null;
		for (song in week.elementsNamed('song')) {
			var name = StringTools.trim(song.firstChild().nodeValue);
			if (name == "") {
				trace('lol! name is empty');
				continue;
			}
			if (week.get('prefix') != null) name = week.get('prefix') + name;
			songs.push({
				name: name,
				displayName: song.get('displayName'),
				hide: (song.get('hide') ?? 'false') == "true"
			});
		}

		for (bleh in week.elementsNamed('sprites')) {
			if (spritesNode != null) {
				trace('already parsed sprites! breaking...');
				break;
			}
			spritesNode = bleh;
		}

		var data = {
			id: v,
			name: week.get('name') ?? v,
			songs: songs,
			icons: (week.get('icon')?.split(',')) ?? ['face'],
			x: Std.parseFloat(week.get('x')) ?? 150,
			y: Std.parseFloat(week.get('y')) ?? 150,
			color: CoolUtil.getColorFromDynamic(week.get('bgColor') ?? '#717171'),
			diff: week.get('difficulties'),
			ID: weeks.length,
			locked: k > 1, // TODO: actual unlocking
			spritesNode: spritesNode
		};
		// ??
		if (week.get('hide') != "true")
			weeks.push(data);
	}
}

final ICON_SEPARATION = 80;
var lockedShader = null;
function makeLevel(l) {
	var group = new FlxSpriteGroup();
	var popup = new Alphabet(0, 0, l.locked ? 'null' : translate('mnh.story.names.' + l.id, null, l.name), 'silly');
	var effect = new WaveEffect(0, 0, 5);
	effect.speed = 7;
	popup.effects.push(effect);
	var gm = new CustomShader('gradientMap');
	gm.black = getRGBArray(0x3f0048);
	gm.white = getRGBArray(0xf1f7ff);
	gm.mult = 1;
	popup.shader = gm;

	var handler = new FunkinSprite();
	group.add(handler);
	group.add(popup);

	handler.visible = false;
	popup.scale.set(0.5, 0.5);
	popup.updateHitbox();
	popup.setPosition(popup.width * -0.5, -80);
	if (!l.locked) {
		var icons = [for (i in l.icons) makeIcon(i)];
		for (k => i in icons) {
			i.setPosition(l.x - (i.width * 0.5), l.y - (i.height * 0.5)); // will reposition them
			i.x += k * ICON_SEPARATION;
			i.x += (ICON_SEPARATION / 2) - (ICON_SEPARATION * (icons.length / 2));
		}
		handler.extra.set('icons', icons);
		handler.extra.set('locked', null);
	} else {
		var lock = new FunkinSprite();
		lock.loadSprite(Paths.image('menus/storymenu/locked'));
		lock.addAnim('idle', 'locked_icon', 12, true);
		lock.playAnim('idle', true);
		lock.updateHitbox();
		lock.antialiasing = true;
		if (lockedShader == null) {
			lockedShader = new CustomShader('rgbPalette');
			lockedShader.mult = 1;
			lockedShader.b = getRGBArray(0x3f0048);
			lockedShader.g = getRGBArray(0xf1f7ff);
			lockedShader.r = getRGBArray(0xff6666);
		}
		lock.shader = lockedShader;
		group.add(lock);
		handler.extra.set('locked', lock);
	}
	levelGroup.add(group);

	handler.extra.set('data', l);
	handler.extra.set('popup', popup);
	handler.extra.set('hovering', false);

	var thisStageGroup = null;
	var hitboxIndex = -1;
	var contIndex = -1;
	var spriteIndex = -1;
	var npcIndex = -1;
	var sprites = ['' => null];
	if (l.spritesNode != null) {
		thisStageGroup = new FlxSpriteGroup();
		for (node in l.spritesNode.elements()) {
			if (shouldIgnoreNode(node)) continue;
			switch (node.nodeName) {
				case "hitbox":
					hitboxIndex++;
					var hitbox = new FlxObject(0, 0, 0, 0);
					sprites.set(node.get('name') ?? ('hitbox_' + hitboxIndex), hitbox);
					hitbox.setPosition(node.get('x') ?? 0, node.get('y') ?? 0);
					hitbox.setSize(node.get('width') ?? 0, node.get('height') ?? 0);
					hitbox.angle = node.get('angle') ?? 0;
					solids.push(hitbox);
					makeSolidHitbox(thisStageGroup, hitbox, 0x33ff0000);
					hitbox.x += l.x;
					hitbox.y += l.y;
				case "container":
					contIndex++;
					var hitbox = new FlxObject(0, 0, 0, 0);
					sprites.set(node.get('name') ?? ('cont_' + contIndex), hitbox);
					hitbox.setPosition(node.get('x') ?? 0, node.get('y') ?? 0);
					hitbox.setSize(node.get('width') ?? 0, node.get('height') ?? 0);
					hitbox.angle = node.get('angle') ?? 0;
					containers.push(hitbox);
					makeSolidHitbox(thisStageGroup, hitbox, 0x330000ff);
					hitbox.x += l.x;
					hitbox.y += l.y;
				case "sprite":
					spriteIndex++;
					var sprite:Dynamic = XMLUtil.createSpriteFromXML(node, node.get('parentFolder') ?? ('menus/storymenu/locations/' + l.id + '/'));
					if (sprite != null) {
						sprite.x -= sprite.width * 0.5;
						sprite.y -= sprite.height * 0.5;
						for (e in node.elementsNamed('property'))
							XMLUtil.applyXMLProperty(sprite, e);
						sprites.set(StringTools.replace(node.get('name') ?? node.get('sprite') ?? 'sprite_' + spriteIndex, '-', '_'), sprite);

						// because adding to a group resets its scrollFactor
						sprite.extra.set('scrollX', sprite.scrollFactor.x);
						sprite.extra.set('scrollY', sprite.scrollFactor.y);
						thisStageGroup.add(sprite);
					}
				case "npc":
					npcIndex++;
					var snode = node.elementsNamed('sprite').array[0];
					var hnode = node.elementsNamed('hitbox').array[0];
					var npc:Dynamic = XMLUtil.createSpriteFromXML(snode, snode.get('parentFolder') ?? ('menus/storymenu/npcs/'));
					if (npc != null) {
						npc.x += l.x + Std.parseInt(node.get('x')); npc.y += l.y + Std.parseInt(node.get('y'));
						npc.x -= npc.width * 0.5;
						npc.y -= npc.height * 0.5;
						for (e in snode.elementsNamed('property'))
							XMLUtil.applyXMLProperty(npc, e);
						sprites.set(StringTools.replace(node.get('name') ?? 'npc_' + spriteIndex, '-', '_'), npc);
						npcGroup.add(npc);

						npc.extra['data'] = {
							x: (l.x + Std.parseInt(node.get('x'))),
							y: (l.y + Std.parseInt(node.get('y'))),
							parent: l,
							node: node
						};
						npc.scrollFactor.set(1, 1);
					}
					if (hnode != null) {
						hitboxIndex++;
						var hitbox = new FlxObject(0, 0, 0, 0);
						sprites.set(hnode.get('name') ?? ('hitbox_' + hitboxIndex), hitbox);
						hitbox.setPosition(hnode.get('x') ?? 0, hnode.get('y') ?? 0);
						hitbox.setSize(hnode.get('width') ?? 0, hnode.get('height') ?? 0);
						hitbox.angle = hnode.get('angle') ?? 0;
						solids.push(hitbox);
						hitbox.x += npc.extra['data'].x;
						hitbox.y += npc.extra['data'].y;
						makeSolidHitbox(this, hitbox, 0x3300ff00);
					}
				case "exec":
					filename = l.id;
					for (k => e in Script.getDefaultVariables()) {
						set(k, e);
					}
					set('trace', trace);
					set('this', thisStageGroup);
					set('__interp__', interp);
					set('level', l);
					for (k => e in sprites) {
						set(k, e);
					}
					exec(StringTools.trim(node.firstChild().nodeValue));
			}
		}
		group.insert(1, thisStageGroup);
	}
	group.setPosition(l.x, l.y);

	if (thisStageGroup != null) {
		group.remove(thisStageGroup, true);
		thisStageGroup.setPosition(l.x, l.y);
		if ((l.spritesNode.get('back') ?? 'false') == "true")
			stageGroup.insert(0, thisStageGroup);
		else
			stageGroup.add(thisStageGroup);
	}

	for (k => i in sprites) {
		if (i == null || !(i is FlxSprite))
			continue;
		i.scrollFactor.set(i.extra.get('scrollX'), i.extra.get('scrollY'));
	}

	return group;
}

var showSolidHitboxes = false;
function makeSolidHitbox(thisStageGroup, hitbox, color) {
	if (!showSolidHitboxes) return null;
	var t = new FlxSprite(hitbox.x, hitbox.y).makeSolid(hitbox.width, hitbox.height, color);
	t.angle = hitbox.angle;
	thisStageGroup.add(t);
	return t;
}


import funkin.savedata.FunkinSave;
function shouldIgnoreNode(n) {
	if ((n.get('if') ?? n.get('unless')) == null) return false;
	var __if = n.get('if');
	var __unless = n.get('unless');
	var result = false;

	if ((__if != null) && __processCondition(__if)) result = !result;
	if ((__unless != null) && !__processCondition(__unless)) result = !result;

	return result;
}

function __processCondition(c) {
	var split = c.split('://');
	switch (split[0].toLowerCase()) {
		case 'week':
			return FunkinSave.getWeekHighscore(split[1], split[2] ?? 'normal');
		case 'song':
			return FunkinSave.getSongHighscore(split[1], split[2] ?? 'normal');
	}
	return false;
}

// stolen from UISoftcodedWindow LMFAOOOO
import hscript.Expr;
import hscript.Error;
import hscript.ErrorDef;
import hscript.Interp;
import hscript.Parser;
import funkin.backend.system.Logs;
import funkin.backend.scripting.HScript;
import funkin.backend.scripting.Script;

var parser = HScript.initParser();
var interp = new Interp();

function set(name:String, value:Dynamic) {
	interp.variables.set(name, value);
}

function get(name:String):Dynamic {
	return interp.variables.get(name);
}

function varExists(name:String):Bool {
	return interp.variables.exists(name);
}

function execString(input:String):String {
	if (input == null)
		return null;
	if (input.indexOf("${") == -1)
		return input;
	var text = "";
	while (input.length > 0) {
		var idx = input.indexOf("${");
		if (idx == -1) {
			text += input;
			break;
		}
		text += input.substring(0, idx);
		var ei = input.indexOf("}", idx);
		if (ei == -1) {
			text += input.substring(idx);
			break;
		}
		var block = input.substring(idx + 2, ei);
		text += exec(block);
		input = input.substring(ei + 1);
	}
	return text;
}

function execDefault(code:String, defaultValue:Dynamic):Dynamic {
	return CoolUtil.getDefault(exec(code), defaultValue);
}

function execAtt(el:Access, key:String, ?defaultValue:Dynamic):Dynamic {
	return execDefault(el.getAtt(key), defaultValue);
}

var filename = ''; // ???

function exec(code:String):Dynamic {
	try {
		if (code != null && StringTools.trim(code) != "") {
			var p = parser.parseString(code, filename);
			return interp.execute(p);
		}
	} catch (e:Error) {
		_errorHandler(new Error(ErrorDef.ECustom(e.toString()), 0, 0, filename, e.line));
	}
	return null;
}

function _errorHandler(error:Error) {
	var fileName = error.origin;
	var fn = fileName + ':' + error.line + ': ';
	var err = error.toString();
	if (StringTools.startsWith(err, fn))
		err = err.substr(fn.length);

	Logs.traceColored([Logs.logText(fn, 14), Logs.logText(err, 12)], 2);
}

function callFunc(name:String, args:Array<Dynamic>) {
	if (interp == null)
		return null;
	if (!interp.variables.exists(name))
		return null;

	var func = interp.variables.get(name);
	if (func != null && Reflect.isFunction(func))
		return Reflect.callMethod(null, func, args);

	return null;
}
