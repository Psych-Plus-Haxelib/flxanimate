package flxanimate.animate;

import flxanimate.effects.FlxColorEffect;
import flixel.math.FlxMatrix;
import flixel.graphics.frames.FlxFrame;
import openfl.display.Sprite;
import openfl.filters.BitmapFilter;
import openfl.utils.Function;
import haxe.extern.EitherType;
import flixel.FlxG;
import flixel.math.FlxMath;
import openfl.geom.ColorTransform;
import flxanimate.data.AnimationData;
import flxanimate.animate.FlxLayer;

class FlxKeyFrame
{
	public var name(default, set):Null<String>;

	@:allow(flxanimate.FlxAnimate)
	var _filterFrame:FlxFrame;

	public var classicTween(default, set):Bool;

	private var _tFrame:FlxKeyFrame;

	@:allow(flxanimate.FlxAnimate)
	var _bitmapMatrix:FlxMatrix;

	@:allow(flxanimate.animate.FlxSymbol)
	@:allow(flxanimate.FlxAnimate)
	var callbacks(default, null):Array<Function>;
	@:allow(flxanimate.animate.FlxLayer)
	var _parent:FlxLayer;

	public var index(default, set):Int;
	public var duration(default, set):Int;
	public var colorEffect(default, set):FlxColorEffect;

	@:allow(flxanimate.FlxAnimate)
	var _elements(default, null):Array<FlxElement>;

	@:allow(flxanimate.FlxAnimate)
	@:allow(flxanimate.animate.FlxLayer)
	var _renderDirty:Bool = false;

	@:allow(flxanimate.animate.FlxLayer)
	var _cacheAsBitmap:Bool;

	@:allow(flxanimate.FlxAnimate)
	var _ff:Int = -1;

	var clTMat:FlxMatrix = new FlxMatrix();

	public var filters(default, set):Array<BitmapFilter>;

	var _curFrame:Int = 0;
	public function new(index:Int, ?duration:Int = 1, ?elements:Array<FlxElement> = null, ?colorEffect:FlxColorEffect = null, ?name:String = null)
	{
		this.index = index;
		this.duration = duration;

		this.name = name;
		_elements = (elements == null) ? [] : elements;
		this.colorEffect = colorEffect;
		callbacks = [];
		_bitmapMatrix = new FlxMatrix();
	}

	function set_duration(duration:Int)
	{
		var newDuration:Int = Std.int(FlxMath.bound(duration, 1));
		var difference:Int = this.duration - newDuration;
		
		@:bypassAccessor
		this.duration = newDuration;
		
		if (_parent != null && difference != 0)
		{
			for (frame in _parent._keyframes)
			{
				if (frame.index > this.index)
				{
					@:bypassAccessor
					frame.index -= difference;
				}
			}
		}
		return newDuration;
	}
	function set_filters(value:Array<BitmapFilter>)
	{
		_renderDirty = true;
		_cacheAsBitmap = (value != null && value.length > 0);
		@:bypassAccessor
		filters = value;
		return value;
	}

	/**
	 * Get an array of the frame indices that this keyframe spans.
	 * For example, if the keyframe spans from `10` to `15`, the array will be `[10, 11, 12, 13, 14, 15]`.
	 * @return The integer array.
	 */
	public function getFrameIndices():Array<Int> {
		return [for (i in index...(index + duration)) i];
	}

	public function update(frame:Int)
	{
		if (filters == null || filters.length == 0 || _renderDirty) return;

		for (filter in filters)
		{
			@:privateAccess
			if (filter.__renderDirty)
			{
				_renderDirty = true;
				return;
			}
		}
	}
	public function updateRender(elapsed:Float, curFrame:Int, dictionary:Map<String, FlxSymbol>, ?swfRender:Bool = false)
	{
		var curFrame = curFrame - index;

		update(curFrame);

		for (element in _elements)
		{
			element.updateRender(elapsed, curFrame, dictionary);
		}
	}
	public function add(element:EitherType<FlxElement, Function>)
	{
		if (element is FlxElement)
		{
			var element:FlxElement = element;
			if (element == null)
			{
				FlxG.log.error("this element is null!");
				return null;
			}
			element._parent = this;
			_elements.push(element);
		}
		else
		{
			if (element == null)
			{
				FlxG.log.error("this callback is null!");
				return null;
			}
			callbacks.push(element);
		}

		return element;
	}
	public function get(element:Int)
	{
		return _elements[element];
	}
	public function getList()
	{
		return _elements;
	}
	public function remove(element:EitherType<FlxElement, Function>)
	{
		if (element == null) return null;

		if (element is FlxElement)
		{
			if (element == null || !_elements.remove(element))
			{
				FlxG.log.error("this element doesn't exist!");
				return null;
			}
		}
		else
		{
			if (element == null || !callbacks.remove(element))
			{
				FlxG.log.error("this callback doesn't exist!");
				return null;
			}
		}
		return element;
	}
	public function fireCallbacks()
	{
		var i = 0;
		while (i < callbacks.length)
		{
			callbacks[i]();
			i++;
		}
	}
	public function removeCallbacks()
	{
		callbacks = [];
	}
	public function clone()
	{
		var clonedElements = [];
		for (e in _elements) {
			clonedElements.push(e);
		}
		
		var keyframe = new FlxKeyFrame(index, duration, clonedElements, colorEffect, name);
		keyframe.callbacks = callbacks.copy();
		return keyframe;
	}

	public function destroy()
	{
		_parent = null;
		name = null;
		index = 0;
		duration = 0;
		callbacks = null;
		colorEffect = null;
		filters = null;
		_tFrame = null;
		
		if (_elements != null)
		{
			for (element in _elements)
			{
				element.destroy();
			}
			_elements = null;
		}
	}

	public function toString()
	{
		return '{index: $index, duration: $duration}';
	}
	function set_colorEffect(value:EitherType<ColorEffect, FlxColorEffect>)
	{
		var newValue:FlxColorEffect;
		if (value == null) {
			newValue = null; 
		} else if (value is ColorEffect) {
			newValue = AnimationData.parseColorEffect(value);
		} else {
			newValue = cast value;
		}
		
		@:bypassAccessor
		colorEffect = newValue;
		return newValue;
	}

	function set_index(i:Int)
	{
		@:bypassAccessor
		index = i;
		if (_parent != null)
		{
			_parent.remove(this);
			_parent.add(this);
		}
		return index;
	}
	function set_name(name:String)
	{
		if (_parent != null)
		{
			if (this.name != null && _parent._labels[this.name] == this)
				_parent._labels.remove(this.name);
			_parent._labels.set(name, this);
		}
		@:bypassAccessor
		this.name = name;
		return name;
	}
	function set_classicTween(value:Bool)
	{
		classicTween = value;

		if (_parent != null)
			_tFrame = (!classicTween) ? null : _parent._keyframes[_parent._keyframes.indexOf(this) + 1];

		return value;
	}
	public static function fromJSON(frame:Frame)
	{
		if (frame == null) return null;

		var keyframe = new FlxKeyFrame(frame.I, frame.DU, frame.N);
		keyframe.colorEffect = AnimationData.fromColorJson(frame.C);

		if (frame.E != null)
		{
			for (element in frame.E)
			{
				keyframe.add(FlxElement.fromJSON(element));
			}
		}
		keyframe.filters = AnimationData.fromFilterJson(frame.F);

		return keyframe;
	}
	public static function fromJSONEx(frame:Frame)
	{
		if (frame == null) return null;

		var keyframe = new FlxKeyFrame(frame.I, frame.DU, frame.N);
		keyframe.colorEffect = AnimationData.fromColorJson(frame.C);

		if (frame.E != null)
		{
			for (element in frame.E)
			{
				keyframe.add(FlxElement.fromJSONEx(element));
			}
		}
		keyframe.filters = AnimationData.fromFilterJsonEx(frame.F);

		return keyframe;
	}
}