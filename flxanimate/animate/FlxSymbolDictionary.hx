package flxanimate.animate;

import flixel.graphics.frames.FlxFramesCollection;
import flixel.util.FlxDestroyUtil.IFlxDestroyable;
import flxanimate.data.AnimationData.AnimAtlas;
import haxe.extern.EitherType;
import haxe.io.Path;
import Lambda;

class FlxSymbolDictionary implements IFlxDestroyable
{
	@:allow(flxanimate.animate.FlxAnim)
	var _parent:FlxAnim = null;

	var _mcFrame:Map<String, Int> = [];

	var _symbols:Map<String, FlxSymbol> = [];

	public var length(default, null):Int;

	public var frames:FlxFramesCollection;

	public function new()
	{
		_symbols = [];
		length = 0;
		frames = null;
	}

	public function getLibrary(library:String):Map<String, FlxSymbol>
	{
		var path = Path.addTrailingSlash(Path.normalize(library));
		var libraries:Map<String, FlxSymbol> = [];
		
		for (key in _symbols.keys())
		{
			if (StringTools.startsWith(key, path))
			{
				libraries.set(key, _symbols.get(key));
			}
		}

		return libraries;
	}

	public function existsSymbol(symbol:String):Bool
	{
		return _symbols.exists(symbol);
	}

	public function getSymbol(symbol:String):Null<FlxSymbol>
	{
		return _symbols.get(symbol);
	}

	public function addSymbol(symbol:FlxSymbol, ?overrideSymbol:Bool = false)
	{
		var name = haxe.io.Path.withoutDirectory(symbol.name);
		var loc = haxe.io.Path.directory(symbol.name);
		var fullPath = (loc != "") ? loc + "/" + name : name;

		var counter = 1;
		var originalName = name;
		
		while (_symbols.exists(fullPath) && !overrideSymbol)
		{
			name = originalName + " Copy" + (counter > 1 ? " " + counter : "");
			fullPath = (loc != "") ? loc + "/" + name : name;
			counter++;
		}

		symbol.location = loc;
		symbol.name = name;

		_symbols.set(fullPath, symbol);
		length = Lambda.count(_symbols);
	}

	public function addLibrary(library:Map<String, FlxSymbol>, ?overrideSymbol:Bool = false)
	{
		for (symbol in library)
		{
			addSymbol(symbol, overrideSymbol);
		}
	}

	public function removeLibrary(library:String)
	{
		var bool:Bool = false;

		var library = getLibrary(library);

		for (symbol in library)
		{
			if (removeSymbol(symbol))
				bool = true;
		}

		return bool;
	}
	public function removeSymbol(symbol:EitherType<FlxSymbol, String>):Bool
	{
		var keyToRemove = (Std.isOfType(symbol, FlxSymbol)) ? cast(symbol, FlxSymbol).name : cast symbol;
		var bool = _symbols.remove(keyToRemove);

		if (bool)
		{
			length = Lambda.count(_symbols);
		}

		return bool;
	}

	public function getList()
	{
		return _symbols;
	}

	public function fromJSON(animation:AnimAtlas)
	{
		
		addSymbol(new FlxSymbol(animation.AN.SN, FlxTimeline.fromJSON(animation.AN.TL)));

		if (animation.SD != null)
		{
			for (symbol in animation.SD.S)
			{
				addSymbol(new FlxSymbol(symbol.SN, FlxTimeline.fromJSON(symbol.TL)));
			}
		}
	}

	public function fromJSONEx(animation:AnimAtlas)
	{
		addSymbol(new FlxSymbol(animation.AN.SN, FlxTimeline.fromJSONEx(animation.AN.TL)));

		if (animation.SD != null)
		{
			for (symbol in animation.SD.S)
			{
				addSymbol(new FlxSymbol(symbol.SN, FlxTimeline.fromJSONEx(symbol.TL)));
			}
		}
	}

	public function destroy():Void
	{
		if (_symbols != null)
		{
			for (symbol in _symbols.iterator())
			{
				symbol.destroy();
			}
			_symbols = null;
		}
		
		_mcFrame = null;
		frames = null;
		_parent = null;
		length = 0;
	}
}