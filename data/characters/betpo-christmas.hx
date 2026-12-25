if (GameOverSubstate.instance == null) {
	return disableScript();
}
function postCreate() {
	var game = GameOverSubstate.instance;
	game.lossSFXName += '-betpo';
	game.gameOverSong += '-jolly';
	game.retrySFX += '-jolly';
}
var poop = false;

var __timer = 0;
var dist = 10;
var __distX, __distY, __distZ;
function draw(_) {
	__timer += FlxG.elapsed;
	__distX = Math.cos((Math.sin(__timer) + __timer) * 60) * 0.1 * (dist * dist);
	__distY = Math.sin((Math.sin(__timer) + __timer) * 40) * 0.1 * (dist * dist);
	__distZ = Math.sin((Math.sin(__timer) + __timer) * 36) * 0.02 * (dist * dist);
	this.x += __distX;
	this.y += __distY;
	this.angle += __distZ;
}
function postDraw(_) {
	this.x -= __distX;
	this.y -= __distY;
	this.angle -= __distZ;
	dist = CoolUtil.fpsLerp(dist, 0, 0.04);

	// "invalid acces to field x" my ass
	if (poop != (poop = true)) {
		var game = GameOverSubstate.instance;
		game.camFollow.x += 160;
		game.camFollow.y -= 50;
		FlxG.camera.followEnabled = true;
		FlxTween.tween(FlxG.camera, {zoom: 0.8}, 2, {ease: FlxEase.expoOut});
	}
}

// ?????
function onTryDance(e) {
	e.cancel();
}