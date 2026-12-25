import haxe.io.Path;

function new() {
	if (FlxG.save.data.choiceExample == 'jersey') importScript('data/scripts/jersey');
	if (mobile && FlxG.save.data.touchGameplay) importScript('data/scripts/mobile');
	if (FlxG.random.bool(0.01)) importScript('data/scripts/skeleton');
}

// force these scripts to exist if they werent found
function create() {
	for (name in ['Camera Movement', 'Camera Zoom']) {
		if (scripts.getByName(name + '.hx') == null) {
			// trace('bah'+name);
			importScript('data/events/' + name);
		}
	}
	camGame.bgColor = CoolUtil.getColorFromDynamic(stage?.stageXML?.get('bgColor') ?? 0);
}

function postCreate() { // ???????????????
	healthBar.unbounded = true;
	if (defaultUIs.indexOf(currentUI) == -1)
		return;
	for (i in iconArray) {
		var iconScale = 1;
		i.bump = () -> {
			iconScale = 1.2;
			i.scale.set(i.defaultScale * iconScale, i.defaultScale * iconScale);
		}
		i.updateBump = () -> {
			iconScale = Math.max(1, iconScale - FlxG.elapsed);
			var scaleX = i.defaultScale * i.frameWidth * iconScale;
			var scaleY = i.defaultScale * i.frameHeight * iconScale;
			i.setGraphicSize(scaleX, scaleY);
			i.updateHitbox();
			i.height = i.defaultScale * i.frameHeight; // FUCK. downscroll
			var diffX = (i.scale.x - i.defaultScale);
			var diffY = (i.scale.y - i.defaultScale);
			i.offset.x -= (i.extraOffsets.x + (26 / i.defaultScale)) * diffX * (i.isPlayer ? -1 : 1);
			i.offset.y += (i.frameHeight + (i.extraOffsets.y * 0.5)) * diffY * 0.5;
		}
	}
	for (i in [scoreTxt, missesTxt, accuracyTxt]) {
		i.x = Std.int(i.x);
	}
	PauseSubState.script = 'data/states/pause/default';
}

function onPostCountdown(e) {
	if (defaultUIs.indexOf(currentUI) == -1)
		return;
	if (e.spriteTween != null) {
		e.spriteTween.cancel();
		var ev = e;
		e.spriteTween = FlxTween.tween(e.sprite, {alpha: 0}, Conductor.crochet * 0.00075, {
			ease: FlxEase.cubeInOut,
			onComplete: (_) -> {
				if (ev.sprite != null) {
					remove(ev.sprite, true);
					ev.sprite.destroy();
				}
			}
		});
		e.sprite.camera = camHUD;
	}
}

function onPostEvent(e) {
	if (defaultUIs.indexOf(currentUI) == -1) return;
	if (e.event.name != 'Character Change' || e.event.params[1] != 0 || e.event.params[0] > 1)
		return;

	for (icon in iconArray) {
		icon.y = healthBar.y - (icon.height / 2);
		add(icon);
	}
}

function destroy() {
	camGame.bgColor = 0;
}

public var gameOverBGColor = 0;
function onPostGameOver() {
	camGame.bgColor = gameOverBGColor;
}