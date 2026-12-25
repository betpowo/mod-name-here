var self = this;
var speakers = new FunkinSprite();
function postCreate() {
	speakers.loadSprite(Paths.image('characters/secret/xmas/glenda'));
	speakers.addAnim('bump1', 'speakers', 24, false, null, [0, 1, 2, 3]);
	speakers.addAnim('bump2', 'speakers', 24, false, null, [4, 5, 6, 7]);
	speakers.playAnim('bump1', true);
	speakers.antialiasing = self.antialiasing;
	speakers.updateHitbox();
	speakers.offset.set(-10, 0);
}

function draw(_) {
	if (!speakers.visible || !visible || !exists) return;
	speakers.setPosition(self.getMidpoint().x - speakers.width * 0.5, self.y + self.height + self.globalOffset.y - 111);
	speakers.colorTransform = self.colorTransform;
	speakers.blend = self.blend;
	speakers.alpha = self.alpha;
	speakers.color = self.color;
	speakers.draw();
}

function update(elapsed) {
	if (!speakers.active || !active || !exists) return;
	speakers.scrollFactor.set(self.scrollFactor.x, self.scrollFactor.y);
	speakers.update(elapsed);
}

var useBump2 = false;
function beatHit() {
	speakers.animation.play('bump' + (useBump2 ? '2' : '1'), true);
	useBump2 = !useBump2;
}