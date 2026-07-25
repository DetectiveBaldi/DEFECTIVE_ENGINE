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

        FlxG.stage.window.onKeyDown.add(onKeyDown);
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (Options.keysJustPressed("window toggle fullscreen"))
            FlxG.fullscreen = !FlxG.fullscreen;
    }

    override function destroy():Void
    {
        super.destroy();

        FlxG.stage.window.onKeyDown.remove(onKeyDown);
    }

    function onKeyDown(keyCode:KeyCode, keyModifier:KeyModifier):Void
    {
        #if (linux || windows)
        if (keyCode == RETURN && keyModifier.altKey)
            FlxG.stage.window.onKeyDown.cancel();
        #end

        #if mac
        if (keyCode == F && keyModifier.ctrlKey && keyModifier.metaKey && !keyModifier.altKey && !keyModifier.shiftKey)
            FlxG.stage.window.onKeyDown.cancel();
        #end
    }
}