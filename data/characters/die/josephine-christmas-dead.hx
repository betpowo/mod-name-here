if (PlayState.instance == null) {
	return disableScript();
}

var retry = new FunkinSprite();
var texto = new Alphabet(0, 0, 'retry', 'silly');
texto.effects.push(new funkin.menus.ui.effects.WaveEffect(5, 9, 6));

var gm = new CustomShader('gradientMap');
gm.black = getRGBArray(0xFFffccff);
gm.white = getRGBArray(0xFFff3366);
gm.mult = 1;

function postCreate() {
	var game = GameOverSubstate.instance;
	game.lossSFXName += '-josie';
	game.gameOverSong += '-jolly';
	game.retrySFX += '-jolly';

	retry.loadSprite(Paths.image('characters/secret/xmas/balloon'));
	retry.animation.addByPrefix('idle', 'die-balloon', 24, true);
	retry.animation.play('idle', true);
	retry.antialiasing = true;
	retry.updateHitbox();
	retry.alpha = 0.001;

	texto.scale.set(0.75, 0.75);
	texto.updateHitbox();
	texto.shader = gm;

	// anim finishes too early for some reason???? so i have to do EVERYTHING else manually????
	game.__cancelDefault = true;
	FlxG.camera.followEnabled = true;
	this.animation.onFinish.add((a) -> {
		if (a == 'firstDeath') game.__cancelDefault = false;
	});

	final blends = [BlendMode.SOFTLIGHT, BlendMode.HARDLIGHT, BlendMode.OVERLAY, BlendMode.COLORBURN, BlendMode.COLORDODGE];
	this.animation.onFrameChange.add((a, b, c) -> {
		if (a != 'firstDeath') return;
		if (b == 83) game.camFollow.x -= 150;
		if (FlxMath.inBounds(b, 112, 132)) {
			this.blend = FlxG.random.getObject(blends);
			this.colorTransform.redOffset = FlxG.random.int(17, 255);
			this.colorTransform.greenOffset = FlxG.random.int(17, 255);
			this.colorTransform.blueOffset = FlxG.random.int(17, 255);
			FlxG.camera.scroll.x += FlxG.random.float(-10, 30);
		}
		if (b == 135) {
			game.camFollow.x += 150;
			game.camFollow.y += 100;
			FlxG.camera.scroll.x = game.camFollow.x - FlxG.camera.width * 0.5;
			this.blend = BlendMode.COLORBURN;
			this.blend = FlxG.random.getObject(blends);
		}
		if (b == 137) {
			this.colorTransform.redOffset = 0;
			this.colorTransform.greenOffset = 0;
			this.colorTransform.blueOffset = 0;
		}
		if (b == 145) {
			this.blend = null;
		}
	});

	FlxTween.tween(FlxG.camera, {zoom: 0.7}, 2, {ease: FlxEase.expoOut});

	// cool blend mode glitch (i love using it)
	var shitWorkaround = new FunkinShader('
	#pragma header
	uniform vec3 poop;
	void main() {
		gl_FragColor = texture2D(bitmap, openfl_TextureCoordv);
		gl_FragColor.rgb = mix(poop.rgb, gl_FragColor.rgb, gl_FragColor.a);
		gl_FragColor.a = 1.0;
	}
	');
	shitWorkaround.poop = getRGBArray(game.camera.bgColor);
	game.camera.addShader(shitWorkaround);
	game.camera.bgColor = 0x0;
}

var time:Float = 0.0;
var done = false;
function postDraw(_) {
	retry.draw();
	texto.draw();
}


function update(elapsed) {
	time += elapsed;
	retry.update(elapsed);

	retry.setPosition(this.x, this.y);
	retry.x -= retry.width * .5;
	retry.y -= retry.height * .5;
	retry.x += 520;
	retry.y += 300;
	retry.y += FlxMath.fastSin(time * 1.5) * 20;
	if (done != (done = GameOverSubstate.instance.isEnding)) {
		onEnd();
	}

	if (this.getAnimName() == 'deathLoop') {
		retry.alpha = CoolUtil.fpsLerp(retry.alpha, 1, 0.1);
	}
	texto.alpha = retry.alpha;
	texto.setPosition(retry.x, retry.y);
	texto.x += retry.width * .5;
	texto.y += retry.height * .5;
    texto.x -= texto.width * .5;
    texto.y -= texto.height * .5;
	texto.effects[0].effectTime += elapsed * 3;
}

function onEnd() {
	retry.setColorTransform(0, 0, 0, 1, 255, 51, 102);
}
