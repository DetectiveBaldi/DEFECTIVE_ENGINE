package core;

import openfl.display.BitmapData;
import openfl.media.Sound;
import openfl.utils.Assets;

import flixel.FlxG;
import flixel.FlxState;
import flixel.graphics.FlxGraphic;
import flixel.sound.FlxSound;

import core.Options;

using StringTools;

using tools.ArrayTools;

class AssetCache
{
    static var _lastStateCls:Class<FlxState>;

    public static var graphics(default, null):Map<String, FlxGraphic> = new Map<String, FlxGraphic>();

    public static var sounds(default, null):Map<String, Sound> = new Map<String, Sound>();

    public static var music(default, null):Map<String, Sound> = new Map<String, Sound>();

    public static var forceInvalidateCache:Bool;

    public static function init():Void
    {
        FlxG.signals.preStateSwitch.add(resetLastState);

        FlxG.signals.preStateCreate.add(clearIfNewTargetState);
    }

    static function resetLastState():Void
    {
        _lastStateCls = Type.getClass(FlxG.state);
    }

    static function clearIfNewTargetState(target:FlxState):Void
    {
        var typeOfTarget:Class<FlxState> = Type.getClass(target);

        if (_lastStateCls != typeOfTarget || forceInvalidateCache)
            clearCaches();
    }

    public static overload inline extern function getGraphic(path:String, gpuCaching:Bool = true):FlxGraphic
    {
        if (!Paths.exists(path))
            path = Paths.image(Paths.png(path));

        if (graphics.exists(path))
            return graphics[path];

        var graphic:FlxGraphic = FlxGraphic.fromBitmapData(Assets.getBitmapData(path, false));

        if (Options.gpuCaching && gpuCaching)
            graphic.bitmap.disposeImage();

        graphic.persist = true;

        graphics[path] = graphic;
        
        return graphic;
    }

    public static function removeGraphic(path:String):Void
    {
        if (!Paths.exists(path))
            path = Paths.image(Paths.png(path));

        if (!graphics.exists(path))
            return;

        var graphic:FlxGraphic = graphics[path];

        if (graphic.useCount > 0.0)
            return;

        FlxG.bitmap.remove(graphic);

        graphics.remove(path);
    }

    public static function getSound(path:String):Sound
    {
        if (!Paths.exists(path))
            path = Paths.sound(Paths.ogg(path));

        if (sounds.exists(path))
            return sounds[path];

        sounds[path] = Assets.getSound(path, false);

        return sounds[path];
    }

    public static function getMusic(path:String):Sound
    {
        if (!Paths.exists(path))
            path = Paths.music(Paths.ogg(path));

        if (music.exists(path))
            return music[path];

        if (Options.soundStreaming)
            music[path] = Assets.getMusic(path, false);
        else
            music[path] = Assets.getSound(path, false);

        return music[path];
    }

    public static function getSoundPath(sound:Sound):String
    {
        for (k => v in sounds)
            if (sound == v)
                return k;

        return null;
    }

    public static function getMusicPath(sound:Sound):String
    {
        for (k => v in music)
            if (sound == v)
                return k;

        return null;
    }

    public static function removeSound(path:String, usePathPrepend:Bool = true):Void
    {
        if (usePathPrepend)
            path = Paths.sound(Paths.ogg(path));

        if (!sounds.exists(path))
            return;

        var sound:Sound = sounds[path];

        @:privateAccess
        {
            if (FlxG.sound.list.members.first((snd:FlxSound) -> snd._sound == sound) != null)
                return;
        }

        sound.close();

        sounds.remove(path);
    }

    public static function removeMusic(path:String, usePathPrepend:Bool = true):Void
    {
        if (usePathPrepend)
            path = Paths.music(Paths.ogg(path));
        
        if (!music.exists(path))
            return;

        var sound:Sound = music[path];

        @:privateAccess
        {
            if (FlxG.sound.music._sound == sound)
                return;
            
            if (FlxG.sound.list.members.first((snd:FlxSound) -> snd._sound == sound) != null)
                return;
        }

        sound.close();

        music.remove(path);
    }

    public static function clearCaches():Void
    {
        for (k => v in graphics)
            removeGraphic(k);

        for (k => v in sounds)
            removeSound(k);

        for (k => v in music)
            removeMusic(k);
    }
}