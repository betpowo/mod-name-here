import Type;
import flixel.addons.display.FlxBackdrop;

var rgb:CustomShader = new CustomShader('rgbPalette');

function create() {
	rgb.mult = 1;
	rgb.r = getRGBArray(0x330033);
	rgb.g = getRGBArray(0x330033);
	rgb.b = getRGBArray(0x660066);
}

function postCreate() {
	for (i in [floor, ceiling]) {
		i.scrollFactor.set(0, 0.7);
	}

	var ceillights = new FlxBackdrop();
	ceillights.antialiasing = true;
	ceillights.frames = Paths.getFrames('stages/inside/christmas/christmasBGAssets');
	ceillights.animation.addByPrefix('idle', 'ceiling light', 0, true);
	ceillights.animation.play('idle', true);
	ceillights.repeatAxes = 0x01;
	ceillights.scrollFactor.set(0.7, ceiling.scrollFactor.y);
	ceillights.spacing.x = -2;
	insert(1, ceillights);

	ceillights.shader = lights.shader = rgb;

	forceComboXmlPos = true;
}

function measureHit(m) {
	var lightColors:Array<Int> = [0xff3366, 0xff6633, 0xffcc66, 0x66ff66, 0x6699ff, 0x6633ff];

	rgb.r = getRGBArray(rand(lightColors));
	rgb.g = getRGBArray(FlxColor.add(rand(lightColors), 0xFF555555) & 0xffffff);
}

function rand(a) {
	return a[FlxG.random.int(1, a.length) - 1];
}
