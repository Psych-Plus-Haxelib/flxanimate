package flxanimate.motion;

import flxanimate.animate.FlxKeyFrame;
import flxanimate.motion.easing.BezierEase;

class TweenManager
{
	@:allow(flxanimate.animate.FlxKeyFrame)
	var _parent:FlxKeyFrame = null;

	public var curEase:BezierEase;
	public function new()
	{
		curEase = BezierEase.LINEAR;
	}


	public inline function compute(curFrame:Int, ?ease:String = ""):Float
	{
		if (_parent == null || _parent.duration <= 1 || curEase == null)
			return 0;

		var p = (curFrame - _parent.index) / _parent.duration;

		p = flixel.math.FlxMath.bound(p, 0.0, 1.0);

		return curEase.compute(p);
	}
}