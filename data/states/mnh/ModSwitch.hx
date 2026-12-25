import flixel.system.FlxAssets;
import flixel.FlxObject;
import flixel.text.FlxTextBorderStyle;
import funkin.backend.assets.ModsFolder;
import openfl.filters.BlurFilter;
 

var mods = [];
var addons = [];
var mainAddons = [];
var addonChecks = [];
var texts = [];
var blurs = [];
var selected = 0;
var inAddons = false;
var canSelect = false;
var selector = null;
var statix = new FunkinSprite(0, 0, Paths.image('menus/static'));
var stxSound = FlxG.sound.load(Paths.sound('static'));
var camFollow:FlxObject = new FlxObject(0, 0, 0, 0);
var cam = new FlxCamera();
var beep = FlxG.sound.load(FlxAssets.getSound('flixel/sounds/beep'));
var backText = '?:/';
var addonOnText = '*';
var addonOffText = '°';
var addonOffColor = 0x525252;
var addonOnColor = 0xff6633;
var offColor = 0xff3366;
var onColor = 0x33ff66;
var disabledAddonsCopy;
function create() {
	FlxG.cameras.add(cam, false);
	camera = cam;
	mods = ModsFolder.getModsList();
	if (mobile)
		mods.push(backText);
	mods.push(null);

	var bg = new FlxSprite(0, 0).makeSolid(FlxG.width, FlxG.height, 0xFF000000);
	bg.updateHitbox();
	bg.scrollFactor.set();
	add(bg);

	for (i => v in mods) {
		var targetText:String = v ?? translate('mods.disableMods');
		if (v == backText)
			targetText = translate('mods.backButton');
		var t = setupText(targetText);
		if (v == null) {
			t.color = offColor;
		} else if (v == backText || v == ModsFolder.currentModFolder) {
			t.color = onColor;
		}
		t.alpha = 0.2;
		t.setPosition(50, 50 + (40 * i));
		texts.push(t);
		add(t);
	}
	mainAddons = Paths.getFolderDirectories(Main.pathBack + 'addons');
	addons = mainAddons.concat(Paths.getFolderDirectories('addons'));
	disabledAddonsCopy = Options.disabledAddons.copy();
	for (i => v in addons) {
		var t = setupText(v);
		t.color = disabledAddonsCopy.contains(v) ? addonOffColor : (i >= mainAddons.length ? 0xffffff : addonOnColor);
		t.alpha = 0.2;
		t.setPosition(FlxG.width - 50 - t.width - 30, 50 + (40 * i));
		texts.push(t);
		add(t);

		var t = setupText(disabledAddonsCopy.contains(v) ? addonOffText : addonOnText);
		t.color = disabledAddonsCopy.contains(v) ? offColor : onColor;
		t.alpha = 0.2;
		t.setPosition(FlxG.width - 50 - t.width - 6, 55 + (40 * i));
		addonChecks.push(t);
		add(t);
	}

	selector = setupText('>');
	add(selector);

	add(statix);
	statix.visible = false;
	statix.scrollFactor.set();

	stxSound.looped = true;
	stxSound.play();
	stxSound.volume = 0;

	FlxG.sound.music.volume = FlxG.sound.music.pitch = 0;
	doStatic(0.25, () -> {
		canSelect = true;
	});

	camFollow.x = FlxG.width * 0.5;
	camFollow.y = FlxG.height * 0.5;

	camera.follow(camFollow, null, 0.4);
	var margin = 50;
	camera.deadzone.set(0, margin, camera.width, camera.height - (margin * 2.5));

	changeSelection(mods.indexOf(ModsFolder.currentModFolder));
	camera.snapToTarget();
}

function setupText(v) {
	var t = new FunkinText();
	var b = new FunkinText();

	for (i in [t, b]) {
		i.size = 32;
		i.font = Paths.font('5by7.ttf');
		i.borderColor = 0x000000;
		i.borderSize = 0;
		i.text = v;
		i.blend = BlendMode.ADD;
	}

	b.textField.filters = [new BlurFilter(5, 5, 1)];
	blurs.push({text: b, tracker: t});
	add(b);

	return t;
}

function update(elapsed) {
	if (statix.visible) {
		statix.flipX = FlxG.random.bool(50);
		statix.flipY = FlxG.random.bool(50);
	}

	if (!canSelect)
		return;

	if (controls.DOWN_P || FlxG.mouse.wheel == -1)
		changeSelection(1);
	if (controls.UP_P || FlxG.mouse.wheel == 1)
		changeSelection(-1);
	if (controls.CHANGE_MODE && addons.length > 0) {
		inAddons = !inAddons;
		changeSelection(0);
		beep.pitch = 2 / 3;
		beep.play(true);
	}
	if (controls.ACCEPT) {
		if (inAddons) {
			var i = selected - mods.length;
			if (disabledAddonsCopy.contains(addons[i])) {
				disabledAddonsCopy.remove(addons[i], true);
				texts[selected].color = (i >= mainAddons.length ? 0xffffff : addonOnColor);
				addonChecks[i].text = addonOnText;
				addonChecks[i].color = onColor;
				beep.pitch = 0.4;
				beep.play(true);
			} else {
				disabledAddonsCopy.push(addons[i], true);
				texts[selected].color = addonOffColor;
				addonChecks[i].text = addonOffText;
				addonChecks[i].color = offColor;
				beep.pitch = 0.25;
				beep.play(true);
			}
		} else {
			canSelect = false;
			if (mods[selected] != backText) {
				doStatic(0.6, () -> {
					FlxG.camera.visible = false;
					Options.disabledAddons = disabledAddonsCopy;
					ModsFolder.switchMod(mods[selected]);
				});
			} else {
				exit();
			}
		}
	}

	if (controls.BACK || FlxG.mouse.justPressedRight) {
		canSelect = false;
		exit();
	}

	for (x => i in addonChecks) {
		i.alpha = texts[x + mods.length].alpha;
	}

	for (i in blurs) {
		i.text.setPosition(i.tracker.x, i.tracker.y);
		i.text.color = i.tracker.color;
		i.text.alpha = i.tracker.alpha * FlxG.random.float(0.7, 1);
		i.text.flipX = i.tracker.flipX;
		i.text.flipY = i.tracker.flipY;
		if (i.text.text != i.tracker.text) {
			i.text.text = i.tracker.text;
		}
	}
}

function exit() {
	doStatic(0.2, () -> {
		camFollow.setPosition(FlxG.width * 0.5, FlxG.height * 0.5);
		camera.snapToTarget();
		FlxG.sound.music.volume = FlxG.sound.music.pitch = 1;
		close();
	});
}

var lastInAddons = null;
function changeSelection(ch) {
	var t = texts[selected];
	t.alpha = 0.2;

	selected = FlxMath.wrap(selected + ch, 0, (inAddons ? addons : mods).length - 1);
	if (inAddons) selected += mods.length;

	lastInAddons = inAddons;
	var t = texts[selected];
	t.alpha = 1;

	selector.text = inAddons ? '<' : '>';
	selector.setPosition(inAddons ? (t.x + t.width + 30) : (t.x - 30), t.y - 4);
	selector.color = inAddons ? 0xffffff : t.color;
	camFollow.y = t.y;

	beep.pitch = 1;
	beep.play(true);
}

function doStatic(t, c) {
	statix.visible = true;
	stxSound.volume = 1;
	stxSound.pitch = FlxG.random.float(0.4, 2);
	var callback = c;
	new FlxTimer().start(t, (_) -> {
		statix.visible = false;
		stxSound.volume = 0;

		if (callback != null)
			callback();
	});
}

function destroy() {
	FlxG.cameras.remove(cam);
	cam.destroy();
}
