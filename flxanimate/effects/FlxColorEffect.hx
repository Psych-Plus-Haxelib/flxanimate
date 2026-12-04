package flxanimate.effects;

import openfl.geom.ColorTransform;
import flixel.util.FlxDestroyUtil.IFlxDestroyable;

/**
 * `FlxColorEffect` is the base class for all color transformation effects.
 * The `FlxTint`, `FlxAlpha`, `FlxBrightness` and `FlxAdvanced` all extend
 * to `FlxColorEffect`. You can apply your own effects to the texture atlas
 * by extending this class.
 * Instancing this class will create a hollow effect that doesn't create any
 * visual difference.
 */
class FlxColorEffect implements IFlxDestroyable
{
	@:allow(flxanimate.animate.SymbolParameters)
	/**
	 * Represents when to process the new values into `c_Transform`.
	 */
	var renderDirty:Bool = true;

	@:allow(flxanimate.FlxAnimate)
	/**
	 * Represents the colorTransform variable
	 */
	var c_Transform:ColorTransform = null;

	/**
	 * Creates an instance of `FlxColorEffect`.
	 */
	public function new()
	{
		c_Transform = new ColorTransform();

		process();
	}

	/**
	 * The function where the whole color effect makes it's processing.
	 */
	public function process() {}

	/**
	 * Internal, used to put the color Effect easily.
	 */
	@:allow(flxanimate.FlxAnimate)
	@:noCompletion function __create()
	{
		if (renderDirty) {
			renderDirty = false;
			process();
		}

		return c_Transform;
	}

	/**
	 * Creates a duplicate of this color effect.
	 * Subclasses should override this to copy their specific properties.
	 */
	public function clone():FlxColorEffect
	{
		var effect = new FlxColorEffect();
		effect.c_Transform = new ColorTransform(
			c_Transform.redMultiplier, c_Transform.greenMultiplier, 
			c_Transform.blueMultiplier, c_Transform.alphaMultiplier,
			c_Transform.redOffset, c_Transform.greenOffset, 
			c_Transform.blueOffset, c_Transform.alphaOffset
		);
		return effect;
	}

	/**
	 * Cleans up the color transform to prevent memory leaks.
	 */
	public function destroy():Void
	{
		c_Transform = null;
	}
}