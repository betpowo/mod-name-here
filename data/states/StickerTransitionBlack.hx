import funkin.backend.MusicBeatTransition;
import funkin.backend.scripting.Script;

// kill itself
MusicBeatTransition.script = '';

// swap out the script  . evil ik
transitionScript = Script.create(Paths.script("data/states/StickerTransition"));
transitionScript.setParent(this);
transitionScript.load();

transitionScript.get('onStickerSpawn').add((s) -> {
	s.color = 0x000000;
});

var buh = new FunkinSprite();
buh.makeSolid(FlxG.width, FlxG.height, 0xffffffff);
buh.blend = BlendMode.SUBTRACT;
buh.alpha = 0;
add(buh);
FlxTween.tween(buh, {alpha: 1}, 0.2, {startDelay: 0.8});