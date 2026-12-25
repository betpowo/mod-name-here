import flixel.FlxObject;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import funkin.backend.system.framerate.Framerate;
import funkin.savedata.FunkinSave;
import funkin.savedata.HighscoreChange;
import funkin.backend.chart.Chart;
import haxe.ds.StringMap;
import openfl.ui.Mouse;
import funkin.menus.ui.effects.WaveEffect;
import funkin.menus.ui.effects.ColorWaveEffect;
import flixel.text.FlxBitmapText;
import flixel.graphics.frames.FlxBitmapFont;
import funkin.backend.system.Control;
import funkin.backend.TurboControls;
import funkin.backend.TurboBasic;

importScript('data/scripts/forceFPSshadow');

var camOverlay = new FlxCamera();
var camUnderlay = new FlxCamera();

var camFollow = new FlxObject(0, 0, 0, 0);
var shit:FunkinSprite;
var songName = new Alphabet(10, 12, 'song display name', 'silly');
var songComp = new Alphabet(10, 12, 'song composer(s)', 'silly');
var score = new Alphabet(10, FlxG.height - 100, '0000000000', 'silly');
var accuracy = new Alphabet(10, FlxG.height - 50, '100%', 'silly');
var rankSpr = new FunkinSprite();
var rankMode;
var variationName;
var stars = new FlxSpriteGroup();
var intendedColor = 0x000000;

// turbo controls, used in options menu, useful for rpeating keys
var leftTurboControl = new TurboControls([Control.LEFT]);
var rightTurboControl = new TurboControls([Control.RIGHT]);
var upTurboControl = new TurboControls([Control.UP]);
var downTurboControl = new TurboControls([Control.DOWN]);
var turboBasics = [leftTurboControl, rightTurboControl, upTurboControl, downTurboControl];

// this is the bg and other graphical pizzazz thats not important
function create() {
	CoolUtil.playMenuSong();
	FlxG.sound.music.pitch = 1; // ???
	FlxG.sound.music.volume = 1;
	FlxG.save.data.coopselection ??= 1;
	FlxG.cameras.insert(camUnderlay, 0, false);

	FlxG.cameras.add(camOverlay, false);
	camOverlay.bgColor = 0;
	camera.bgColor = 0x00000000;

	camera.follow(camFollow, null, 0.06);
	camUnderlay.follow(camFollow, null, 0.06);
	camFollow.screenCenter();

	if (!Options.lowMemoryMode) shit = new FunkinSprite();
	if (shit != null) {
		add(shit);
		shit.makeSolid(FlxG.width * 1.2, FlxG.height * 1.2, -1);
		shit.screenCenter();
		shit.scrollFactor.set(0.1, 0.1);
		shit.shader = new FunkinShader("
		// https://www.shadertoy.com/view/lXXXzS 'Cheap Turbulence' by @XorDev
		// yes this is the one from vs camellia but i couldnt find any other good one so im sorry camellia guys
		// (i edited it dw)
		#pragma header
		uniform float time;
		void main() {
			mat2 stupidMat = mat2(9.0, -4.0, 3.0, 7.0) * 0.125;
			vec2 p = openfl_TextureCoordv * 6.0;
			for (float i = 0.0; i < 10.0; i++)
			{
				p.x += sin(p.y + i + time * 0.3);
				p *= stupidMat;
			}
			vec4 color = sin(p.xyxy * 0.3 + vec4(0.0,1.0,2.0,3.0)) * 0.5 + 0.5;
			//gl_FragColor = color;
			float poop = fract(color.r + color.g + color.b);

			vec3 ogrgb = openfl_ColorMultiplierv.rgb;
			vec3 rgb = vec3(ogrgb);
			rgb -= pow((1.0 - poop) * 2.0, 3.0);
			rgb.r = clamp(rgb.r * 2.0, 0.0, ogrgb.r);
			rgb.g = clamp(rgb.g * 2.0, 0.0, ogrgb.g);
			rgb.b = clamp(rgb.b * 2.0, 0.0, ogrgb.b);

			gl_FragColor = vec4(rgb, 1.0)* openfl_Alphav;
		}
		");
		shit.shader.time = FlxG.random.float(0, 71);
		shit.blend = BlendMode.OVERLAY;
		shit.camera = camUnderlay;
		shit.color = 0x000000;
	}

	add(barTop = new FlxSprite().makeSolid(FlxG.width, Framerate.offset.y = 60, -1));
	barTop.blend = BlendMode.SUBTRACT;
	barTop.alpha = 0.5;
	barTop.camera = camOverlay;

	add(songComp).camera = camOverlay;
	songComp.scale.set(0.4, 0.4);
	songComp.updateHitbox();

	songName.x = FlxG.width - songName.width - songName.x;
	songName.shader = new CustomShader('gradientMap'); // srt wont let me use setColorTransform on alphabet :(
	songName.shader.mult = 1;
	songName.shader.black = [1, 1, 1, 1];
	songName.shader.white = [0, 0, 0, 1];

	add(songName).camera = camOverlay;
	songName.scale.set(0.4, 0.4);
	songName.updateHitbox();

	add(accuracy);
	accuracy.scale.set(0.4, 0.3);
	accuracy.updateHitbox();
	accuracy.screenCenter(0x01);

	add(score);
	score.scale.set(0.6, 0.6);
	score.updateHitbox();
	score.screenCenter(0x01);

	add(rankSpr);
	rankSpr.loadSprite(Paths.image('freeplay/misc'));
	rankSpr.addAnim('ranks', 'ranks', 0, false);
	rankSpr.playAnim('ranks', true);
	rankSpr.updateHitbox();

	rankMode = new FunkinSprite(20, FlxG.height - 120, Paths.image('freeplay/playerlabels'));
	rankMode.animation.addByPrefix('idle', '_mode-labels', 0, true);
	rankMode.animation.play('idle', true);
	rankMode.scale.set(0.7, 0.7);
	rankMode.updateHitbox();
	rankMode.antialiasing = true;
	add(rankMode);

	add(stars);
	for (i in 0...10) {
		var star = new FlxSprite(34 * i, 0);
		star.frames = Paths.getFrames('freeplay/misc');
		star.animation.addByPrefix('idle', 'star0', 12, true);
		star.animation.addByPrefix('idle-ex', 'star extreme', 12, true);
		star.animation.play('idle', true);
		star.updateHitbox();
		stars.add(star);

		star.ID = i + 1;
	}
	stars.scrollFactor.set();
	stars.setPosition(20, FlxG.height - 50);

	var fontLetters:String = "AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz:1234567890!?,.()-Ññ&\"'+[]/#_|;{}><❤";
	variationName = new FlxBitmapText(20, FlxG.height - 80, '???',
		FlxBitmapFont.fromMonospace(Paths.image('results/base/tardlingSpritesheet'), fontLetters, FlxPoint.get(49, 62)));
	variationName.letterSpacing = -15;
	variationName.antialiasing = true;
	add(variationName);

	for (i in [score, accuracy, rankSpr, rankMode, variationName]) i.scrollFactor.set();

	score.effects.push(new WaveEffect(0, 3, 3));
	score.effects.push(new ColorWaveEffect(0x717171, 0x444444, 2));

	camera.addShader(new FunkinShader('
		#pragma header

		void main() {
			vec2 uv = openfl_TextureCoordv;
			vec4 og = flixel_texture2D(bitmap, uv);
			vec4 color = texture2D(bitmap, uv - vec2(0.0, 0.012));
			color.rgb = vec3(0.0);
			color.a *= 0.5;

			gl_FragColor = mix(color, og, og.a);
		}
	'));

	for (basic in turboBasics) {
		basic.delay = 0.4;
		basic.interval = 0.1;
	}

	FlxG.stage.__transparent = false;
}
function updateRank(acc) {
	var real = acc * 100;
	var rank = rankSpr.animation.curAnim;
	rank.curFrame = 0;
	if (real > 0) {
		rank.curFrame = 1; // loss
		if (real >= 69)
			rank.curFrame = 2; // good
		if (real >= 80)
			rank.curFrame = 3; // great
		if (real >= 90)
			rank.curFrame = 4; // excellent
		if (real >= 99)
			rank.curFrame = 5; // perfect
		if (real >= 100)
			rank.curFrame = 6; // perfect+
	}
}
function updateStars(count) {
	for (star in stars.members) {
		if (count > 10) {
			star.animation.play('idle');
			star.offset.set(0, 0);
			star.color = 0xffcc66;
			if (star.ID <= (count - 10)) {
				star.color = -1;
				star.animation.play('idle-ex');
				star.offset.set(3, 14);
			}
		} else {
			star.animation.play('idle');
			star.offset.set(0, 0);
			star.color = 0x003366;
			if (star.ID <= count)
				star.color = 0xffcc66;
		}
	}
}
var curColor = 0x000000;
function postUpdate(elapsed) {
	curColor = FlxColor.interpolate(
		curColor & 0xffffff + 0xff000000,
		intendedColor & 0xffffff + 0xff000000,
		elapsed * 3
	);
	if (shit != null) {
		shit.shader.time = timer;
		shit.color = curColor;
	}
	camUnderlay.bgColor = FlxColor.interpolate(curColor & 0xffffff + 0xff000000, 0xff000000, 0.5);
	var mouse = touchPos(FlxG.mouse);
	camera.targetOffset.set((mouse.x - camera.width) * 0.01, (mouse.y - camera.height) * 0.01);
	// workaround
	if (enableControls) Framerate.offset.y = lerp(Framerate.offset.y, barTop.height, 0.2);
	firstFrame = false;
}
function destroy() {
	Framerate.offset.y = 0;

	for (basic in turboBasics) basic.destroy();
}















// the actual important stuff
var songList;
var songListNames = [];
var songTiles = new FlxSpriteGroup();
var songTileSize = 150;
var songTileSep = 12;
var songTileWrap = 3;
var variation = 'normal';
var variationList = ['normal'];
var curVariation = 0;
var metas = ['normal' => new StringMap()];
var cursor = new FunkinSprite();
var songBG = new FunkinSprite();
var songBGOutline = new FunkinSprite(); // ughhh
var cursorTileX:Int = 0;
var cursorTileY:Int = 0;
var changes = [];
var lockShader = new FunkinShader("
#pragma header
uniform float time = 0;
uniform sampler2D lockTexture;
void main() {
	vec2 oguv = openfl_TextureCoordv;
	vec2 uv = oguv + vec2(cos(time), sin(time)) * 0.1;
	//uv += vec2(cos((uv.x + time) * 12.0), sin((uv.y + time) * 10.0)) * 0.03;
	uv.x += sin((uv.y - uv.x) * 10.0 * sin(uv.y) + time) * 0.2;
	uv.y += cos((uv.x - uv.y) * 10.0 * cos(uv.x) + time) * 0.2;
	gl_FragColor = flixel_texture2D(bitmap, fract(uv));

	vec2 border = vec2(abs(oguv.x - 0.5), abs(oguv.y - 0.5)) * 2.0;
	if (border.x < 0.95 && border.y < 0.95) {
		float gridSize = 18.0;
		vec2 cuv = floor(fract(oguv + time * 0.35) * gridSize) / gridSize;
		float checker = clamp(
			sign(
				sin(
					(cuv.y + cuv.x) * gridSize
				) + cos(
					(cuv.x - cuv.y) * gridSize
				)
			),
		0.0, 1.0);
		vec4 lockThing = texture2D(lockTexture, oguv + vec2(0.0, cos(time * 3.0) * 0.02));
		vec3 mult = openfl_ColorMultiplierv.rgb;
		gl_FragColor.rgb = mix(
			clamp(gl_FragColor.rgb - 0.7 + (checker * 0.3), 0.0, 1.0),
			lockThing.rgb * mat3(
				mult.r, min(mix(mult.r, 1.0, 0.7) * 3.0 - 1.5, 1.0), max(0.0, mult.r - 0.6) * 1.2,
				mult.g, min(mix(mult.g, 1.0, 0.7) * 3.0 - 1.5, 1.0), max(0.0, mult.g - 0.6) * 1.2, 
				mult.b, min(mix(mult.b, 1.0, 0.7) * 3.0 - 1.5, 1.0), max(0.0, mult.b - 0.6) * 1.2
			),
			lockThing.a
		);
	}
}
");
var lockTexture = lockShader.data.lockTexture;
lockTexture.input = Assets.getBitmapData(Paths.image('freeplay/lock'));
lockTexture.filter = 0; // linear
lockShader.time = 0;
function postCreate() {
	add(songBGOutline);
	add(songBG);
	songBGOutline.makeSolid(1, 1, -1);
	songBG.makeSolid(1, 1, -1);
	songBG.color = 0;

	add(cursor);
	add(songTiles);
	songList = loadSongs();
	if (perfectAll()) {
		songList.push({
			name: '!extras/skibidi-sigma-pomni',
			locked: false,
			chars: ['face', 'bf']
		});
	}
	for (o => i in songList) {
		var x = Math.floor(o / songTileWrap);
		var y = o % songTileWrap;
		var def = Chart.loadChartMeta(i.name, null, 'normal', true, false);
		for (j in def.difficulties) {
			final id = j.toLowerCase();
			if (metas.get(id) == null) {
				metas.set(id, new StringMap());
				variationList.push(id);
			}
			try {
				var dat = Chart.loadChartMeta(i.name, null, j, true, false);
				if (dat != null && metas.get(id) != null) {
					metas.get(id).set(i.name, dat);
					if (id != 'normal') {
						def.metas.set(id, dat);
					}
				}
			} catch (e:Dynamic) {
				trace(e);
			}
		}
		var data = metas.get(variation).get(i.name) ?? def;
		var imagePath = Paths.image('freeplay/songs/' + i.name);
		if (!Assets.exists(imagePath)) imagePath = Paths.image('freeplay/defaultImage');
		var a = new FunkinSprite(x * (songTileSize + songTileSep), y * (songTileSize + songTileSep), imagePath);
		a.antialiasing = true;
		a.setGraphicSize(songTileSize, songTileSize);
		a.updateHitbox();
		songTiles.add(a);

		a.name = i.name;
		a.extra['defaultData'] = data;
		a.extra['cursorX'] = x;
		a.extra['cursorY'] = y;
		a.extra['shakeAmount'] = 0;
		a.ID = o;
	}

	songTiles.screenCenter(0x10);
	songTiles.y -= 30;

	cursor.makeSolid(songTileSize + songTileSep, songTileSize + songTileSep, -1);
	cursor.offset.x += (songTileSep * 0.5);
	cursor.offset.y += (songTileSep * 0.5);
	cursor.setPosition(songTiles.x, songTiles.y);
	cursor.blend = BlendMode.HARDLIGHT;

	songBG.scale.set(
		(songTileSize + songTileSep) * (1 + Math.floor((songList.length - 1) / songTileWrap)) + songTileSep,
		(songTileSize + songTileSep) * Math.min(songTileWrap, songList.length) + songTileSep
	);
	songBG.updateHitbox();
	songBG.setPosition(songTiles.x - songTileSep, songTiles.y - songTileSep);

	songBGOutline.scale.set(
		songBG.scale.x + 6,
		songBG.scale.y + 6
	);
	songBGOutline.updateHitbox();
	songBGOutline.setPosition(songTiles.x - songTileSep - 3, songTiles.y - songTileSep - 3);
	songBG.blend = BlendMode.ERASE; // here it works cus the camera has shader, otherwise it leaves a hole in the window
	songBG.alpha = 0.4;

	var lastIndex = songListNames.indexOf(Options.freeplayLastSong);
	if (lastIndex < 0) lastIndex = 0;
	cursorTileX = Math.floor(lastIndex / songTileWrap);
	cursorTileY = lastIndex % songTileWrap;

	curVariation = variationList.indexOf(variation = Options.freeplayLastDifficulty);
	if (curVariation == -1) {
		Options.freeplayLastDifficulty = variation = 'normal';
		curVariation = 0;
	}
	updateTileUnlock(variation, true);
	changeSelection(0, 0);

	Mouse.cursor = 'arrow';
}
function shouldDo(node, act) {
	var idk = node.get(act);

	if (idk == 'true')
		return true; // whats the point

	var prefix = node?.parent?.get('prefix') ?? '';
	if (StringTools.startsWith(idk, 'score.')) {
		var saveData = FunkinSave.getSongHighscore(prefix + idk.split('score.')[1], variation, null, []);
		if (saveData.score == 0)
			return true;
	}

	return false;
}
import funkin.backend.assets.ModsFolder;
import funkin.menus.StoryWeeklist;
import funkin.backend.week.Week;
function loadSongs() {
	var _weeks = CoolUtil.coolTextFile(Paths.txt('weeks/weeks/LIB_' + ModsFolder.currentModFolder));

	var bleh = StoryWeeklist.get().weeks;
	var extras = Week.loadWeek('extras/LIB_' + ModsFolder.currentModFolder, false);
	if (extras != null) bleh.insert(_weeks.length, extras);
	//bleh.push('extras');
	var array = [];
	for (i in bleh) {
		var xml = i.xml;
		
		for (node in xml.elementsNamed('song')) {
			var songName = StringTools.trim(StringTools.trim(node.firstChild().nodeValue));
			if (xml.get('prefix') != null) songName = xml.get('prefix') + songName;
			if (!shouldDo(node, 'hide')) {
				array.push({
					name: songName,
					locked: shouldDo(node, 'locked'),
					chars: node.get('chars')?.split(',') ?? ['face', 'bf']
				});
				songListNames.push(songName);
			}
		}
	}
	return array;
}
var timer = 0;
var powerMode = false;
var reqCursor = 'arrow';
var firstFrame = true;
var enableControls = true;
function update(elapsed) {
	var elapsed = elapsed;

	timer += elapsed;
	lockShader.time = timer;
	cursor.color = songBGOutline.color = FlxColor.add(curColor, FlxColor.fromHSB(0, 0, 0.3 + Math.sin(timer) * 0.2));
	//cursor.alpha = 0.8 + Math.sin(timer * 5) * 0.2;
	songBGOutline.scale.set(
		songBG.scale.x + 6 + (FlxG.sound.music.amplitude * 15),
		songBG.scale.y + 6 + (FlxG.sound.music.amplitude * 15)
	);

	reqCursor = 'arrow';
	var justPressedSong = false;

	if (enableControls) {
		for (basic in turboBasics) {
			basic.update(elapsed);
		}
		var anyKeyHit = false;
		songTiles.forEach((t) -> {
			if (CoolUtil.mouseOverlaps(t)) {
				reqCursor = 'button';
				if (FlxG.mouse.justPressed && (cursorTileX != t.extra['cursorX'] || cursorTileY != t.extra['cursorY'])) {
					if (powerMode) boundCheck();
					changeSelection(t.extra['cursorX'] - cursorTileX,  t.extra['cursorY'] - cursorTileY);
					justPressedSong = true;
				}
			}
		});
		if (!powerMode && FlxG.mouse.wheel != 0) {
			changeSelection(
				FlxG.keys.pressed.SHIFT ? 0 : -FlxG.mouse.wheel, 
				FlxG.keys.pressed.SHIFT ? -FlxG.mouse.wheel : 0
			);
		}
		if (leftTurboControl.activated)  { anyKeyHit = true; changeSelection(-1,  0); }
		if (rightTurboControl.activated) { anyKeyHit = true; changeSelection( 1,  0); }
		if (upTurboControl.activated) 	 { anyKeyHit = true; changeSelection( 0, -1); }
		if (downTurboControl.activated)  { anyKeyHit = true; changeSelection( 0,  1); }
		if (anyKeyHit) {
			if (powerMode) boundCheck();
			justPressedSong = true;
		}
	}
	cursor.setPosition(
		lerp(cursor.x, cursorTileX * (songTileSize + songTileSep) + songTiles.x, 0.4),
		lerp(cursor.y, cursorTileY * (songTileSize + songTileSep) + songTiles.y, 0.4)
	);

	songTiles.forEach((t) -> {
		var scale = 1;
		if (cursorTileX == t.extra['cursorX'] && cursorTileY == t.extra['cursorY']) {
			scale = 1.05;
			if (reversing && (t.blend == null)) {
				t.blend = FlxG.random.getObject(blelele);
			}
		}
		t.scale.x = lerp(t.scale.x, (songTileSize * scale) / t.frameWidth, 0.2);
		t.scale.y = lerp(t.scale.y, (songTileSize * scale) / t.frameHeight, 0.2);

		t.extra['shakeAmount'] = lerp(t.extra['shakeAmount'], 0, 0.1);
		t.frameOffset.x = lerp(t.frameOffset.x, FlxG.random.float(-1, 1) * t.extra['shakeAmount'] / t.scale.x, 0.6);
		t.frameOffset.y = lerp(t.frameOffset.y, FlxG.random.float(-1, 1) * t.extra['shakeAmount'] / t.scale.y, 0.6);
		t.angle = lerp(t.angle, FlxG.random.float(-1, 1) * t.extra['shakeAmount'] * 0.4, 0.3);
	});

	if (CoolUtil.mouseOverlaps(variationName, camOverlay) || CoolUtil.mouseOverlaps(rankMode, camOverlay)) {
		reqCursor = 'button';
	}
	var hoveringSong = (cursorTileX * songTileWrap) + cursorTileY;
	if (!powerMode) {
		if (controls.getJustPressed('switchvar') || (CoolUtil.mouseOverlaps(variationName, camOverlay) && FlxG.mouse.justPressed)) {
			updateTileUnlock(variation = variationList[FlxMath.wrap(++curVariation, 0, variationList.length - 1)], false);
			changeSelection(0, 0);
		}

		if (firstFrame || (rankMode.globalCurFrame != FlxG.save.data.coopselection)) {
			var mode = FlxG.save.data.coopselection;
			rankMode.globalCurFrame = mode;
			refreshModeChanges();

			changeSelection(0, 0);
		}
		if ((songTiles.members[hoveringSong] != null) && (controls.CHANGE_MODE
		|| (CoolUtil.mouseOverlaps(songTiles.members[hoveringSong], camera) && FlxG.mouse.justPressedMiddle)
		|| (CoolUtil.mouseOverlaps(rankMode, camOverlay) && FlxG.mouse.justPressed))) {
			if (songTiles.members[hoveringSong].extra['locked'] || getChangesAvailable(hoveringSong).length < 1) {
				songTiles.members[hoveringSong].extra['shakeAmount'] += 3;
				CoolUtil.playMenuSFX(2);
			} else {
				persistentUpdate = false;
				persistentDraw = false;
				Mouse.cursor = 'arrow';
				var test = new ModSubState('mnh/SideSelect', {
					chars: getCharactersFromSong(hoveringSong),
					changes: getChangesAvailable(hoveringSong)
				});
				openSubState(test);
			}
		}
	}

	camFollow.x = (cursorTileX * (songTileSize + songTileSep)) + songTiles.x + cursor.width * 0.5;
	if (cursor.x < (songTiles.x - 600) && !powerMode) {
		powerMode = true;
		FlxG.sound.play(Paths.sound('editors/delete'));
		intendedColor = 0x717171;
		FlxG.sound.music.volume = 0;
		for (basic in turboBasics) {
			basic.delay = 999999999;
			basic.interval = 0.001;
		}
	}

	if (shit != null) shit.alpha = lerp(shit.alpha, 0.7 + FlxG.sound.music.amplitude * 0.3, 0.04);

	if (Mouse.cursor != reqCursor) {
		Mouse.cursor =  reqCursor;
	}

	if (reversing && FlxG.sound.music.playing) {
		FlxG.sound.music.time = FlxMath.wrap(
			(FlxG.sound.music.length - timer * 1000) * FlxG.sound.music.pitch,
			0, FlxG.sound.music.length
		);
	}

	if (!powerMode && enableControls) {
		if (controls.BACK || FlxG.mouse.justPressedRight) {
			FlxG.switchState(new MainMenuState());
			persistentUpdate = false;
			Mouse.cursor = reqCursor = 'arrow';
			return;
		}

		var tile = songTiles.members[hoveringSong];
		if (!justPressedSong && (cursorTileY < songTileWrap) && (controls.ACCEPT || (CoolUtil.mouseOverlaps(tile, camera) && FlxG.mouse.justPressed))) {
			if (tile.extra['locked']) {
				tile.extra['shakeAmount'] += 4;
				CoolUtil.playMenuSFX(2);
				return;
			}
			enableControls = false;
			var mode = FlxG.save.data.coopselection;
			
			PlayState.loadSong(
				Options.freeplayLastSong = tile.name, 
				Options.freeplayLastDifficulty = variation,
				null, (mode == 0) || (mode == 2), mode > 1
			);

			forceTween().tween(FlxG.sound.music, {pitch: 0}, 0.2);
			var hah = new FunkinSprite();
			hah.makeSolid(FlxG.width, FlxG.height, 0xffffffff);
			hah.blend = BlendMode.COLOR;
			hah.color = metas[variation][tile.name].color;
			hah.screenCenter();
			hah.camera = camOverlay;
			add(hah);
			hah.alpha = 0;
			forceTween().tween(hah, {alpha: 1}, 0.2);

			var hah2 = new FunkinSprite();
			hah2.makeSolid(FlxG.width, FlxG.height, 0xffffffff);
			hah2.color = 0;
			hah2.blend = BlendMode.MULTIPLY;
			hah2.screenCenter();
			hah2.camera = camOverlay;
			add(hah2);
			hah2.alpha = 0;
			forceTween().tween(Framerate.offset, {y: 0}, 0.3, {ease: FlxEase.sineOut});
			forceTween().tween(hah2, {alpha: 1}, 0.4, {
				startDelay: 0.1,
				onComplete: (_) -> {
					FlxG.switchState(new PlayState());
				}
			});
		}
	}
	if (firstFrame) {
		camera.snapToTarget();
	}
}
function refreshModeChanges() {
	var mode = FlxG.save.data.coopselection;
	changes.resize(0);
	if ((mode == 0) || (mode == 2))
		changes.push(HighscoreChange.COpponentMode);
	if (mode > 1)
		changes.push(HighscoreChange.CCoopMode);
}
var reversing = false;
function changeSelection(x, y) {
	var invalid = false;
	cursorTileX += x;
	cursorTileY += y;
	while (!powerMode) {
		if (y != 0) {
			if (cursorTileY >= songTileWrap) { 
				if ((((cursorTileX * songTileWrap) + (cursorTileY - y)) == songListNames.indexOf('fword'))
					&& !songTiles.members[songListNames.indexOf('fword')].extra['locked']) {
					invalid = false;
					break;
				} else {
					invalid = true; cursorTileY = songTileWrap - 1;
				}
			}
			if (cursorTileY < 0) { invalid = true; cursorTileY = 0; }
		}
		if (cursorTileY < songTileWrap && cursorTileX < 0) {
			cursorTileX = 0;
			invalid = true;
		}
		if (cursorTileX > Math.floor(songList.length / songTileWrap)) { invalid = true; cursorTileX = Math.floor(songList.length / songTileWrap); }
		if (((cursorTileX * songTileWrap) + cursorTileY) > (songList.length - 1)) {
			cursorTileX -= x;
			cursorTileY -= y;
			invalid = true;
		}
		break;
	}

	if (powerMode &&   (cursorTileX > Math.floor(songList.length / songTileWrap) + 5)) {
		invalid = true; cursorTileX = Math.floor(songList.length / songTileWrap) + 5;
	}

	if (!reversing && powerMode && (cursorTileX >= 0 || cursorTileX <= -7)) {
		reversing = true;
		FlxG.sound.music.fadeIn(7);
		songBG.visible = songBGOutline.visible = false;
	}
	if (reversing) {
		FlxG.sound.music.pitch = FlxG.random.float(0.3, 1.7);
		timer = FlxG.random.float(0, FlxG.sound.music.length);

		for (i in [score, accuracy, songName, songComp, variationName]) {
			var shit2 = i.text.split('');
			shit2 = shit2.map(function (a) {
				return (FlxG.random.bool(Math.abs(Math.min(cursorTileX, 2))) ? String.fromCharCode(FlxG.random.int(20, 128)) : a);
			});
			i.text = shit2.join('');
		}

		accuracy.updateHitbox();
		score.updateHitbox();
		score.screenCenter(0x01);
		updateRank(FlxG.random.float(0, 1));
		rankSpr.screenCenter();
		rankSpr.y = FlxG.height - 67 - rankSpr.height * 0.5;
		rankSpr.x += (score.width * 0.5) + 10;
		score.x -= (rankSpr.width * 0.5) + 10;
		accuracy.x = score.x + score.width - accuracy.width;

		songComp.updateHitbox();
		songComp.color = intendedColor = FlxColor.fromHSB(0, 0, FlxG.random.float(0, 1));
		if (shit != null) shit.color = intendedColor;

		songName.updateHitbox();
		songName.x = FlxG.width - songName.width - 10;
	}

	var locked = false;
	if (!powerMode && cursorTileY < songTileWrap) {
		var i = ((cursorTileX * songTileWrap) + cursorTileY);
		var tile = songTiles.members[i];
		if (tile != null) {
			var menu = songList[i];
			var data = metas[variation][tile.name] ?? metas['normal'][tile.name];
			locked = (menu.locked || tile.extra['locked']);
			intendedColor = locked ? 0x717171 : data.color;

			var tracked = FlxG.save.data.coopselection;
			if (!data.opponentModeAllowed) FlxG.save.data.coopselection = FlxMath.bound(FlxG.save.data.coopselection, 1, 2);
			if (!data.coopModeAllowed) FlxG.save.data.coopselection = FlxMath.bound(FlxG.save.data.coopselection, 0, 1);
			if (tracked != FlxG.save.data.coopselection) {
				CoolUtil.playMenuSFX(2).pitch = 0.5;
				refreshModeChanges();
			}

			songComp.text = locked ? '???' : (data?.customValues?.composer ?? '???');
			songComp.updateHitbox();
			songComp.color = FlxColor.interpolate(intendedColor, FlxColor.WHITE, 0.7);

			songName.text = locked ? '?????' : ((tile.name == '! extras/skibidi-sigma-pomni') ? 'skibidi sigma pomni' : data.displayName);
			songName.updateHitbox();
			songName.x = FlxG.width - songName.width - 10;

			var save = FunkinSave.getSongHighscore(tile.name, variation, null, changes);
			score.text = CoolUtil.addZeros(save.score, 10);
			score.effects[1].regionMax[0] = score.text.length - Math.floor(Math.log(save.score) / Math.log(10)) - 2;
			if ((save.score == 0) || (score.effects[1].regionMax[0] < 0)) score.effects[1].regionMax.shift();
			var result = '---';
			if (save.accuracy > 0) {
				result = '' + Math.floor(save.accuracy * 100);
				if (save.accuracy < 1)
					result += '.' + (Math.floor(save.accuracy * 1000) % 10) + '' + (Math.floor(save.accuracy * 10000) % 10);
			}
			result += '%';
			accuracy.text = result;

			accuracy.updateHitbox();
			score.updateHitbox();
			score.screenCenter(0x01);
			updateRank(save.accuracy);
			rankSpr.screenCenter();
			rankSpr.y = FlxG.height - 67 - rankSpr.height * 0.5;
			rankSpr.x += (score.width * 0.5) + 10;
			score.x -= (rankSpr.width * 0.5) + 10;
			accuracy.x = score.x + score.width - accuracy.width;

			tile.extra['shakeAmount'] += 5;
			updateStars(data.customValues == null ? 0 : (Std.parseInt(data.customValues?.stars ?? 0)));
		}
	}

	if (x == 0 && y == 0) return;
	if (invalid) {
		camera.shake(1 / camera.width, 0.1);
		camera.scroll.x += x * 3;
		camera.scroll.y += y * 3;
		CoolUtil.playMenuSFX(5);
	} else {
		CoolUtil.playMenuSFX(0).pitch = FlxG.random.float(0.9, 1.2) * (!locked ? 1 : 0.4);
	}
}
var blelele = [BlendMode.OVERLAY, BlendMode.DIFFERENCE, BlendMode.COLORBURN, BlendMode.COLORDODGE];
function boundCheck() {
	var cursorClone = FunkinSprite.copyFrom(cursor);
	cursorClone.updateHitbox();
	cursorClone.offset.copyFrom(cursor.offset);
	cursorClone.color = FlxColor.fromHSB(FlxG.random.int(0, 360), 1, 1);
	cursorClone.blend = FlxG.random.getObject(blelele);
	add(cursorClone);

	camera.shake(2 / camera.width, 0.2);

	FlxG.sound.play(Paths.sound('editors/delete'), Math.min(6, Math.max(songTiles.x - cursor.x, 50) * 0.001)).pitch = 1 - (Math.max(songTiles.x - cursor.x, 0.0) * 0.00002);

	if (cursorTileX <= -171) {
		Framerate.offset.y = 0;
		Framerate.instance.removeChild(persistentBG);
		/*for (i in [camUnderlay, camera, camOverlay]) {
			i.visible = false;
			i.alpha = 0;
		}*/
		FlxG.sound.music.stop();
		import funkin.backend.MusicBeatTransition;
		MusicBeatTransition.script = 'data/states/TransitionThatKillsTheGame';

		// shhhhh
		PlayState.loadSong(null, null, null, false, false);
		FlxG.switchState(new PlayState());
	}
}
function updateTileUnlock(vari, silent) {
	silent ??= false;
	var vari = vari;
	variationName.text = vari.toUpperCase();
	variationName.updateHitbox();
	variationName.x = FlxG.width - variationName.width - 20;
	variationName.origin.x = variationName.width;
	if (!silent) {
		variationName.angle = FlxG.random.float(3, 6) * FlxG.random.sign();
		FlxTween.cancelTweensOf(variationName, ['angle']);
		FlxTween.tween(variationName, {angle: 0}, 0.7, {ease: FlxEase.elasticOut});
		FlxG.sound.play(Paths.sound('quick-panel/open-tab-click')).pitch = FlxG.random.float(0.6, 0.8);
	}
	songTiles.forEach((t) -> {
		var targetMeta = metas[vari][t.name];
		var color = (targetMeta ?? metas['normal'][t.name]).color;
		var poop = getRGBArray(color);
		var locked = songList[t.ID].locked || targetMeta == null;
		if (locked) {
			t.setColorTransform(poop[0], poop[1], poop[2], 1);
			t.shader = lockShader;
		} else {
			if (getLuminance(color) > 0.8)
				t.setColorTransform(-1, -1, -1, 1, poop[0] * 255, poop[1] * 255, poop[2] * 255);
			else
				t.setColorTransform(1 - poop[0], 1 - poop[1], 1 - poop[2], 1, poop[0] * 255, poop[1] * 255, poop[2] * 255);
			t.shader = null;
		}
		t.extra['locked'] = locked;
		t.extra['shakeAmount'] += 6;
	});
	
}
function getChangesAvailable(s) {
	var song = metas[variation][songList[s].name];
	var res = [];
	if (song.opponentModeAllowed ?? true)
		res.push(HighscoreChange.COpponentMode);
	if (song.coopAllowed ?? true)
		res.push(HighscoreChange.CCoopMode);
	return res;
}
function getCharactersFromSong(index) {
	return songList[index].chars ?? ['face', 'bf'];
}
function perfectAll() {
	var blacklisted = ['!extras/skibidi-sigma-pomni'];
	for (i in songList) {
		if (blacklisted.indexOf(i.name) != -1)
			continue;
		if (FunkinSave.getSongHighscore(i.name, 'normal', null, []).accuracy < 1) {
			return false;
			break;
		}
	}
	return true;
}