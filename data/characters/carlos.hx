if (debugMode) {
	return disableScript();
}

var self = this;
var initialX, initialY = 0;
var toAdd:Bool = true; // Using this just to make sure

function update(elapsed) {
	if (toAdd) {
		toAdd = false;
		initialX = self.x;
		initialY = self.y;
	}

	if (getAnimName() == 'idle')
		idleTime += elapsed;

	var mul = elapsed * 100;
	self.x += FlxG.random.float(-mul * 1.01, mul) * Math.max(idleTime * 3, 0) * (Options.flashingMenu ? 1 : 0.1);
	self.y += FlxG.random.float(-mul * 1.01, mul) * Math.max(idleTime * 3, 0) * (Options.flashingMenu ? 1 : 0.1);

	if (PlayState.instance != null) {
		var camGame = PlayState.instance.camGame;
		if (!isOnScreen(camGame)) {
			setPosition(initialX, initialY);
		}
	}
}

var idleTime = -1;

function onPlaySingAnim(e) {
	idleTime = -1;
}

function onJPEGSetup(e) {
	e.cancel();
}
