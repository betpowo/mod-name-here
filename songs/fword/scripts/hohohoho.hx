import animate.internal.elements.FlxSpriteElement;
import CustomTrail;

var present = new FunkinSprite(-80, -90);
present.antialiasing = true;
present.loadSprite(Paths.image('characters/secret/xmas/fword/throwables'));
present.addAnim('frames', '', 0, false);
present.playAnim('frames', true);
present.updateHitbox();

var stash = new FunkinSprite(90, 690);
stash.antialiasing = true;
stash.loadSprite(Paths.image('characters/secret/xmas/fword/stash'));
stash.addAnim('idle-loop', 'stash0', 24, true);
stash.playAnim('idle-loop', true);
stash.updateHitbox(); // to get rotating origin right
stash.addAnim('idle', 'stash spawn', 24, false, null, null, 813, 482);
stash.playAnim('idle', true);
stash.extra['shake'] = 0;
stash.onDraw = function (s) {
    final offX = FlxG.random.float(0, stash.extra['shake']) * FlxG.random.sign();
    final offY = FlxG.random.float(0, stash.extra['shake']) * FlxG.random.sign();
    final offZ = FlxG.random.float(0, stash.extra['shake']) * FlxG.random.sign() * 0.4;
    s.x += offX; s.y += offY; s.angle += offZ;
    s.draw();
    s.x -= offX; s.y -= offY; s.angle -= offZ;
}

// the present in world space, aka not in the atlases (when being thrown)
var __worldPresent = FunkinSprite.copyFrom(present);
var evilTrail2:CustomTrail;

function postCreate() {
    present.animation.pause();
    present.animation.curAnim.curFrame = FlxG.random.int(1, present.frames.frames.length) - 1;
    present.visible = false; // do not make it visible for the first throw

    var element:FlxSpriteElement = new FlxSpriteElement(present);
    final char = strumLines.members[3].characters[0];

    for (i in [dad, boyfriend, char]) {
        var symbolItem = i.library.getSymbol('baxter/__thrown-obj');
        var layer = symbolItem.timeline.getLayer(0);

        layer.forEachFrame(function (frame) {
            frame.forEachElement(function (elem) {
                elem.visible = false;
            });
            frame.add(element);
        });
    }

    __worldPresent.alpha = 0;
    __worldPresent.active = __worldPresent.moves = false;

    var __lastBFAnim = 'idle';
    boyfriend.animation.onPlay.add(function(a) {
        if ((__lastBFAnim == 'hurt') && present.visible) {
            var __missedPresent = FunkinSprite.copyFrom(present);
            __missedPresent.moves = true;
            __missedPresent.setPosition(1400, 550);
            __missedPresent.globalCurFrame = __lastPresentFrame;
            __missedPresent.animation.pause();
            
            __missedPresent.velocity.set(FlxG.random.float(100, 200) * FlxG.random.sign(), FlxG.random.float(-400, -500));
            __missedPresent.acceleration.y = 1500;
            __missedPresent.angularVelocity = FlxG.random.float(15, 60) * FlxG.random.sign();

            insert(members.indexOf(boyfriend) + 1, __missedPresent);

            CoolUtil.playMenuSFX(2).pitch = FlxG.random.float(1.4, 1.7);
            FlxTween.tween(__missedPresent, {alpha: 0}, 0.1, {startDelay: 2, ease: FlxEase.sineIn, onComplete: function(_) {
                _.cancel();
                remove(__missedPresent, true);
                __missedPresent.destroy();
            }});
        }
        __lastBFAnim = a;
    });

    char.animation.onFrameChange.add(function (a, b, c) {
        if (a == 'first-throw' && b == 20) dad.alpha = 0;
        if (a == 'idea' && b == 41) stash.revive();
    });

    evilTrail2 = new CustomTrail(__worldPresent);
    evilTrail2.interval = 0.016;
    evilTrail2.alphaStep = 0.1;
    insert(members.indexOf(boyfriend) + 1, evilTrail2);
    evilTrail2.memberAdded.add(function (a) {
        a.blend = BlendMode.SCREEN;
    });

    add(stash);
    stash.kill();
}

function bringHimBack() {
    present.visible = true; // heh
}

var __lastPresentFrame = null;
function onEvent(e) {
    if (e.event.name != 'Dodge') return;
    __worldPresent.visible = present.visible;
    __worldPresent.alpha = 1;
    if (!present.visible) return;

    // based on distance between dad and bf, dad should reach bf when
    // dodge hit window is immediately dropped
    var char = strumLines.members[opponentThrowingID].characters[0];
    var hitWindow = strumLines.members[e.event.params[0]].hitWindow * 0.4;
    var speed = (boyfriend.x - char.x) / (hitWindow * 0.001); // v = d/t .thank you school

    if (char.getAnimName() != 'throw-multiple') {
        char.playAnim('throwing', true);
        char.idleSuffix = '';
    } else {
        present.globalCurFrame = FlxG.random.int(1, present.frames.frames.length) - 1;
        stash.extra['shake'] += 8;
    }

    __worldPresent.setPosition(char.x + 200, 550);
    __worldPresent.velocity.x = speed;
    __worldPresent.angularVelocity = speed * 0.2;
    __worldPresent.globalCurFrame = present.globalCurFrame;
    __worldPresent.active = __worldPresent.moves = true;

    remove(__worldPresent);
    insert(members.indexOf(evilTrail2) + 1, __worldPresent);
}

function onDodgeMiss(e) {
    __worldPresent.visible = __worldPresent.active = __worldPresent.moves = false;
    __lastPresentFrame = present.globalCurFrame;
}

var opponentThrowingID = 0;
function doPickup(a) {
    var id = Std.parseInt(a) ?? 0;
    opponentThrowingID = id;

    var c = strumLines.members[id].characters[0];
    c.playAnim('pickup', true);
    c.idleSuffix = '-pickup';

    present.globalCurFrame = FlxG.random.int(1, present.frames.frames.length) - 1;
    stash.extra['shake'] += 8;
}

function postUpdate(elapsed) {
    stash.extra['shake'] = lerp(stash.extra['shake'], 0, 0.1);
    if (__worldPresent.x > camGame.viewMarginRight + 600 && __worldPresent.active) {
        __worldPresent.visible = __worldPresent.active = __worldPresent.moves = false;
    }
}