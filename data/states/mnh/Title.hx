import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import foxlite.FoxScene;
import foxlite.extras.FlxFox3DSprite;

var scene:FoxScene;
var sprite3D:FlxFox3DSprite;
var logoCam:FlxCamera = new FlxCamera();
var logoShader = new FunkinShader('
#pragma header
uniform float distanceThing;
uniform float angol;
uniform vec3 colorShit;

#define PI 3.14159265358

vec2 poop(float shit, float angleThing) {
	return vec2(cos(angleThing), sin(angleThing)) * shit;
}

void main() {
	vec2 uv = openfl_TextureCoordv;
	vec2 ts = openfl_TextureSize;
	uv.y = 1.0 - uv.y;

	// exploiting another render bug: rgb always tends to be PREMULTIPLIED by alpha
	// and not doing so results in smth similar to the add blend mode
	// :3
	vec4 bgColor = vec4(colorShit * vec3(0.75), 0.005) * texture2D(bitmap, uv + (poop(distanceThing,      0.0 + angol) / ts)).a;
		bgColor += vec4(colorShit * vec3(0.75), 0.005) * texture2D(bitmap, uv + (poop(distanceThing, PI * 0.5 + angol) / ts)).a;
		bgColor += vec4(colorShit * vec3(0.75), 0.005) * texture2D(bitmap, uv + (poop(distanceThing, 	   PI + angol) / ts)).a;
		bgColor += vec4(colorShit * vec3(0.75), 0.005) * texture2D(bitmap, uv + (poop(distanceThing, PI * 1.5 + angol) / ts)).a;

	vec4 color = texture2D(bitmap, uv);
	gl_FragColor = mix(bgColor, color, color.a);
}
');
logoShader.distanceThing = 10.0;
logoShader.angol = 0.0;
logoShader.colorShit = [1, 1, 1];
function create() {
	FlxG.camera.bgColor = 0xFF3f0048;
	FlxG.cameras.add(logoCam, false);
	logoCam.bgColor = 0;
	logoCam.addShader(logoShader);
	
	var sep = ' + ';

	scrollTxt = makeTextBackdrop(getPeople().join(sep) + sep);
	scrollTxt.antialiasing = true;
	scrollTxt.velocity.set(-150, 0);
	scrollTxt.repeatAxes = 0x01;
	scrollTxt.updateHitbox();
	scrollTxt.x = FlxG.width / 2;
	add(scrollTxt);

	logo = new FunkinSprite(0, 0, Paths.image('logo'));
	add(logo);
	logo.screenCenter();
	logo.antialiasing = true;
	logo.frameOffset.set(logo.width * 0.5, logo.height * 0.5); // hack

	var c = new FoxCamera();
	scene = new FoxScene(FlxG.width, FlxG.height);
	add(scene);
	scene.foxCameras.push(c); // wont need it so im throwing it here
	c.z = 0.5;

	sprite3D = new FlxFox3DSprite(logo, new CustomShader("foxlite/flixel_sprite"));
	scene.add(sprite3D);
	logo.camera = logoCam;

	scrollTxt.y = logo.y - scrollTxt.height - 10;

	enter = new FunkinSprite(0, 0, Paths.image('ui/mnh/titleEnter' + (mobile ? 'M' : '')));
	add(enter);
	enter.addAnim('idle', 'Press Enter to Begin', 24, true, true);
	enter.addAnim('press', 'ENTER PRESSED', 24, true, true, null, 0, 0);
	enter.playAnim('idle');
	enter.screenCenter();
	enter.y = logo.y + logo.height - 50;
	enter.antialiasing = true;
	enter.colorTransform.color = 0x3f0048;
	enter.color = 0xaff7b7; // #aff7b7 + #3f0048 = #eef7ff ; color offset is additive

	shit = new FlxBackdrop(FlxGridOverlay.createGrid(1, 1, 2, 2, true, 0x33ffffff, 0xffffffff));
	shit.scale.set(60, 60);
	shit.updateHitbox();
	shit.screenCenter();
	shit.scrollFactor.set(0.4, 0.4);
	shit.velocity.y = 16;
	shit.blend = BlendMode.ADD;
	shit.alpha = 0.1;
	insert(0, shit);

	shit2 = new FlxBackdrop();
	shit2.loadGraphic(Paths.image('carl and shaggy doing the macarena'), true, 30, 30);
	shit2.setGraphicSize(150);
	shit2.antialiasing = true;
	shit2.updateHitbox();
	shit2.screenCenter();
	shit2.scrollFactor.set(0.2, 0.2);
	shit2.velocity.y = 16;
	shit2.blend = BlendMode.ADD;
	shit2.alpha = 0.1;
	shit2.animation.add('idle', [for (i in 0...84) i], 24, true);
	shit2.animation.play('idle', true);
	insert(0, shit2);

	var border = 20;
	ver = new FunkinText();
	ver.fieldWidth = FlxG.width - (border * 2);
	ver.alignment = 'right';
	ver.font = Paths.font('sillyfont.ttf');
	ver.borderSize = 3;
	ver.text = 'v' + version;
	ver.screenCenter();
	ver.y = FlxG.height - ver.height - border;
	add(ver);

	ver.borderColor = 0xFF3f0048;

	CoolUtil.playMenuSong();
}

var waitTime = -1;

function getRotate(len:Float, deg:Float) {
	var rad:Float = deg * (Math.PI / 180);
	var __x:Float = len * FlxMath.fastCos(rad);
	var __y:Float = len * FlxMath.fastSin(rad);
	return FlxPoint.get(__x, __y);
}

var elapsedTime = 0.0;

function makeTextBackdrop(text) {
	var dumpTxt = new FunkinText();
	dumpTxt.font = Paths.font('sillyfont.ttf');
	dumpTxt.borderSize = 3;
	dumpTxt.borderColor = 0xffffffff;
	dumpTxt.color = 0xff333333;
	dumpTxt.size = 32;
	dumpTxt.text = text;
	dumpTxt.drawFrame(true);
	var txt = new FlxBackdrop().makeGraphic(dumpTxt.width, dumpTxt.height, FlxColor.TRANSPARENT);
	txt.stamp(dumpTxt);
	dumpTxt.destroy();
	return txt;
}

var segaCDTime:Float = 15;

function update(elapsed) {
	var pressedEnter:Bool = FlxG.keys.justPressed.ENTER;

	if (mobile) {
		for (touch in FlxG.touches.list) {
			if (touch.justPressed) {
				pressedEnter = true;
			}
		}
	}

	if (pressedEnter) {
		if (waitTime == -1) {
			CoolUtil.playMenuSFX(1);
			enter.playAnim('press');
			waitTime = 1.5;
			shit.alpha = 0.5;
			camera.flash(0xffffffff, 0.1);
			FlxTween.tween(shit, {alpha: 0.2}, 0.3);
		} else {
			waitTime = 0;
		}
	}
	if (waitTime != -1) {
		waitTime = Math.max(waitTime - elapsed, 0);
		if (waitTime == 0) {
			FlxG.switchState(new MainMenuState());
		}
		enter.color = FlxColor.fromHSB(elapsedTime * 360, 0.2, 1);
		FlxG.camera.bgColor = FlxColor.fromHSB(elapsedTime * 360, 1, 0.3);
	}

	elapsedTime += elapsed;
	logo.offset.y = Math.abs(Math.sin(Conductor.curBeatFloat * Math.PI)) * 15;
	var r = getRotate(200, elapsedTime * 30);
	shit.velocity.set(r.x, r.y);
	logoShader.distanceThing = 5 + Math.abs(Math.sin(Conductor.curBeatFloat * Math.PI * 0.5)) * 5;
	logoShader.angol += elapsed;

	var r = getRotate(900, shit2.rotation = elapsedTime * -150);
	shit2.velocity.set(r.x / 5, r.y / 5);
	shit2.rotation *= -0.06;

	var poopColor = FlxColor.fromHSB(elapsedTime * (Options.flashingMenu ? 360 : 45), 0.3, 1);
	var r = getRotate(FlxMath.lerp(7, 17, Math.abs(Math.sin(Conductor.curBeatFloat * Math.PI * 0.5))), elapsedTime * 50);
	scrollTxt.color = ver.color = poopColor;
	shit2.color = 0xffffffff;
	logoShader.colorShit[0] = (poopColor >> 16 & 0xff) / 255;
	logoShader.colorShit[1] = (poopColor >> 8 & 0xff) / 255;
	logoShader.colorShit[2] = (poopColor & 0xff) / 255;

	segaCDTime -= elapsed;
	if (segaCDTime <= 0) {
		segaCDRandomDemo();
	}
}

function getPeople() {
	var xmlPath = Paths.xml('config/credits');
	var xml = null;

	var creds = ['you failed to parse credits.xml lil bro'];
	try {
		xml = Xml.parse(Assets.getText(xmlPath)).firstElement();

		for (node in xml.elements()) {
			creds.push((node.get('name') ?? '???').toLowerCase());
		}

		// remove fallback credit
		creds.shift();
	} catch (e:Dynamic) {
		trace('Error while parsing credits.xml: ' + Std.string(e));
	}

	return creds;
}

function segaCDRandomDemo() {
	segaCDTime = 20;
	switch (FlxG.random.int(1, 4) - 1) {
		case 1:
			sprite3D.angleY = -360;
			FlxTween.tween(sprite3D.rotation, {y: 0}, 6);
		case 2:
			segaCDTime = 30;
			FlxTween.tween(sprite3D.position, {z: -5}, 2).then(
				FlxTween.tween(sprite3D.position, {z: 1}, 2)
			).then(
				FlxTween.num(-100, 0, 10, {ease: FlxEase.circOut}, (num) -> sprite3D.z = num)
			);
		case 3:
			sprite3D.angleX = -720;
			sprite3D.angleY = -720;
			sprite3D.angleZ = -720;
			FlxTween.tween(sprite3D.rotation, {x: 0, y: 0, z: 0}, 10);
		default:
			sprite3D.angleX = -720;
			FlxTween.tween(sprite3D.rotation, {x: 0}, 6);
	}
}