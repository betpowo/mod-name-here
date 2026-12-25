import CustomTrail; 

playCutscenes = true;
introLength = 0;

var char = strumLines.members[3].characters[0];
var daddy = strumLines.members[4].characters[0];
var evilTrail:CustomTrail;
var daddyHand = new FunkinSprite(0, 0, Paths.image('characters/papa'));
daddyHand.addAnim('idle', '__hand', 12, true);
daddyHand.playAnim('idle', true);
daddyHand.updateHitbox();
daddyHand.antialiasing = true;

// idk what te actual guitar sound is called
var shredParticleGroup = new FlxSpriteGroup();
function postCreate() {
    for (i in strumLines.members[3].members) {
        FlxTween.cancelTweensOf(i);
        i.alpha = 0.0;
        i.scrollSpeed = scrollSpeed * -1;
    }

    remove(char);
    insert(members.indexOf(dad), char);
    char.x -= 40;

    dad.x += 200;

    // dad
    daddy.x = gf.x - 400;
    daddy.scrollFactor.set(0.9, 0.9);
    remove(daddy);
    insert(members.indexOf(gf), daddy);
    insert(members.indexOf(daddy) + 1, daddyHand);
    daddyHand.setPosition(daddy.x + 500, daddy.y + 200);
    daddyHand.visible = false;
    daddyHand.alpha = 0;
    daddyHand.frameOffset.y = -30;
    gf.x += 200;

    evilTrail = new CustomTrail(daddy);
    evilTrail.interval = 0.3;
    evilTrail.alphaStep = 0.0;
    insert(members.indexOf(daddy), evilTrail);
    insert(members.indexOf(daddy), shredParticleGroup);

    evilTrail.memberAdded.add(function (a) {
        a.moves = true;
        a.velocity.x = 250;
        a.drag.x = 120;
        a.blend = BlendMode.OVERLAY;
    });

    curCameraTarget = 4;
    moveCamera();
    camGame.snapToTarget();
}

function postUpdate(elapsed) {
    for (i in evilTrail.members) {
        if (i == null) continue;
        i.alpha -= elapsed;
    }

    final floorLevel = 800;
    final elapsed = elapsed;
    shredParticleGroup.forEachAlive(function (i) {
        if ((i.y + i.height) > floorLevel) {
            i.y -= 3;
            i.velocity.y *= -0.67;
        }
        i.alpha -= elapsed * 0.4;
        if (i.alpha < 0) i.kill();
    });
}
function onPostNoteCreation(e) {
    if (e.strumLineID == 3) {
        e.note.alpha *= 0.3;
    }
}

function onNoteHit(e) {
    if (e.note.noteType != 'Shred Effect') return;
    for (i in 0...7) {
        var particle = shredParticleGroup.recycle(FlxSprite);
	    shredParticleGroup.add(particle);

        // FlxG.random.float() default arguments: 0, 1
        particle.x = FlxMath.lerp(daddy.x, daddy.x + (daddy.width  * FlxG.random.sign() * 0.25), FlxG.random.float()) + daddy.globalOffset.x + daddy.width * 0.5;
        particle.y = FlxMath.lerp(daddy.y, daddy.y + (daddy.height * FlxG.random.sign() * 0.25), FlxG.random.float()) + daddy.globalOffset.y + daddy.height * 0.7;
        particle.makeSolid(1, 1, -1);
        var sca = FlxG.random.float(3, 20);
        particle.scale.set(sca, sca);
        particle.updateHitbox();
        particle.x -= particle.width * 0.5;
        particle.y -= particle.height * 0.5;
        particle.blend = BlendMode.ADD;
        particle.alpha = FlxG.random.float();

        particle.moves = true;
        particle.velocity.set(FlxG.random.float(400, 600) * (FlxG.random.float() - 0.5) * 2, FlxG.random.float(-800, -1200));
        particle.acceleration.y = 2000;
        particle.angularVelocity = FlxG.random.float() * FlxG.random.sign() * 720;
    }
}

function ragequit() {
    // based on distance between dad and bf, dad should reach bf when
    // dodge hit window is immediately dropped
    var hitWindow = player.hitWindow * 0.4;

    dad.alpha = 1;
    dad.moves = true;
    dad.y += -100;
    dad.velocity.x = (boyfriend.x - dad.x) / (hitWindow * 0.001); // v = d/t .thank you school
    remove(dad);
    insert(members.indexOf(boyfriend) + 1, dad);
}

function bringHimBack() {
    dad.moves = false;
    dad.velocity = 0;
    dad.playAnim('retros', true, 'LOCK');
    dad.x = camGame.viewMarginRight + 2600;
    dad.y = -150;
    FlxTween.tween(dad, {x: stage.characterPoses['dad'].x + 200}, Conductor.crochet * 0.001 * 30, {
        onComplete: function(_) {
            dad.playAnim('idle', true, 'DANCE');
            FlxTween.tween(dad, {y: stage.characterPoses['dad'].y}, 0.5, {ease: FlxEase.sineIn});
            FlxTween.tween(daddyHand, {alpha: 0, "frameOffset.y": -40}, 2, {ease: FlxEase.expoOut});
        }
    });
    remove(dad);
    insert(members.indexOf(stage.characterPoses['dad']), dad);

    daddyHand.visible = true;
    FlxTween.tween(daddyHand, {alpha: 1, "frameOffset.y": 0}, 3, {ease: FlxEase.expoOut});
    FlxTween.tween(daddyHand, {x: daddyHand.x - 200}, Conductor.crochet * 0.001 * 14, {startDelay: 5, ease: FlxEase.sineInOut});
}