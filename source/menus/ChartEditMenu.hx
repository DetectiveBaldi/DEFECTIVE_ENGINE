package menus;

import flixel.FlxG;
import flixel.FlxState;
import flixel.util.typeLimit.NextState;

import core.Options;

class ChartEditMenu extends FlxState
{
    public var nextState:NextState;

    public function new(nextState:NextState):Void
    {
        super();
        
        this.nextState = nextState;
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (Options.keysJustPressed("ui back"))
            FlxG.switchState(nextState);
    }
}