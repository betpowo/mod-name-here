import funkin.backend.MusicBeatState;
import flixel.text.FlxTextFormat;
import flixel.text.FlxTextFormatMarkerPair;
import foxlite.renderer.FoxRenderer;
import foxlite.loaders.FoxLoaderUtil;
import foxlite.FoxCache;
import foxlite.FoxModel;
import foxlite.texture.FoxTexture;
import foxlite.material.FoxMaterial;
import foxlite.flixel.FoxRenderMetrics;
import foxlite.FoxScene;
import foxlite.FoxCamera;
import foxlite.lights.FoxDirectionalLight;
import flixel.math.FlxRect;
import flixel.text.FlxBitmapText;
import flixel.graphics.frames.FlxBitmapFont;

var scene:FoxScene;
var camera:FoxCamera = new FoxCamera();
var light = new FoxDirectionalLight(); // Light from the sun, points at +Z (forward)
var psSubTitle; var psTitle;
var haxeFoundationSprs = [for (i in 0...2) new FlxSprite(0, 0, Paths.image('models/haxe_foundation'))];
var psDiamonds = [for (i in 0...5) new FlxSprite()];
var psDiamondBG = new FlxSprite();

var flixelSndIntro = FlxG.sound.load(Paths.sound('startscreens/1_intro'));
var flixelSndEnd = FlxG.sound.load(Paths.sound('startscreens/1_end'));

public function getIntroTextShit() {
	var fullText = Assets.getText(Paths.txt('titlescreen/introText'));
	var firstArray = fullText.split('\n');
	var swagGoodArray = [];
	for (i in firstArray) {
		swagGoodArray.push(i.split('--'));
	}
	return swagGoodArray;
}

function create() {
    FoxRenderer.initLibs();
	FoxLoaderUtil.initPathClass(Paths);

	scene = new FoxScene(FlxG.width, FlxG.height);
	add(scene);
    scene.foxCameras.push(camera);
    camera.position.setTo(4, 2.5, 4);
    camera.angleX = -35; camera.angleY = 45;
    camera.fov = 70;

    scene.environment.ambientLight = 0x7f7f7f;
    light.angleX = -34;
    light.angleY = 15;
    light.energy = 1.67;
	scene.add(light);

    var psLogo = new FoxModel();
	var data = psLogo.loadOBJ("models/haxeflixel_ps1.obj", ["NO_SHADOW_CODE"]);
	scene.add(psLogo);

    var letters:String = "AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz0123456789.,;:?!¡¿*()[]{}ÑñÇç ™/-+";
    var fontXNA = FlxBitmapFont.fromXNA(noCache(Paths.image('models/ps1_font')), letters, 0xFF0000ff);
    psSubTitle = new FlxBitmapText(200, 480, '(not) Licensed by\nHaxe Foundation\n\nwww.haxe.org', fontXNA);
    psSubTitle.letterSpacing = 2;
    psSubTitle.lineSpacing = 4;
    psSubTitle.alignment = 'center';
    psSubTitle.updateHitbox();
    psSubTitle.screenCenter(0x01);
    psSubTitle.x = Std.int(psSubTitle.x);
    psSubTitle.color = 0xb8b8b8;
    psSubTitle.alpha = 0;
    add(psSubTitle);

    psTitle = new FlxSprite(0, 400, Paths.image('models/haxeflixel_ps1_logo'));
    psTitle.screenCenter(0x01);
    psTitle.x = Std.int(psTitle.x);
    psTitle.alpha = 0;
    add(psTitle);

    psDiamondBG.makeSolid(FlxG.width, FlxG.height, -1);
    psDiamondBG.color = 0x000000;
    add(psDiamondBG);

    var psDiamondWidth = 340;
    var psDiamondShader = new FunkinShader('
    #pragma header

    void main() {
        vec2 uv = openfl_TextureCoordv;
        vec2 diff = abs(uv - vec2(0.5)) * 2.0;
        gl_FragColor = vec4(1.0, 0.2 + (1.0 - diff.x) * 0.6, 0.0, 1.0) * smoothstep(0.0, 0.01, 1.0 - (diff.y + diff.x)) * openfl_Alphav;
    }
    ');
    for (x => i in psDiamonds) {
        add(i);
        i.shader = psDiamondShader;
        i.makeGraphic(2, 2, -1);
        i.setGraphicSize(psDiamondWidth, psDiamondWidth);
        i.updateHitbox();
        i.screenCenter();
        i.visible = false;
        if (x > 0) {
            i.clipRect = new FlxRect(0, 0, 2, 2);
        }
    }
    psDiamonds[1].clipRect = psDiamonds[1].clipRect.set(0, 0, 1, 1);
    psDiamonds[2].clipRect = psDiamonds[2].clipRect.set(1, 0, 1, 1);
    psDiamonds[3].clipRect = psDiamonds[3].clipRect.set(0, 1, 1, 1);
    psDiamonds[4].clipRect = psDiamonds[4].clipRect.set(1, 1, 1, 1);

    for (x => i in haxeFoundationSprs) {
        add(i);
        i.clipRect = new FlxRect(0, 100 * x, i.width, 100);
        i.scale.set(0.7, 0.7);
        i.antialiasing = true;
        i.updateHitbox();
        i.screenCenter();
        i.visible = false;
    }
    haxeFoundationSprs[0].y -= 160;
    haxeFoundationSprs[1].y += 160;

    FlxG.camera.bgColor = 0x0;

	titleAlphabet = new Alphabet(0, 0, translate('mnh.misc.warningTitle'), true);
	titleAlphabet.screenCenter(0x01);
	add(titleAlphabet);

	disclaimer = new FunkinText(16, titleAlphabet.y + titleAlphabet.height + 10, FlxG.width - 32, "", 32);
	disclaimer.alignment = 'center';
	disclaimer.applyMarkup(translate('mnh.misc.warningText'), [new FlxTextFormatMarkerPair(new FlxTextFormat(0xFF717171), "*")]);
	add(disclaimer);
	var off = Std.int((FlxG.height - (disclaimer.y + disclaimer.height)) / 2);
	disclaimer.y += off;
	titleAlphabet.y += off;
}

function noCache(path:String) { //shortcut to make typing Notttttttttttt fucking annooooooooying - plobble
    var og = Main.forceGPUOnlyBitmapsOff;
    Main.forceGPUOnlyBitmapsOff = true;
    var ret = Assets.getBitmapData(path, true, false);
    Main.forceGPUOnlyBitmapsOff = og;
    return ret;
}

var elapsedTime = 0.0;
var waitTime = -1;
var enableShit = true;
function update(elapsed) {
	elapsedTime += elapsed;
    if (!enableShit) return;

	var pressedEnter:Bool = controls.ACCEPT;

	if (mobile) {
		for (touch in FlxG.touches.list) {
			if (touch.justPressed) {
				pressedEnter = true;
			}
		}
	}

	if (pressedEnter) {
		if (waitTime == -1) {
			CoolUtil.playMenuSFX(2);
            disclaimer.visible = titleAlphabet.visible = false;
            doPSIntro();
			waitTime = -2;
		} else {
            FlxG.sound.play(Paths.sound('quick-panel/close-tab-click'));
			waitTime = 0;
            enableShit = false;
		}
	}

	if (waitTime >= 0) {
		waitTime = Math.max(waitTime - elapsed, 0);
		if (waitTime == 0) {
			waitTime = -1;
            if (flixelSndIntro.playing) flixelSndIntro.pause();
            if (flixelSndEnd.playing) flixelSndEnd.pause();
			MusicBeatState.skipTransIn = MusicBeatState.skipTransOut = true;
            FlxG.camera.y = FlxG.height * 5;
            new FlxTimer().start(1, (_) -> {
		    	FlxG.switchState((data.isOutdated ? new ModState('OutdatedState') : new TitleState()));
            });
		}
	}
}

function doPSIntro() {
    flixelSndIntro.play();
    psDiamondBG.color = 0xffdddddd;
    for (i in psDiamonds) i.visible = true;
    new FlxTimer().start(1.4, (_) -> {
        for (x => i in psDiamonds) {
            if (x > 0)
                FlxTween.tween(i, {angle: 90, "scale.x": i.scale.x * 0.67, "scale.y": i.scale.y * 0.67, "frameOffset.x": FlxMath.signOf(i.clipRect.x - 0.5) * 1.1, "frameOffset.y": FlxMath.signOf(i.clipRect.y - 0.5) * 1.1}, 1);
            else
                FlxTween.tween(i.scale, {x: i.scale.x * 0.6, y: i.scale.y * 0.6}, 1, {onComplete: (_) -> {
                    for (i in haxeFoundationSprs) i.visible = true;
                }});
        }
    });

    new FlxTimer().start(6 + FlxG.random.float(1, 4), (_) -> {
        flixelSndEnd.play();
        for (i in haxeFoundationSprs) i.visible = false;
        for (x => i in psDiamonds) {
            FlxTween.tween(i, {alpha: 0}, 0.2);
        }
        FlxTween.color(psDiamondBG, 0.4, psDiamondBG.color, 0xff000000, {onComplete: (_) -> {
            FlxTween.tween(psDiamondBG, {alpha: 0}, 0.3);
            FlxTween.tween(psTitle, {alpha: 1}, 0.3, {startDelay: 0.3, onStart: (_) -> {
                psSubTitle.alpha = 1;
            }});
            new FlxTimer().start(4, (_) -> {
                FlxTween.tween(psSubTitle, {alpha: 0}, 0.3, {onComplete: (_) -> {
                    psSubTitle.text = FlxG.random.getObject(getIntroTextShit()).join('\n');
                    // ralty told me to (hi ralt)
                    // (reference to some pirated ps1 roms)
                    // ((which makes sense narratively since this is a FORK of flixel, so not the real flixel))
                    psSubTitle.text += '\n\nSpecial for\nhttp://codename-engine.com/';
                    psSubTitle.screenCenter(0x01);
                    psSubTitle.x = Std.int(psSubTitle.x);
                    FlxTween.tween(psSubTitle, {alpha: 1}, 0.3, {startDelay: 0.1});

                    FlxTween.tween(scene, {alpha: 0}, 0.2, {startDelay: 2});
                    FlxTween.tween(psTitle, {alpha: 0}, 0.3, {startDelay: 2});
                }});
            });
        }});
        waitTime = 8;
    });
}