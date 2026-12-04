package psychlua;

#if LUA_ALLOWED
import haxe.crypto.Base64;
import haxe.io.Bytes;
import lime.system.Clipboard;

/**
 * Extra Lua helpers: string, math, time, encoding, clipboard and file utilities.
 * Registered from FunkinLua right after ExtraFunctions.
 */
class ExtendedFunctions
{
	public static function implement(funk:FunkinLua)
	{
		var lua:State = funk.lua;

		// ---------------------------------------------------------------- Strings
		Lua_helper.add_callback(lua, "stringReplace", function(str:String, find:String, replace:String, ?all:Bool = true)
		{
			if (find == null || find.length == 0)
				return str;
			if (all)
				return StringTools.replace(str, find, replace);

			var index:Int = str.indexOf(find);
			if (index < 0)
				return str;
			return str.substr(0, index) + replace + str.substr(index + find.length);
		});
		Lua_helper.add_callback(lua, "stringContains", function(str:String, sub:String):Bool
		{
			return str.indexOf(sub) >= 0;
		});
		Lua_helper.add_callback(lua, "stringPad", function(str:String, length:Int, ?char:String = ' ', ?left:Bool = true)
		{
			if (char == null || char.length == 0)
				char = ' ';
			char = char.charAt(0);

			while (str.length < length)
				str = left ? char + str : str + char;
			return str;
		});
		Lua_helper.add_callback(lua, "stringToUpper", function(str:String) return str.toUpperCase());
		Lua_helper.add_callback(lua, "stringToLower", function(str:String) return str.toLowerCase());
		Lua_helper.add_callback(lua, "stringLength", function(str:String) return str.length);

		// ------------------------------------------------------------------- Math
		Lua_helper.add_callback(lua, "mathClamp", function(value:Float, min:Float, max:Float) return FlxMath.bound(value, min, max));
		Lua_helper.add_callback(lua, "mathLerp", function(a:Float, b:Float, ratio:Float) return FlxMath.lerp(a, b, ratio));
		Lua_helper.add_callback(lua, "mathRound", function(value:Float, ?decimals:Int = 0)
		{
			var mult:Float = Math.pow(10, decimals);
			return Math.round(value * mult) / mult;
		});
		Lua_helper.add_callback(lua, "mathFloor", function(value:Float) return Math.floor(value));
		Lua_helper.add_callback(lua, "mathCeil", function(value:Float) return Math.ceil(value));
		Lua_helper.add_callback(lua, "getDistance", function(x1:Float, y1:Float, x2:Float, y2:Float)
		{
			var dx:Float = x2 - x1;
			var dy:Float = y2 - y1;
			return Math.sqrt(dx * dx + dy * dy);
		});
		Lua_helper.add_callback(lua, "getAngleBetween", function(x1:Float, y1:Float, x2:Float, y2:Float)
		{
			// degrees, 0 = right, 90 = down (screen coordinates)
			return Math.atan2(y2 - y1, x2 - x1) * 180 / Math.PI;
		});

		// ------------------------------------------------------------------- Time
		Lua_helper.add_callback(lua, "getUnixTime", function() return Date.now().getTime() / 1000);
		Lua_helper.add_callback(lua, "getTimeStamp", function(?format:String = '%Y-%m-%d %H:%M:%S')
		{
			return DateTools.format(Date.now(), format);
		});

		// --------------------------------------------------------------- Encoding
		Lua_helper.add_callback(lua, "base64Encode", function(str:String) return Base64.encode(Bytes.ofString(str)));
		Lua_helper.add_callback(lua, "base64Decode", function(str:String)
		{
			try
			{
				return Base64.decode(str).toString();
			}
			catch (e:Dynamic)
			{
				FunkinLua.luaTrace("base64Decode: Invalid base64 string: " + e, false, false, FlxColor.RED);
			}
			return null;
		});

		// -------------------------------------------------------------- Clipboard
		Lua_helper.add_callback(lua, "getClipboardText", function() return Clipboard.text);
		Lua_helper.add_callback(lua, "setClipboardText", function(text:String)
		{
			Clipboard.text = text;
			return true;
		});

		// ---------------------------------------------------------------- Window
		Lua_helper.add_callback(lua, "getWindowTitle", function() return lime.app.Application.current.window.title);
		Lua_helper.add_callback(lua, "setWindowTitle", function(title:String)
		{
			lime.app.Application.current.window.title = title;
		});

		// ------------------------------------------------------------------ Files
		#if sys
		Lua_helper.add_callback(lua, "makeDirectory", function(path:String, ?absolute:Bool = false)
		{
			try
			{
				var target:String = absolute ? path : Paths.mods(path);
				if (!FileSystem.exists(target))
					FileSystem.createDirectory(target);
				return true;
			}
			catch (e:Dynamic)
			{
				FunkinLua.luaTrace("makeDirectory: Error trying to create " + path + ": " + e, false, false, FlxColor.RED);
			}
			return false;
		});
		Lua_helper.add_callback(lua, "getFileSize", function(path:String, ?absolute:Bool = false)
		{
			try
			{
				var target:String = absolute ? path : Paths.getPath(path, TEXT);
				if (FileSystem.exists(target) && !FileSystem.isDirectory(target))
					return FileSystem.stat(target).size;
			}
			catch (e:Dynamic)
			{
				FunkinLua.luaTrace("getFileSize: Error reading " + path + ": " + e, false, false, FlxColor.RED);
			}
			return -1;
		});
		#end
	}
}
#end
