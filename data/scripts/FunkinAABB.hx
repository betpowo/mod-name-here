/*
from betty: i did not make this
my goats lj and theo did.......
*/


import flixel.math.FlxRect;
import flixel.util.FlxDirectionFlags;
/*
	If you are wondering, yes I *did* use AI, but the code wasn't written by AI.
	This code was written by Theo, and it was for Funktale: Rebirth so all credits for the AABB math goes to him ❤️.

	I was just to lazy to check what code I could convert into reusable functions so I asked ChatGPT to check out what code could be reused.
	Then I had to refactor some parts to optimize the code execution lol.
	
	This code was reformatted by ItsLJcool. If you use this please credit Me and Theo.
*/

class AABB_Cache {
	public static var slide_speed:Float = 1.5;

	// Cached angles
	private static var _sinAng:Float = 0;
	private static var _cosAng:Float = 1;
	private static var _lastAng:Float = 0;

	private static var _sinMAng:Float = 0;
	private static var _cosMAng:Float = 1;
	private static var _lastMAng:Float = 0;

	private static var _defaultFaces:Array<FlxDirectionFlags> = [for (i in 0...4) FlxDirectionFlags.NONE];
	private static var __cacheFaces:Array<FlxDirectionFlags> = [for (i in 0...4) FlxDirectionFlags.NONE];

	// ─────────────────────────────
	// 🔧 Cache rotation sines/cosines
	// ─────────────────────────────
	static inline function cacheAngles(angle:Float):Void {
		if (-angle != _lastAng) {
			final rads = -angle * Math.PI / 180;
			_sinAng = FlxMath.fastSin(rads);
			_cosAng = FlxMath.fastCos(rads);
			_lastAng = -angle;
		}
		if (angle != _lastMAng) {
			final rads = angle * Math.PI / 180;
			_sinMAng = FlxMath.fastSin(rads);
			_cosMAng = FlxMath.fastCos(rads);
			_lastMAng = angle;
		}
	}

	// ─────────────────────────────
	// 🔧 Sliding movement
	// ─────────────────────────────
	static inline function applySliding(obj:FlxObject, faces:Array<FlxDirectionFlags>, groundFlags:Array<FlxDirectionFlags>):Void {
		var slopePoint = FlxPoint.weak(0, 0);
		for (face in faces) {
			if (face == FlxDirectionFlags || !groundFlags.contains(face)) continue;
			switch (face) {
				case FlxDirectionFlags.LEFT:
					slopePoint.x = -_sinMAng; slopePoint.y = -_cosMAng; // Left
				case FlxDirectionFlags.RIGHT:
					slopePoint.x = _cosMAng; slopePoint.y = _sinMAng; // Right
				case FlxDirectionFlags.UP:
					slopePoint.x = _sinMAng; slopePoint.y = -_cosMAng; // Up
				case FlxDirectionFlags.DOWN:
					slopePoint.x = _sinMAng; slopePoint.y = _cosMAng; // Down
			}
			obj.x += slopePoint.x * slide_speed;
			obj.y += slopePoint.y * slide_speed;
		}
		slopePoint.putWeak();
	}

	// ─────────────────────────────
	// 🔧 Separation
	// ─────────────────────────────
	static inline function applySeparation(obj:FlxObject, sepPoint:FlxPoint):Void {
		obj.x += sepPoint.x * _cosMAng - sepPoint.y * _sinMAng;
		obj.y += sepPoint.x * _sinMAng + sepPoint.y * _cosMAng;
	}

	// ─────────────────────────────
	// ⚙️ contain()
	// ─────────────────────────────
	public static function contain(obj:FlxObject, cont:FlxObject, sliding:Bool, ground:Array<FlxDirectionFlags>):Array<FlxDirectionFlags> {
		final center = cont.getMidpoint();
		cacheAngles(cont.angle);

		var faces:Array<FlxDirectionFlags> = getDefaultFaces();
		var cfIdx = 0;

		final localPos = FlxPoint.weak((obj.x + obj.width * 0.5) - center.x, (obj.y + obj.height * 0.5) - center.y);
		final rotPos = FlxPoint.weak(localPos.x * _cosAng - localPos.y * _sinAng, localPos.x * _sinAng + localPos.y * _cosAng);
		localPos.putWeak();

		final rect = FlxRect.weak(rotPos.x - obj.width * 0.5, rotPos.x + obj.width * 0.5, rotPos.y - obj.height * 0.5, rotPos.y + obj.height * 0.5);
		rotPos.putWeak();

		final sep = FlxPoint.weak(0, 0);
		final half = FlxPoint.weak(cont.width * 0.5, cont.height * 0.5);

		if (rect.x <= -half.x) {
			sep.x = -half.x - rect.x;
			faces[cfIdx++] = FlxDirectionFlags.LEFT; // Left
		} else if (rect.y >= half.x) {
			sep.x = half.x - rect.y;
			faces[cfIdx++] = FlxDirectionFlags.RIGHT; // Right
		}

		if (rect.width <= -half.y) {
			sep.y = -half.y - rect.width;
			faces[cfIdx++] = FlxDirectionFlags.UP; // Up
		} else if (rect.height >= half.y) {
			sep.y = half.y - rect.height;
			faces[cfIdx++] = FlxDirectionFlags.DOWN; // Down
		}

		half.putWeak(); rect.putWeak();

		if (sep.x != 0 || sep.y != 0) {
			applySeparation(obj, sep);
			if (sliding) applySliding(obj, faces, ground);
		}

		sep.putWeak(); center.put();
		faces = faces.filter((f) -> return f != FlxDirectionFlags.NONE);
		return faces;
	}

	// ─────────────────────────────
	// ⚙️ collision()
	// ─────────────────────────────
	public static function collision(obj:FlxObject, cont:FlxObject, sliding:Bool, ground:Array<FlxDirectionFlags>):Array<FlxDirectionFlags> {
		final center = cont.getMidpoint();
		cacheAngles(cont.angle);

		var faces:Array<FlxDirectionFlags> = getDefaultFaces();
		var cfIdx = 0;

		final local = FlxPoint.weak(obj.x + obj.width * 0.5 - center.x, obj.y + obj.height * 0.5 - center.y);
		final rot = FlxPoint.weak(local.x * _cosAng - local.y * _sinAng, local.x * _sinAng + local.y * _cosAng);
		local.putWeak();

		final dist = FlxPoint.weak(((cont.width + obj.width) * 0.5) - Math.abs(rot.x), ((cont.height + obj.height) * 0.5) - Math.abs(rot.y));

		if (dist.x > 0 && dist.y > 0) {
			final sep = FlxPoint.weak(0, 0);
			if (dist.x <= dist.y) {
				sep.x = (rot.x < 0) ? -dist.x : dist.x;
				faces[cfIdx++] = (sep.x > 0) ? FlxDirectionFlags.LEFT : FlxDirectionFlags.RIGHT;
			} else if (dist.x >= dist.y) {
				sep.y = (rot.y < 0) ? -dist.y : dist.y;
				faces[cfIdx++] = (sep.y > 0) ? FlxDirectionFlags.UP : FlxDirectionFlags.DOWN;
			}

			applySeparation(obj, sep);
			if (sliding) applySliding(obj, faces, ground);
			sep.putWeak();
		}

		dist.putWeak(); rot.putWeak(); center.put();
		faces = faces.filter((f) -> return f != FlxDirectionFlags.NONE);
		return faces;
	}

	public static function getGrounds(cont_angle:Float, gravity_angle:Float, ?closestGround:Bool = false):Array<FlxDirectionFlags> {
		closestGround ??= false;
		
		// Normalize relative angle between 0 and 360
		var rAngle = ((gravity_angle - cont_angle) + 360) % 360;

		if (closestGround) {
			// Pick the closest single ground based on rAngle
			if (rAngle < 45 || rAngle >= 315) return [FlxDirectionFlags.DOWN];
			else if (rAngle >= 45 && rAngle < 135) return [FlxDirectionFlags.LEFT];
			else if (rAngle >= 135 && rAngle < 225) return [FlxDirectionFlags.UP];
			else return [FlxDirectionFlags.RIGHT];
		}

		if (rAngle >= 0 && rAngle < 30)        	return [FlxDirectionFlags.DOWN];
		else if (rAngle >= 30 && rAngle < 55)  	return [FlxDirectionFlags.LEFT, FlxDirectionFlags.DOWN];
		else if (rAngle >= 55 && rAngle < 115) 	return [FlxDirectionFlags.LEFT];
		else if (rAngle >= 115 && rAngle < 155)	return [FlxDirectionFlags.LEFT, FlxDirectionFlags.UP];
		else if (rAngle >= 155 && rAngle < 215)	return [FlxDirectionFlags.UP];
		else if (rAngle >= 215 && rAngle < 240)	return [FlxDirectionFlags.RIGHT, FlxDirectionFlags.UP];
		else if (rAngle >= 240 && rAngle < 300)	return [FlxDirectionFlags.RIGHT];
		else if (rAngle >= 300 && rAngle < 340)	return [FlxDirectionFlags.RIGHT, FlxDirectionFlags.DOWN];
		else                                   	return [FlxDirectionFlags.DOWN];
	}

	// hi im betty and i added this function so no memory leaks
	public static function getDefaultFaces() {
		for (i in 0...4) __cacheFaces[i] = FlxDirectionFlags.NONE;
		return __cacheFaces;
	}

}

class Collision_Cache {
	public static var solids:Array<FlxObject> = [];
}


// This is so that the Static Variables are cached throughout the entire game.
// because of some bugs in the Custom Class, every import of a Custom Class's static variables are different. So this ensures they will be cached properly.
static var FunkinAABB;
static var Collisions;
function new() {
	// to support Global Script Hot Reloading
	FunkinAABB = AABB_Cache;
	Collisions = Collision_Cache;
}