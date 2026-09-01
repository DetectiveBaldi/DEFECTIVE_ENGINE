package plugins;

import lime.ui.KeyCode;
import lime.ui.KeyModifier;

import flixel.FlxBasic;
import flixel.FlxG;

import core.Options;

class FullscreenPlugin extends FlxBasic
{
    public function new():Void
    {
        super();

        visible = false;
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (Options.keysJustPressed("window toggle fullscreen"))
            FlxG.fullscreen = !FlxG.fullscreen;
    }
}