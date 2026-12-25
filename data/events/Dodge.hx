import funkin.editors.charter.Charter;
import flixel.math.FlxRect;

var poopShader:FunkinShader = new FunkinShader(
'
#pragma header
uniform float timeOffset;
void main() {
	vec2 uv = getCamPos(openfl_TextureCoordv);
	vec4 col = textureCam(bitmap, uv);

	vec3 poop = mix(vec3(0.0, 0.3, 0.5), vec3(0.5, 0.7, 0.8), smoothstep(0.0, 0.2,
		cos((uv.x + sin(uv.y + timeOffset) * 2.0) * 9.0 + timeOffset * 6.0)
	));
	col.rgb = col.r * vec3(0.0, 0.1, 0.4) + col.g * vec3(1.0) + col.b * poop;

	gl_FragColor = col;
}
');
poopShader.timeOffset = 0;

var dodgeGroup = new FlxSpriteGroup();
var dodges = [];
function postCreate() {
	for (event in events) {
		if (event.name == 'Dodge') {
			if (PlayState.chartingMode && Charter.startHere && event.time < Charter.startTime) {
				continue;
			}
			var data = {
				sprite: null,
				time: event.time,
				strumLine: strumLines.members[event.params[0]],
				__hit: false
			}
			dodges.push(data);
		}
	}
	// events are in reverse order
	dodges.reverse();

	insert(members.indexOf(strumLines)/* + 1*/, dodgeGroup);
	dodgeGroup.camera = camHUD;
}
var trackedCurBeat = -1; // for cpu
function postUpdate(elapsed) {
	if (poopShader != null) {
		poopShader.timeOffset += elapsed;
	}
	var elapsed = elapsed; // ughhh
	var i:Int = 0;
	if (dodges.length < 1) return;
	while (i < dodges.length) {
		var dodge = dodges[i++];
		if ((dodge.time - dodge.strumLine.notes.limit) >= Conductor.songPosition) break;

		var swidth = dodge.strumLine.members.length * 160 * 0.7 * dodge.strumLine.strumScale;
		var sheight = 155 * 0.7 * dodge.strumLine.strumScale;
		final hitWindow = dodge.strumLine.hitWindow * 0.4; // *evil laugh*
		if (dodge.sprite != null) {
			dodge.sprite.x = dodge.strumLine.startingPos.x + ((swidth - dodge.sprite.width) * 0.5);
			dodge.sprite.y = dodge.strumLine.startingPos.y + ((sheight - dodge.sprite.height) * 0.5);
			dodge.sprite.y += (dodge.time - Conductor.songPosition) * 0.45 * scrollSpeed;

			dodge.sprite.visible = dodge.strumLine.visible;

			if ((dodge.strumLine.cpu && dodge.time <= Conductor.songPosition) || ((dodge.strumLine.controls.getJustPressed('bat')) &&
				(Math.abs(dodge.time - Conductor.songPosition) <= hitWindow))) {
				pressStrumLine(dodge);
				dodges.shift();
			} else if ((Conductor.songPosition - dodge.time) > hitWindow) {
				missStrumLine(dodge);
				dodges.shift();
			}
		} else addDodgeSpriteTo(dodge, swidth);
	}
}

#if BORJA_CONTROLLER_SUPPORT
import flixel.input.gamepad.FlxGamepadInputID;
#end

var __sharedRect = new FlxRect();
function addDodgeSpriteTo(dodge, swidth) {
	dodge.sprite = dodgeGroup.recycle(FunkinSprite);
	dodge.sprite.loadSprite(Paths.image('game/effects/seabreeze/space-mechanic'));
	dodge.sprite.addAnim('idle', 'space-mechanic', 12, true);
	dodge.sprite.playAnim('idle', true);
	dodge.sprite.antialiasing = true;
	dodge.sprite.scale.set(0.7, 0.7);
	dodge.sprite.updateHitbox();
	dodge.sprite.width = 400;
	dodge.sprite.clipRect = __sharedRect;
	final border = 144;
	dodge.sprite.onDraw = (s) -> {
		var ogX = s.x;
		var ogScaleX = s.scale.x;
		var ogOffsetX = s.offset.x;
		s.clipRect = s.clipRect.set(0, 0, border, s.frameHeight);
		s.x -= border * s.scale.x;
		s.draw();
		s.x = ogX;
		s.clipRect = s.clipRect.set(border, 0, s.frameWidth - border * 2, s.frameHeight);
		s.scale.x = s.width / s.clipRect.width;
		s.offset.x = -0.5 * (s.width - s.frameWidth);
		s.draw();
		s.scale.x = ogScaleX;
		s.offset.x = ogOffsetX;
		s.clipRect = s.clipRect.set(s.frameWidth - border, 0, border, s.frameHeight);
		s.x = ogX - s.clipRect.x * s.scale.x + s.width;
		s.draw();
		s.x = ogX;
		
	}
	dodge.sprite.width = swidth - 50 * dodge.strumLine.strumScale;
	dodge.sprite.alpha = 1;
	dodge.sprite.blend = null;
	dodge.sprite.shader = poopShader;
	dodge.sprite.y = FlxG.height * 2;
	dodgeGroup.add(dodge.sprite);
}

import funkin.backend.scripting.EventManager;
import funkin.backend.scripting.events.CancellableEvent;
function pressStrumLine(dodge) {
	var ev = EventManager.get(CancellableEvent);
	ev.data.dodge = dodge;
	if (gameAndCharsEvent('onDodgeHit', ev).cancelled) return;

	dodge.strumLine.addHealth(0.1);
	songScore += 1500;

	CoolUtil.playMenuSFX(2, 0.6).pitch = FlxG.random.float(0.6, 0.8);
	CoolUtil.playMenuSFX(0, 0.8).pitch = FlxG.random.float(1.4, 1.6);
	dodge.sprite.blend = BlendMode.OVERLAY;
	var poop = dodge.sprite;
	FlxTween.tween(dodge.sprite, {width: dodge.sprite.width + 50, x: dodge.sprite.x - 25, alpha: 0}, 0.5, {
		ease: FlxEase.expoOut,
		onComplete: (_) -> {
			_.cancel();
			poop.kill();
		}
	});
	
	for (i in dodge.strumLine.characters) {
		i?.playAnim('dodge', true);
	}
}

function missStrumLine(dodge) {
	var ev = EventManager.get(CancellableEvent);
	ev.data.dodge = dodge;
	if (gameAndCharsEvent('onDodgeMiss', ev).cancelled) return;

	dodge.strumLine.addHealth(-0.8);
	songScore -= 2500;
	FlxG.sound.play(Paths.soundRandom('missnote', 1, 3), Options.volumeSFX * 0.7);
	dodge.sprite.kill();

	for (i in dodge.strumLine.characters) {
		i?.playAnim('hurt', true);
	}
}