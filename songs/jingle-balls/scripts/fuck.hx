import funkin.backend.utils.AudioAnalyzer;
import flixel.util.FlxSpriteUtil;
import flixel.math.FlxRect;

var analyzer:AudioAnalyzer;
var levels = [];
var amen = FlxG.sound.load(Paths.sound('amen'));
function postCreate() {
	var couch = stage.getSprite('couch');
	var shit = 1.06;
	dad.scrollFactor.set(couch.scrollFactor.x * shit, couch.scrollFactor.y * shit);
	dad.zoomFactor = couch.zoomFactor * shit;

	var gift = new FunkinSprite(370, 465);
	gift.loadSprite(Paths.image(stage.spritesParentFolder + 'christmasBGAssets'));
	gift.addAnim('idle', 'bepo gift', 0, true);
	gift.playAnim('idle', true);
	gift.scrollFactor.copyFrom(couch.scrollFactor);
	gift.zoomFactor = couch.zoomFactor;
	gift.antialiasing = true;
	insert(members.indexOf(dad), gift);

	dad.x -= 100;
	dad.y -= 200;

	boyfriend.x -= 300;
	boyfriend.y += 100;
	boyfriend.scrollFactor.set(0.95, 0.95);

	// this is the worst thing ever
	var msGap = 5;
	var graphWidth = Math.floor(amen.length / msGap);
	analyzer = new AudioAnalyzer(amen, 512);
	amenSpr = new FunkinSprite();
	insert(members.indexOf(dad), amenSpr);
	amenSpr.makeGraphic(graphWidth, 100, FlxColor.TRANSPARENT, 'amen_break');
	for (i in 0...graphWidth) {
		levels.push(analyzer.analyze(i * msGap, (i + 1) * msGap));
		var l = levels[i];
		FlxSpriteUtil.drawRect(amenSpr, i, Std.int((amenSpr.height * 0.5) - (l * amenSpr.height * 0.5)), 1, Std.int(l * amenSpr.height), 0xFFffffff);
	}
	amenSpr.scale.x = 3;
	amenSpr.updateHitbox();
	amenSpr.exists = false;
	amenSpr.moves = true;
	amenSpr.velocity.x -= graphWidth * 0.96; // TODO: find a good calc
	amenSpr.clipRect = new FlxRect(0, 0, amenSpr.frameWidth, amenSpr.frameHeight);

	comboGroup.x -= 600;
	comboGroup.y -= 20;
}
var amenClipX = 0;
function doAmenBreak() {
	amenSpr.exists = true;
	amenSpr.setPosition(dad.x + dad.globalOffset.x, dad.y + dad.globalOffset.y);
	amenSpr.y -= amenSpr.height * 0.5;
	amenSpr.x += -160 + dad.width * 0.5;
	amenSpr.y += 80 + dad.height * 0.5;
	amenClipX = amenSpr.x + 15;
}
function postUpdate(elapsed) {
	if (!amenSpr.exists) return;
	amenSpr.clipRect = amenSpr.clipRect.set(0, 0, (amenClipX - amenSpr.x) / amenSpr.scale.x, amenSpr.frameHeight);
}