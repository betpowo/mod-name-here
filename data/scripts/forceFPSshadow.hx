import funkin.backend.system.framerate.Framerate;
import openfl.display.Bitmap;
import openfl.display.BitmapData;

public var persistentBG:Bitmap;

function create() {
	persistentBG = new Bitmap(Framerate.__bitmap);
	persistentBG.alpha = 0.5;
	Framerate.instance.addChildAt(persistentBG, 0);
}

function destroy() {
	Framerate.instance.removeChild(persistentBG);
}

function draw() {
	persistentBG.x = Framerate.instance.bgSprite.x;
	persistentBG.y = Framerate.instance.bgSprite.y;
	persistentBG.scaleX = Framerate.instance.bgSprite.scaleX;
	persistentBG.scaleY = Framerate.instance.bgSprite.scaleY;
	persistentBG.alpha = 0.5 - Framerate.instance.bgSprite.alpha;
}

function update() {
	// bandaid fix
	if (FlxG.keys.justPressed.F5)
		Framerate.instance.removeChild(persistentBG);
}
