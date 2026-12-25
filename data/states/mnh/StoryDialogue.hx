import flixel.addons.text.FlxTypeText;
import flixel.text.FlxTextBorderStyle;
import funkin.menus.ui.effects.WaveEffect;

var cam = new FlxCamera();
var bgThing = new FunkinSprite();
var arrow = new FunkinSprite();
var text = new FlxTypeText(0, FlxG.height - 150, 800, 'aaaaaaaaaaaaaaaaaaa');
var title = new Alphabet(0, FlxG.height - 220, 'hi', 'silly');
var startTyping = false;
var npc = data.npc;
var dialogue = [];
function create() {
	FlxG.cameras.add(cam, false);
	cameras = [cam];
    cam.bgColor = 0;

    bgThing.loadSprite(Paths.image('menus/transitionSpr'));
    add(bgThing);

    bgThing.setGraphicSize(FlxG.width, 300);
    bgThing.updateHitbox();
    bgThing.y = FlxG.height - bgThing.height;
    bgThing.flipY = true;
    bgThing.colorTransform.color = 0xffffff;
    bgThing.blend = BlendMode.SUBTRACT;

    bgThing.alpha = 0;
    FlxTween.tween(bgThing, {alpha:1}, 0.2);

    for (i in npc.extra['data'].node.elementsNamed('line')) {
        dialogue.push(StringTools.trim(i.firstChild().nodeValue));
    }
    add(text);
    text.screenCenter(0x01);
    text.font = Paths.font('sillyfont.ttf');
    text.size = 32;
    text.borderSize = 4;
    text.borderStyle = FlxTextBorderStyle.OUTLINE;
    text.sounds = [FlxG.sound.load(Paths.sound('mnh-dialogue'), Options.volumeSFX)];

    var sound = FlxG.sound.play(Paths.sound('editors/windowClose'), Options.volumeSFX);
    sound.pitch = 0.85;
    sound.onComplete = () -> {
        startTyping = true;
        advance();
    };

    arrow.loadSprite(Paths.image('menus/storymenu/npc-dialogue'));
    arrow.x = FlxG.width - arrow.width - 50;
    arrow.alpha = 0;
    add(arrow);

    title.text = npc.extra['data'].node.get('name') ?? '';
    title.scale.set(0.5, 0.5);
    title.updateHitbox();
    title.screenCenter(0x01);
    title.effects.push(new WaveEffect(0, 5, 5));
    title.alpha = 0;
    title.color = FlxColor.fromString(npc.extra['data'].node.get('color') ?? '#ffffff');
    FlxTween.tween(title, {alpha:1}, 0.1);
    add(title);
}
function update(elapsed) {
    arrow.y = FlxG.height - 50 - arrow.height - Math.abs(Math.sin(Conductor.curBeatFloat * Math.PI)) * 20;
    if (!startTyping) return;
    arrow.alpha = lerp(arrow.alpha, text._typing ? 0 : 1, 0.2);
    if (FlxG.mouse.justPressed || controls.ACCEPT) {
        if (text._typing) text.skip();
        else {
            advance();
            FlxG.sound.play(Paths.sound('quick-panel/close-tab-click'), Options.volumeSFX * 0.6);
        }
    }
}

function advance() {
    if (dialogue.length < 1) {
        startTyping = false;
        data.onClose();
        for (i in [bgThing, text, arrow, title]) {
            FlxTween.tween(i, {alpha: 0}, 0.25, {ease: FlxEase.sineIn});
        }
        new FlxTimer().start(0.25, () -> {
            FlxG.cameras.remove(cam);
            close();
        });
        var sound = FlxG.sound.play(Paths.sound('editors/windowClose'), Options.volumeSFX);
        sound.pitch = sound.length / 250;
        return;
    }
    var line = dialogue.shift();
    text.resetText(line);
    text.start();
}