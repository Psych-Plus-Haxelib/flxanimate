package flxanimate.animate;

import flixel.FlxG;

class FlxLabel
{
	public var frame(default, null):Int;

	public var name:String;

	public var callbacks(default, null):Array<Void->Void>;

	public function new(name:String, frame:Int)
	{
		this.name = name;
		this.frame = frame;
		callbacks = [];
	}
	public function fireCallbacks()
	{
		if (callbacks == null) return;

		var i = callbacks.length - 1;
		while (i >= 0)
		{
			callbacks[i]();
			i--;
		}
	}
	@:allow(flxanimate.animate.FlxSymbol)
	function removeCallbacks()
	{
		callbacks = [];
	}
	public function toString():String
	{
		var cbCount = (callbacks != null) ? callbacks.length : 0;
		return 'FlxLabel(name: "$name", frame: $frame, callbacks: $cbCount)';
	}
	public function destroy():Void
	{
		callbacks = null;
		name = null;
		frame = 0;
	}
}