package;

import haxe.ui.Toolkit;
import haxe.ui.focus.FocusManager;
import haxe.ui.themes.Theme;

import lime.app.Event;
import lime.ui.KeyCode;
import lime.ui.KeyModifier;

import openfl.events.KeyboardEvent;

import flixel.FlxG;
import flixel.FlxState;
import flixel.util.typeLimit.NextState;

import core.AssetCache;
import core.Options;
import core.Paths;
import core.SaveManager;
import data.LevelData;
import data.Playlist;
import data.WeekData;
import game.HighScore;
import game.PlayState;
import plugins.FullscreenPlugin;
import tools.CompilerTools;

using StringTools;

using tools.ArrayTools;

class InitState extends FlxState
{
    public static var fullscreenPlugin:FullscreenPlugin;

    public static function setAutoPause(autoPause:Bool):Void
    {
        FlxG.autoPause = autoPause;

        FlxG.console.autoPause = FlxG.autoPause;
    }

    public static function setFrameRate(frameRate:Int):Void
    {
        if (frameRate > FlxG.updateFramerate)
        {
            FlxG.updateFramerate = frameRate;

            FlxG.drawFramerate = frameRate;
        }
        else
        {
            FlxG.drawFramerate = frameRate;

            FlxG.updateFramerate = frameRate;
        }
    }

    override function create():Void
    {
        super.create();

        Toolkit.init();

        Toolkit.theme = "retro-block";

        FocusManager.instance.autoFocus = false;

        FlxG.fixedTimestep = false;

        FlxG.stage.window.onKeyDown.add(onKeyDown, false, 100);

        FlxG.stage.window.onKeyUp.add(onKeyUp, false, 100);

        SaveManager.init();

        SaveManager.mergeData();

        setAutoPause(Options.autoPause);

        setFrameRate(Options.frameRate);

        FlxG.mouse.visible = false;

        FlxG.console.registerClass(InitState);
        
        FlxG.console.registerClass(Options);

        FlxG.console.registerClass(SaveManager);

        FlxG.console.registerClass(HighScore);

        FlxG.plugins.drawOnTop = true;

        FlxG.sound.volumeUpKeys = Options.keybinds["volume up"].copy();

        FlxG.sound.volumeDownKeys = Options.keybinds["volume down"].copy();

        FlxG.sound.muteKeys = Options.keybinds["volume mute"].copy();

        AssetCache.init();

        Playlist.init();

        fullscreenPlugin = new FullscreenPlugin();

        FlxG.plugins.addPlugin(fullscreenPlugin);

        var definedWeek:String = CompilerTools.getDefine("WEEK");

        var definedLevel:String = CompilerTools.getDefine("LEVEL");

        if (definedWeek == "" && definedLevel == "")
            throw "No week or level was configured to launch. Use `-D WEEK=\"Week Name\" or `-D LEVEL=\"Level Name\" when compiling to continue.";

        var definedDifficulty:String = CompilerTools.getDefine("DIFFICULTY");

        if (definedDifficulty == "")
            definedDifficulty = "Normal";
        
        if (definedWeek != "")
        {
            var week:WeekData = WeekData.list.first((week:WeekData) -> week.name == definedWeek);

            PlayState.loadWeek(week, definedDifficulty);

            return;
        }

        var level:LevelData = LevelData.list.first((level:LevelData) -> level.name == definedLevel);

        PlayState.loadLevel(level, definedDifficulty);
    }

    public function onKeyDown(keyCode:KeyCode, keyModifier:KeyModifier):Void
    {
        var handle:Event<KeyCode->KeyModifier->Void> = FlxG.stage.window.onKeyDown;

        var altKey:Bool = keyModifier.altKey;

        var ctrlKey:Bool = keyModifier.ctrlKey;

        var metaKey:Bool = keyModifier.metaKey;

        var shiftKey:Bool = keyModifier.shiftKey;

        if (#if (linux || windows) keyCode == RETURN && altKey #else keyCode == F && ctrlKey && metaKey && !altKey && !shiftKey #end)
            handle.cancel();
    }

    public function onKeyUp(keyCode:KeyCode, keyModifier:KeyModifier):Void
    {

    }
}