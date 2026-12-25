import funkin.editors.charter.Charter;
var locks = [
	/*
	{
		sprite: FunkinSprite,
		alphabet: Alphabet,
		time: 1000,
		strumLine: StrumLine
	}
	*/
];
var rgbShader:FunkinShader;
var turdShader:FunkinShader;
var turdParticleGroup = new FlxSpriteGroup();
function postCreate() {
	for (event in events) {
		if (event.name == 'H-Man Event') {
			if (PlayState.chartingMode && Charter.startHere && event.time < Charter.startTime) {
				continue;
			}
			var data = {
				sprite: new FunkinSprite(),
				alphabet: new Alphabet(0, 2000, event.params[1], 'silly'),
				time: event.time,
				strumLine: strumLines.members[event.params[0]],
				__added: false
			}
			data.sprite.loadSprite(Paths.image('game/effects/h-man/turd'));
			data.sprite.antialiasing = true;
			data.sprite.addAnim('idle', 'turd0', 12, true);
			data.sprite.addAnim('fill', 'turd_fill_texture', 0, true);
			data.sprite.playAnim('idle', true);
			data.sprite.updateHitbox();
			setupShittyShader(data.sprite);
			data.sprite.camera = data.alphabet.camera = camHUD;
			data.sprite.y += 2000;
			locks.push(data);
		}
	}
	// events are in reverse order
	locks.reverse();

	rgbShader = FunkinShader.fromFile('rgbPalette');
	rgbShader.mult = 1;
	rgbShader.r = getRGBArray(0xff3333);
	rgbShader.g = getRGBArray(-1);
	rgbShader.b = getRGBArray(0x330044);

	insert(members.indexOf(strumLines) + 1, turdParticleGroup);
	turdParticleGroup.camera = camHUD;

	for (s in strumLines.members) {
		var chain = new FunkinSprite();
		chain.loadSprite(Paths.image('game/effects/h-man/chain'));
		chain.antialiasing = true;
		chain.alpha = 0;
		chain.health = 1;
		chain.updateHitbox();
		s.extra['chain'] = chain;
		insert(members.indexOf(strumLines) + 1, chain);
		chain.camera = camHUD;
		setupChainShader(chain);

		var keycap = new FunkinSprite();
		keycap.loadSprite(Paths.image('game/effects/h-man/h-keycap'));
		keycap.antialiasing = true;
		keycap.addAnim('idle', 'turd_keycap', 12, true, false, [0], 0, 20);
		keycap.addAnim('press', 'turd_keycap', 12, false, false, [1, 0], 0, 20);
		keycap.playAnim('idle', true);
		keycap.scale.set(s.strumScale * 0.9, s.strumScale * 0.9);
		keycap.alpha = 0;
		keycap.updateHitbox();
		s.extra['keycap'] = keycap;
		insert(members.indexOf(chain) + 1, keycap);
		keycap.camera = camHUD;
	}
}
var trackedCurBeat = -1; // for cpu
function postUpdate(elapsed) {
	if (turdShader != null) {
		turdShader.texOffset += elapsed * 0.2;
	}
	var elapsed = elapsed; // ughhh
	turdParticleGroup.forEachAlive((p) -> {
		if ((p.health -= elapsed) <= 0) {
			if (p.animation.name == 'idle') {
				p.playAnim('pop', true);
			} else {
				if ((p.globalCurFrame == 4) && p.moves) {
					p.moves = false;
					FlxG.sound.play(Paths.sound('mnh-dialogue'), 0.4).pitch = FlxG.random.float(0.9, 1.75);
				}
				if (p.animation.finished) p.kill();
			}
		}
	});
	for (lock in locks) {
		var swidth = lock.strumLine.members.length * 160 * 0.7 * lock.strumLine.strumScale;
		var sheight = 155 * 0.7 * lock.strumLine.strumScale;
		if (lock.__added) {
			lock.sprite.x = lock.strumLine.startingPos.x + ((swidth - lock.sprite.width) * 0.5);
			lock.sprite.y = lock.strumLine.startingPos.y + ((sheight - lock.sprite.height) * 0.5);
			lock.sprite.y += (lock.time - Conductor.songPosition) * 0.45 * scrollSpeed;

			lock.alphabet.x = lock.strumLine.startingPos.x + ((swidth - (lock.alphabet.textWidth * lock.alphabet.scale.x)) * 0.5);
			lock.alphabet.y = lock.strumLine.startingPos.y + ((sheight - (lock.alphabet.textHeight * lock.alphabet.scale.y)) * 0.5);
			lock.alphabet.y += (lock.time - Conductor.songPosition) * 0.45 * scrollSpeed;

			lock.sprite.visible = lock.alphabet.visible = lock.strumLine.visible;
			continue;
		}
		if ((lock.time - lock.strumLine.notes.limit) >= Conductor.songPosition) {
			insert(members.indexOf(strumLines) + 1, lock.alphabet);
			insert(members.indexOf(strumLines) + 1, lock.sprite);
			lock.sprite.setGraphicSize(swidth + 30, lock.sprite.height * lock.strumLine.strumScale);
			lock.alphabet.scale.set(lock.strumLine.strumScale * 0.8, lock.strumLine.strumScale * 0.8);
			lock.alphabet.updateHitbox();

			lock.__added = true;
		}
	}
	for (s in strumLines.members) {
		s.extra['struggleShake'] = lerp(s.extra['struggleShake'] ?? 0, 0, 0.06);
        var struggleShake = s.extra['struggleShake'];
        for (n in s.members) {
			n.frameOffset.set(
    	        FlxG.random.float(0, struggleShake * 0.3) * FlxG.random.sign(),
    	        FlxG.random.float(0, struggleShake) * FlxG.random.sign()
    	    );
		}
		doOtherEffects(s, elapsed);
		if (!s.cpu || (s.extra['blocked'] != true)) continue;
		for (n in s.members) {
			n.shader = rgbShader;
			if (n.animation.name != 'pressed') {
				n.playAnim('pressed', true);
			}
		}
		if (s.extra['presses'] == null) {
			s.extra['presses'] = 0;
		}
		if (trackedCurBeat != (trackedCurBeat = curBeat)) {
			pressStrumLine(s);
			if (s.extra['presses'] == null) {
				for (n in s.members) {
					n.playAnim('static', true);
				}
			} 
		}
	}
}

function onEvent(event) {
	switch (event.event.name) {
		case 'H-Man Event':
			if (PlayState.chartingMode && Charter.startHere && event.event.time < Charter.startTime) return;
			var lock = locks.shift();
			if (!lock.strumLine.visible) return;
			lock.strumLine.extra['blocked'] = true;
			lock.strumLine.extra['presses'] = event.event.params[1] ?? 10;
			lock.strumLine.extra['chain'].health = lock.strumLine.extra['presses'];
			lock.strumLine.extra['chain'].shader.barThing = 1;
			lock.strumLine.extra['struggleShake'] += 10;
			lock.sprite.colorTransform.color = 0xffffff;
			FlxTween.tween(lock.sprite, {alpha: 0, "scale.x": lock.sprite.scale.x * 1.2, "scale.y": lock.sprite.scale.y * 1.2}, 1, {
				ease: FlxEase.sineOut,
				onComplete: (_) -> {
					_.cancel(); // crash prevention cus were destroying the sprite
					remove(lock.sprite);
					lock.sprite.destroy();
				}
			});
			lock.alphabet.kill();
			remove(lock.alphabet);
			lock.alphabet.destroy();
			for (i in 0...20) {
				spawnTurdParticle(lock.strumLine);
			}
			FlxG.sound.play(Paths.sound('pixel/ANGRY'), 0.7);
	}
}

#if BORJA_CONTROLLER_SUPPORT
import flixel.input.gamepad.FlxGamepadInputID;
#end
function onInputUpdate(e) {
    if (e.strumLine.extra['blocked']) {
        for (i in 0...(e.justPressed.length)) e.justPressed[i] = false;
        for (i in 0...(e.pressed.length)) {
			e.pressed[i] = true;
			e.strumLine.members[i].shader = rgbShader;
		}
        for (i in 0...(e.justReleased.length)) e.justReleased[i] = false;

		if (mobile ? FlxG.mouse.justPressed : (
				#if BORJA_CONTROLLER_SUPPORT
				((FlxG.gamepads.anyJustPressed(FlxGamepadInputID.LEFT_STICK_CLICK) ||
				  FlxG.gamepads.anyJustPressed(FlxGamepadInputID.RIGHT_STICK_CLICK))) ||
				#end
				e.strumLine.controls.getJustPressed('h_spam')
			)) {
			pressStrumLine(e.strumLine);
		}
    }
}

function onDadHit(e) {
	if (e.note.strumLine.extra['blocked']) {
		e.cancel();
		e.deleteNote = false;
	}
}

function shineStrumLine(strumLine) {
	for (s in strumLine.members) {
		FlxTween.cancelTweensOf(s.colorTransform);
		s.setColorTransform(1, 1, 1, s.alpha, 128, 64, 64, 0);
		FlxTween.tween(s.colorTransform, {redOffset: 0, greenOffset: 0, blueOffset: 0}, 1, {ease: FlxEase.expoOut});
	}
}

function setupShittyShader(sprite) {
	if (turdShader != null) {
		sprite.shader = turdShader;
		return;
	}
	sprite.playAnim('fill', true);
	turdShader = new FunkinShader('
	#pragma header
	uniform float texOffset;
	uniform vec4 bgUV;
	uniform vec2 texSize;
	void main() {
		vec2 uv = getCamPos(openfl_TextureCoordv);
		vec4 col = textureCam(bitmap, uv);

		vec2 ratio = _camSize.zw / texSize.xy;

		vec2 resUV = vec2(
			mix(bgUV.x, bgUV.x + bgUV.z, fract((texOffset / bgUV.z) + (uv.x * ratio.x))),
			mix(bgUV.y, bgUV.y + bgUV.w, fract((texOffset / bgUV.w) + (uv.y * ratio.y)))
		);
		vec4 tex = flixel_texture2D(bitmap, resUV);
		float al = tex.a;
		if (al <= 0.0) tex = vec4(0.0, 0.0, 0.0, 0.0);
		else tex = vec4(tex.r / al, tex.g / al, tex.b / al, 1.0);
		
		gl_FragColor = vec4(clamp(tex.rgb + vec3(col.r, col.g * 0.6, col.b * 0.8), 0.0, 1.0), 1.0) * col.aaaa;
	}
	');
	turdShader.bgUV = [
		sprite.frame.frame.x / sprite.graphic.width,
		sprite.frame.frame.y / sprite.graphic.height,
		sprite.frame.frame.width / sprite.graphic.width,
		sprite.frame.frame.height / sprite.graphic.height
	];
	turdShader.texSize = [sprite.frame.frame.width, sprite.frame.frame.height];
	turdShader.texOffset = 0;
	sprite.playAnim('idle');

	sprite.shader = turdShader;
}

function spawnTurdParticle(strumLine) {
	var sx = strumLine.startingPos.x;
	var sy = strumLine.startingPos.y;
	var swidth = strumLine.members.length * 160 * 0.7 * strumLine.strumScale;
	var sheight = 155 * 0.7 * strumLine.strumScale;

	var particle = turdParticleGroup.recycle(FunkinSprite);
	turdParticleGroup.add(particle);

	// FlxG.random.float() default arguments: 0, 1
	particle.x = FlxMath.lerp(sx, sx + swidth, FlxG.random.float());
	particle.y = FlxMath.lerp(sy, sy + sheight, FlxG.random.float());
	particle.loadSprite(Paths.image('game/effects/h-man/turd'));
	particle.antialiasing = true;
	particle.addAnim('idle', 'turd_particle', 24, false, false, [0]);
	particle.addAnim('pop', 'turd_particle', 24, false);
	particle.playAnim('idle', true);
	var sca = FlxG.random.float(0.5, 1);
	particle.scale.set(sca, sca);
	particle.updateHitbox();
	particle.health = FlxG.random.float(0, 2);
	particle.x -= particle.width * 0.5;
	particle.y -= particle.height * 0.5;

	particle.moves = true;
	particle.drag.set(70, 70);
	particle.velocity.set(FlxG.random.float(50, 150), 0);
	particle.velocity.degrees = FlxG.random.float(0, 360);
	particle.velocity.y *= 0.5;

	return particle;
}

function doOtherEffects(strumLine, elapsed) {
	var sx = strumLine.startingPos.x;
	var sy = strumLine.startingPos.y;
	var swidth = strumLine.members.length * 160 * 0.7 * strumLine.strumScale;
	var sheight = 155 * 0.7 * strumLine.strumScale;
	var keycap = strumLine.extra['keycap'];
	var chain = strumLine.extra['chain'];
	keycap.visible = strumLine.visible;

	keycap.alpha = lerp(keycap.alpha, strumLine.extra['blocked'] ? 1 : 0, 0.2);
	keycap.x = sx + (swidth - keycap.width) * 0.5;
	keycap.y = sy + (sheight - keycap.height) * 0.5;
	keycap.y += Math.sin(Conductor.songPosition * 0.004) * 5;

	chain.alpha = lerp(chain.alpha, strumLine.extra['blocked'] ? 1 : 0, 0.6);
	chain.visible = chain.alpha > 0.01;
	chain.x = sx;
	chain.y = sy;
	chain.setGraphicSize(swidth - 5, sheight);
	chain.updateHitbox();
	chain.shader.barThing = lerp(chain.shader.barThing, (strumLine.extra['presses'] ?? 0) / chain.health, 0.2);
	chain.shader.texOffset += elapsed;
}
function setupChainShader(sprite) {
	var shader = new FunkinShader('
	#pragma header
	uniform float texOffset;
	uniform float barThing;
	void main() {
		vec2 uv = getCamPos(openfl_TextureCoordv);
		vec2 ogUV = uv;
		float border = abs(ogUV.x - 0.5) * 2.0;
		float borderShit = pow(border, 64.0);
		uv.x = fract((ogUV.x * 6.28) + texOffset);
		uv.y = mix(ogUV.y * 3.14, 1.0 - ((1.0 - ogUV.y) * 3.14), (1.0 - borderShit) * (sin((ogUV.x * 18.0) - (texOffset * 2.0)) * 0.15) + 0.5);
		uv.y -= 0.5;
		uv.y *= (borderShit + 1.0);
		uv.y += 0.5;
		if (clamp(uv, 0.0, 1.0) != uv) {
			gl_FragColor = vec4(0.0);
			discard; return;
		}
		vec4 col = textureCam(bitmap, uv);
		col.rgb = mix(col.rgb, vec3(1.0, 0.2, 0.2) * col.a, smoothstep(0.97, 0.99, border));
		col.rgb += vec3((1.0 - barThing) * 1.2 * col.a);
		if (border > (1.0 - pow(1.0 - barThing, 1.5) + (sin((uv.y + texOffset) * 2.0) * 0.04))) col.rgb = vec3(1.0, 0.2, 0.2) * col.a;
		gl_FragColor = col;
	}
	');
	shader.texOffset = 0;
	shader.barThing = 1;
	sprite.shader = shader;
}

function breakChain(strumLine) {
	var sx = strumLine.startingPos.x;
	var sy = strumLine.startingPos.y;
	var swidth = strumLine.members.length * 160 * 0.7 * strumLine.strumScale;
	var sheight = 155 * 0.7 * strumLine.strumScale;

	FlxG.sound.play(Paths.sound('pixel/ANGRY_TEXT_BOX'), 0.7);

	for (i in 0...5) {
		var particle = new FunkinSprite();
		particle.camera = camHUD;

		// FlxG.random.float() default arguments: 0, 1
		particle.x = FlxMath.lerp(sx, sx + swidth, FlxG.random.float());
		particle.y = FlxMath.lerp(sy, sy + sheight, FlxG.random.float());
		particle.loadSprite(Paths.image('game/effects/h-man/chain'));
		particle.antialiasing = true;
		particle.scale.set(strumLine.strumScale * 0.7, strumLine.strumScale * 0.7);
		particle.updateHitbox();
		particle.x -= particle.width * 0.5;
		particle.y -= particle.height * 0.5;

		particle.moves = true;
		particle.velocity.set(FlxG.random.float(15, 50), 0);
		particle.angularVelocity = FlxG.random.float(-720, 720);
		particle.velocity.degrees = FlxG.random.float(-15, 15) - 90;
		particle.acceleration.y = 450;

		insert(members.indexOf(strumLine.extra['keycap']) + 1, particle);
		FlxTween.tween(particle, {alpha: 0}, FlxG.random.float(0.7, 1.4), {
			ease: FlxEase.sineIn,
			onComplete: (_) -> {
				_.cancel();
				remove(particle);
				particle.destroy();
			}
		});
	}
}

function pressStrumLine(strumLine) {
	CoolUtil.playMenuSFX(0, 0.5).pitch = FlxG.random.float(1.4, 1.8);
	strumLine.extra['presses'] -= 1;
	strumLine.extra['keycap'].playAnim('press', true);
	strumLine.extra['struggleShake'] += 7;
	shineStrumLine(strumLine);
	if (strumLine.extra['presses'] <= 0) {
		strumLine.extra['blocked'] = false;
		strumLine.extra['presses'] = null;
		for (i in 0...10) {
			spawnTurdParticle(strumLine).health = FlxG.random.float(0.02, 0.2);
		}
		strumLine.extra['struggleShake'] += 10;
		breakChain(strumLine);
	} else {
		for (s in strumLine.members) {
			s.playAnim('pressed', true);
		}
	}
}