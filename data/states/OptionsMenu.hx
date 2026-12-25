import flixel.FlxObject;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;

import funkin.backend.system.framerate.Framerate;
import funkin.options.OptionsMenu;
import funkin.options.TreeMenuScreen;
import funkin.options.keybinds.KeybindsOptions;
import funkin.options.categories.LanguageRadio;
import funkin.options.type.NumOption;
import funkin.options.type.SliderOption;
import funkin.options.type.Checkbox;
import funkin.options.type.RadioButton;
import funkin.options.type.TextOption;
import funkin.options.type.ArrayOption;
import funkin.options.type.Separator;
import funkin.game.HudCamera;

var shit = new FlxBackdrop(FlxGridOverlay.createGrid(1, 1, 16, 16, true, 0x33ffffff, 0xffffffff));
var camFollow = new FlxObject(0, 0, 0, 0);

var camOptions = new FlxCamera();
var camOverlay = new HudCamera(); // troll

var ogControlsOption = Reflect.copy(OptionsMenu.mainOptions[0]);

TextOption.OPTION_VALUE_PREFIX = '';
ArrayOption.EMPTY_ARROW_STRING = '   ';
ArrayOption.LEFT_ARROW_STRING = '← ';
ArrayOption.RIGHT_ARROW_STRING = ' →';

function new() {
	if (mobile) {
        OptionsMenu.mainOptions[0].suffix = null;
		OptionsMenu.mainOptions[0].substate = null;
        OptionsMenu.mainOptions[0].state = (n, d) -> {
            return new StupidMobileOptions().superClass;
        }
	} else {
        // mkes the script work!
        OptionsMenu.mainOptions[0].substate = (n, d) -> {
            return new KeybindsOptions();
        }
    }
}

function postCreate() {
    remove(bg);
    bg.destroy();

    FlxG.cameras.add(camOptions, false);
    FlxG.cameras.add(camOverlay, false);
    camera.bgColor = 0xFF669999;
    camOptions.bgColor = 0;
    camOverlay.bgColor = 0;
    camOverlay.downscroll = true;
    camFollow.screenCenter();
    camFollow.y += 30;
    for (i in [camera, camOptions]) {
        i.scroll.y += 30;
        i.follow(camFollow, null, 0.1);
    }

	shit.scale.set(60, 60);
	shit.updateHitbox();
	shit.screenCenter();
	shit.scrollFactor.set(0.4, 0.4);
	shit.velocity.set(-30, 0);
	shit.blend = BlendMode.ADD;
	shit.alpha = 0.1;
	insert(0, shit);

    menuTransitionEase = FlxEase.expoOut;
    bgLabel.camera = descLabel.camera = camOverlay;

    bgLabel.colorTransform.color = 0xffffff;
    bgLabel.blend = BlendMode.SUBTRACT;
    bgLabel.alpha = 0.6;

    titleLabel.exists = false;
    descLabel.alignment = 'center';
    descLabel.size = 32;
    descLabel.font = Paths.font('sillyfont.ttf');
    descLabel.y = 0;
    descLabel.borderSize = 3;

    var fuckShader = new FunkinShader('
		#pragma header

		void main() {
			vec2 uv = openfl_TextureCoordv;
			vec4 og = flixel_texture2D(bitmap, uv);
			vec4 color = texture2D(bitmap, uv - vec2(0.0, 0.015));
			color.rgb = vec3(0.0);
			color.a *= 0.5;

			gl_FragColor = mix(color, og, og.a);
		}
	');
    camOptions.addShader(fuckShader);
    OptionsMenu.mainOptions[0] = ogControlsOption;
}

var __treeLength = -1;
var firstFrame = true;
function postUpdate(elapsed) {
    if (firstFrame != (firstFrame = false)) {
        for (i in [camera, camOptions]) {
            i.scroll.x = -300;
        }
    }
    var mouse = touchPos(FlxG.mouse);
    for (i in [camera, camOptions]) {
		i.targetOffset.set((mouse.x - i.width) * 0.01, (mouse.y - i.height) * 0.01);
	}

    if (!__treeCreated) return;
    if (menuChangeTween != null) {
        menuChangeTween.finish();
        menuChangeTween = null;

        for (menu in tree) {
            if (menu != null) menu.transitioning = true;
        }
    }

    for (menu in tree) {
        if (menu != null) {
            menu.alpha = lerp(menu.alpha, (menu.inputEnabled ? 1 : 0.4), 0.1);
            menu.forEach((a) -> {a.alpha = menu.alpha;});
        }
    }

    if (__treeLength != (__treeLength = treeLength)) {
        if (treeLength < 1) return;
        for (x => menu in tree) {
            menu.updateItem = (object:FlxSprite, itemHeight:Float, centerY:Float, lerpRatio:Float) -> {
                updateItem(menu, object, itemHeight, centerY, Math.pow(lerpRatio, 1.2));
            };
            if (!menu.group.memberAdded.has(setupOption)) {
                menu.group.memberAdded.add(setupOption);
                menu.forEach((a) -> setupOption(a));
                menu.updateItems(true);
            }
            if (menu != null && tree[x - 1] != null && tree[x - 1].curOption != null) {
                final p = tree[x - 1].curOption;
                menu.x = p.x + p.width;
            }
        }
        var menu = CoolUtil.last(tree);
	    camFollow.x = menu.x + (camera.width * 0.5);
    }
    var targetText = CoolUtil.last(tree).curOption.desc;
    if (descLabel.text != targetText) {
        descLabel.text = targetText;
        descLabel.fieldWidth = Std.int(FlxG.width * 0.85);
        descLabel.screenCenter(0x01);
        bgLabel.scale.set(FlxG.width, descLabel.y + descLabel.height + 15);
        bgLabel.updateHitbox();

        Framerate.offset.y = 0;
    }
}

function destroy() {
    TextOption.OPTION_VALUE_PREFIX = ': ';
	ArrayOption.EMPTY_ARROW_STRING = '  ';
	ArrayOption.LEFT_ARROW_STRING = '< ';
	ArrayOption.RIGHT_ARROW_STRING = ' >';
}

//region bruhhhhhh
function updateItem(menu:FlxSpriteGroup, object:FlxSprite, itemHeight:Float, centerY:Float, lerpRatio:Float) {
    object.y = CoolUtil.fpsLerp(object.y, centerY - itemHeight * 0.5, lerpRatio);
	object.x = menu.x + 100 - Math.pow(Math.abs((object.y - (FlxG.height - itemHeight) * 0.5) / itemHeight / FlxG.height * FlxG.initialHeight), 1.6) * 8;
}
function makeGM(a, b) {
    var gm = new CustomShader('gradientMap');
    gm.black = getRGBArray(a);
    gm.white = getRGBArray(b);
    gm.mult = 1;
    return gm;
}
function setupText(t) {
	if (t == null)
		return;
	var MAX_TITLE_WIDTH = FlxG.width * 0.75;
	if ((t.textWidth * t.scale.x) > MAX_TITLE_WIDTH) {
		t.scale.x = t.scale.y = MAX_TITLE_WIDTH / t.textWidth;
		t.updateHitbox();
	}
	t.origin.set(0, t.height * 0.5);
    t.offset.x += ((t.textWidth * t.scale.x) - t.textWidth) * 0.5;
	t.offset.y += ((t.textHeight * t.scale.y) - t.textHeight) * 0.5;
}
var gmArray  = makeGM(0xFFcc0099, 0xFFffefcf);
var gmNumber = makeGM(0xFFffeeff, 0xFF9900cc);
var gmCheck  = makeGM(0xFF993366, 0xFFfff1f7);
var gmSlider = makeGM(0xFFff6633, 0xFFffffcc);
function setupOption(a) {
    var a = a;
    if (a is Separator)
	    return;

    a.__text.font = "silly";
    a.itemHeight = 100;
    a.camera = camOptions;

    var gm = new CustomShader('gradientMap');
    var color_black = getRGBArray(0xFF000099);
    var color_white = getRGBArray(0xFFefffff);
    gm.mult = 1;
    a.__text.shader = gm;
    a.__text.font = 'silly';
    setupText(a.__text);

    var trackedSelectState = 0;
    var targetScale = a.__text.scale.x;
    var trackedScale = targetScale;
    var extra = [];

    import funkin.menus.ui.effects.WaveEffect;
    var effect = new WaveEffect(0, 0, 6);
    effect.speed = 7;
    a.__text.effects.push(effect);
    final type = Type.getClass(a);
    switch (type) {
        case TextOption:
            if (a.suffix == ' >') {
                color_black = getRGBArray(0xFF990066);
                color_white = getRGBArray(0xFFfffdef);
            } else {
                color_black = getRGBArray(0xFF003366);
                color_white = getRGBArray(0xFFfdffef);
            }
        case SliderOption:
            a.slider.frames = Paths.getFrames('menus/silly-options/slider');
            a.slider.resetHelpers(); // ???
            a.slider.scale.set(1, 1);
            a.slider.updateHitbox();
            a.slider.shader = gmSlider;
            a.slider.barWidth -= 50;
            extra.push(() -> {
                a.slider.x = a.x + 20 + ((a.__text.textWidth * a.__text.scale.x) + (40 * a.__text.health));
            });
        case ArrayOption:
            var effect2 = new WaveEffect(0, 0, 6);
            a.__selectionText.effects.push(effect2);
            var og = a.changedCallback;
            var lastVal = a.currentSelection;
            a.changedCallback = (b) -> {
                if (og != null)
                    og(b);
                a.__selectionText.origin.set(0, a.__selectionText.height * 0.5);
                a.__selectionText.x = a.__text.x;
                a.__selectionText.health = FlxMath.signOf(lastVal - b) * 10;
                lastVal = b;
                effect2.intensityX = 4;
                effect2.intensityY = 7;
                effect2.speed = 12;
                effect2.effectTime = FlxG.random.float(-1, 1);
                effect2.period = FlxG.random.float(3, 5);
            }
            var sel = null;
            extra.push(() -> {
                a.__selectionText.frameOffset.x = -((a.__text.textWidth * a.__text.scale.x) + (60 * a.__text.health));
                if (sel != a.selected) {
                    sel = a.selected;
                    a.__selectionText.color = sel ? 0xffffff : 0x7f7f7f;
                }
                a.__selectionText.health = lerp(a.__selectionText.health, 0, 0.1);
                a.__selectionText.frameOffset.y = a.__selectionText.health * -1;
                effect2.speed = lerp(effect2.speed, 1, 0.02);
                effect2.intensityX = lerp(effect2.intensityX, 0, 0.06);
                effect2.intensityY = lerp(effect2.intensityY, 0, 0.1);
            });
            a.changedCallback(a.options[a.currentSelection]);
            a.__selectionText.font = 'silly';
            a.__selectionText.shader = gmArray;
        case LanguageRadio | RadioButton:
            color_black = getRGBArray(0xFF006699);
            color_white = getRGBArray(0xFFfdffef);
            var og = a.selectCallback;
            a.selectCallback = () -> {
                // die
                new FlxTimer().start(0.001, (_) -> {
                    FlxG.sound.play(Paths.sound('deltaruneExplosion'), Options.volumeSFX);

                    if (!Options.lowMemoryMode) {
                        var explosion = new FunkinSprite();
                        explosion.loadSprite(Paths.image('explosion'));
                        explosion.addAnim('boom', '', 12, false);
                        explosion.playAnim('boom', true);
                        explosion.scale.set(5, 5);
                        explosion.updateHitbox();
                        explosion.setPosition(a.radio.x + (a.radio.width * 0.5), a.radio.y + (a.radio.height * 0.5));
                        explosion.x -= explosion.width * 0.5;
                        explosion.y -= explosion.height * 0.5;
                        add(explosion).cameras = [camOptions];
                        explosion.animation.finishCallback = (a) -> {
                            remove(explosion, true);
                            explosion.kill();
                        }
                    }
                    if (type == LanguageRadio) {
                        for (menu in tree) {
                            menu.forEach((b) -> {
                                setupText(b.__text);
                            });
                        }
                    }
                    if (Options.flashingMenu) {
                        camOptions.shake(8 / camOptions.width, 0.3);
                        camOverlay.flash(0x99ffffff, 0.4, null, true);
                    }
                });
                if (og != null)
                    og();
            }
            a.radio.shader = gm;
            a.radio.frames = Paths.getFrames('menus/silly-options/radio');
            a.radio.animation.addByPrefix("unchecked", "Radio unselected0", 8);
            a.radio.animation.addByPrefix("checked", "Radio Selected Static0", 8);
            a.radio.animation.addByPrefix("unchecking", "Radio deselect animation0", 12, false);
            a.radio.animation.addByPrefix("checking", "Radio selecting animation0", 8, false);
            a.radio.antialiasing = true;
            a.radio.scale.set(1, 1);
            a.radio.updateHitbox();
            a.offsets['unchecked'].set(0, 0);
            a.offsets['checked'].set(8, 13);
            a.offsets['checking'].set(16, 30);
            a.offsets['unchecking'].set(20, 9);
            a.radio.y = a.y + 26;
            extra.push(() -> {
                a.radio.shader = a.checked ? gmCheck : gm;
            });
        case NumOption:
            var lastVal = a.currentValue;
            var og = a.changedCallback;
            var effect2 = new WaveEffect(0, 0, 3);
            a.__number.effects.push(effect2);
            a.changedCallback = (b) -> {
                if (og != null)
                    og(b);
                a.__number.origin.set(0, a.__number.height * 0.5);
                a.__number.x = a.__text.x;
                a.__number.health = FlxMath.signOf(lastVal - b) * 10;
                lastVal = b;
                effect2.intensityY = 7;
                effect2.speed = 9;
                effect2.effectTime = FlxG.random.float(-1, 1);
                effect2.period = FlxG.random.float(3, 5);
            }
            var sel = null;
            extra.push(() -> {
                a.__number.frameOffset.x = -((a.__text.textWidth * a.__text.scale.x) + (60 * a.__text.health));
                if (sel != a.selected) {
                    sel = a.selected;
                    a.__number.color = sel ? 0xffffff : 0x7f7f7f;
                }
                a.__number.health = lerp(a.__number.health, 0, 0.1);
                a.__number.frameOffset.y = a.__number.health * -1;
                effect2.speed = lerp(effect2.speed, 1, 0.02);
                effect2.intensityY = lerp(effect2.intensityY, 0, 0.1);
            });
            a.changedCallback(a.currentValue);
            a.__number.font = 'silly';
            a.__number.shader = gmNumber;

        case Checkbox:
            a.checkbox.frames = Paths.getFrames('menus/silly-options/checkbox');
            a.checkbox.animation.addByPrefix("unchecked", "Check Box unselected0", 8);
            a.checkbox.animation.addByPrefix("checked", "Check Box Selected Static0", 8);
            a.checkbox.animation.addByPrefix("unchecking", "Check Box deselect animation0", 10, false);
            a.checkbox.animation.addByPrefix("checking", "Check Box selecting animation0", 10, false);
            a.checkbox.antialiasing = true;
            a.checkbox.scale.set(1, 1);
            a.checkbox.updateHitbox();

            a.offsets['unchecked'].set(0, 0);
            a.offsets['checked'].set(3, 13);
            a.offsets['checking'].set(12, 28);
            a.offsets['unchecking'].set(10, 9);

            a.checkbox.y = a.y + 26;
            a.checkbox.animation.play(a.checked ? "checked" : "unchecked", true);

            a.checkbox.shader = gm;

            extra.push(() -> {
                a.checkbox.x = a.__text.x + ((a.__text.textWidth * a.__text.scale.x) + (32 * a.__text.health));
                a.checkbox.shader = a.checked ? gmCheck : gm;
            });
    }

    var displayShit = 0;
    a.__text.onDraw = (t) -> {
        displayShit += FlxG.elapsed * trackedSelectState;
        var selectState = (a.selected ? 1 : -1);
        // trace(trackedSelectState + ' - ' + a.ID);
        if (trackedSelectState != selectState) {
            trackedSelectState = selectState;
            trackedScale = targetScale;
            targetScale = ((selectState == -1) ? 0.9 : 1);
            displayShit = 0;
            gm.white = (selectState == 1) ? color_black : color_white;
            gm.black = (selectState == 1) ? color_white : color_black;
        }
        effect.intensityY = lerp(effect.intensityY, a.selected ? 5 : 0, 0.04);
        var intendedScale = FlxMath.lerp(trackedScale, targetScale, FlxEase.elasticOut(Math.min(1, Math.abs(displayShit * 2))));
        t.health = intendedScale;

        t.scale.x *= intendedScale;
        t.scale.y *= intendedScale;

        if (extra.length > 0) {
            var ii = 0;
            while (ii < extra.length)
                extra[ii++]();
        }
        t.draw();
        t.scale.x /= intendedScale;
        t.scale.y /= intendedScale;
    }
}

//region StupidMobileOptions
class StupidMobileOptions extends TreeMenuScreen {
    public function new() {
        super('optionsTree.controls-name', 'optionsTree.controls-desc', 'MobileControls.');

		add(new Checkbox(getNameID('touchGameplay'), getDescID('touchGameplay'), 'touchGameplay', null, FlxG.save.data));
    }
}