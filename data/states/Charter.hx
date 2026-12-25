// metadata only works for "variants" now  . but i use difficulties instead in here so uhm
import funkin.backend.chart.Chart;
import funkin.editors.charter.Charter;

var enabled = false;
var amazingText = new FunkinText();

final newScript = 'songs/${Charter.__song}/charter.hx';
if (Assets.exists(newScript)) {
	importScript(newScript);
}

function postCreate() {
	amazingText.size = 32;
	amazingText.alignment = 'center';
	add(amazingText);
	amazingText.camera = uiCamera;

	if (!enabled)
		return;
	var lastBPM = Conductor.bpmChangeMap[0].bpm;
	chart.meta = Chart.loadChartMeta(Charter.__song, Charter.__variant, Charter.__diff);
	// trace(chart.meta);
	Conductor.setupSong(PlayState.SONG);
	var diff = Conductor.bpmChangeMap[0].bpm / lastBPM;
	for (n in notesGroup.members) {
		// trace(diff);
		n.updatePos(n.step * diff, n.id, n.susLength * diff, n.type, n.strumLine);
	}
	var me = FlxPoint.get(0, 0);
	for (i in [leftEventsGroup, rightEventsGroup]) {
		for (e in i.members) {
			// trace(diff);
			e.step *= diff;
			e.handleDrag(me);
		}
	}
	refreshBPMSensitive();
	__applyPlaytestInfo();
}

function postUpdate(elapsed) {
	noteHoverer.blend = BlendMode.ADD;

	var ev = chart.events.copy();
	ev.reverse();

	var event = null;
	for (k => i in ev) {
		if (i.name != 'Lyrics')
			continue;
		if (i.time <= Conductor.songPosition) {
			event = i;
			break;
		}
	}
	var maxWidth = FlxG.width * 0.9;
	var curText = '';
	var curSize = -1;
	if (event != null) {
		if (event.params[0] != '') {
			amazingText.alpha = FlxG.sound.music.playing ? 1 : 0.33;
			curText = event.params[0];
			curSize = event.params[1] ?? 32;
			amazingText.fieldWidth = maxWidth;
			if (amazingText.text != curText)
				amazingText.text = curText;
			if (amazingText.size != curSize)
				amazingText.size = curSize;
			amazingText.color = event.params[2] ?? 0xffffff;
			amazingText.updateHitbox();
			amazingText.screenCenter();
			amazingText.y = FlxG.height - 50 - amazingText.height;
			amazingText.x = Std.int(amazingText.x);
		}
		amazingText.visible = event.params[0] != '';
	}
}

var ugly = new FunkinShader('
#pragma header
void main() {
	gl_FragColor = texture2D(bitmap, openfl_TextureCoordv);
	vec4 color = openfl_ColorMultiplierv.rgba;
	float luma = dot(gl_FragColor.rgb, vec3(1.0 / 3.0));
	if (luma < 0.5) gl_FragColor.rgb = mix(
		mix(color.rgb * 0.4, clamp((color.rgb - vec3(0.5)) * 3.0, 0.0, 1.0) * 0.5, 0.5),
		color.rgb,
		luma * 2.0
	);
	else gl_FragColor.rgb = mix(color.rgb, vec3(1.0), (luma - 0.5) * 2.0);
	gl_FragColor += openfl_ColorOffsetv;
	gl_FragColor.rgb *= gl_FragColor.a;
	gl_FragColor *= color.a;
}
');

function onCharterNoteUpdatePos(note) {
	note.color = note.sustainSpr.color = note.strumLine.highlightColor;
	note.shader = ugly;
}

function onCharterNoteSelect(note) {
	note.colorTransform.redMultiplier = (note.color >> 16 & 0xff) / 255;
	note.colorTransform.greenMultiplier = (note.color >> 8 & 0xff) / 255;
	note.colorTransform.blueMultiplier = (note.color  & 0xff) / 255;
}

final __n = [null];
function onStrumlineUpdateInfo(s, l) {
	for (n in notesGroup.members) {
		__n[0] = n;
		stateScripts.call('onCharterNoteUpdatePos', __n);
	}
}

function onCharterNotePassed(note) {
	FlxTween.cancelTweensOf(note.scale);
	note.scale.set(0.4, 0.4);
	FlxTween.tween(note.scale, {x: 40 / note.frameWidth, y: 40 / note.frameHeight}, 0.5, {ease: FlxEase.bounceOut});
	note.blend = note.sustainSpr.blend = note.__passed ? BlendMode.ADD : null;
}