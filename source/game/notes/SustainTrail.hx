package game.notes;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxFrame;
import flixel.math.FlxRect;
import flixel.util.FlxDestroyUtil;

using tools.AlignTools;

class SustainTrail extends FlxSprite
{
    public var note:Note;

    public var sustain(get, never):Sustain;

    @:noCompletion
    function get_sustain():Sustain
    {
        return note.sustain;
    }

    public var downscroll(get, never):Bool;

    @:noCompletion
    function get_downscroll():Bool
    {
        return note.downscroll;
    }

    public function new(x:Float = 0.0, y:Float = 0.0):Void
    {
        super(x, y);

        antialiasing = true;
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        var animToPlay:String = '${note.animation.name}HoldTail';

        if (animation.name != animToPlay)
            animation.play(animToPlay);

        scale.x = note.scale.x;

        scale.y = note.scale.y;

        updateHitbox();

        x = this.getCenterX(sustain);

        y = note.strum.y + note.strum.height;

        if (downscroll)
            y = note.strum.y - height;

        y += (note.renderTime + note.renderLength - note.conductor.time) * (downscroll ? -1.0 : 1.0) * note.strumline.scrollSpeed * 0.45;

        alpha = sustain.alpha;
    }

    override function destroy():Void
    {
        super.destroy();

        clipRect = FlxDestroyUtil.put(clipRect);
    }

    @:noCompletion
    override function set_clipRect(v:FlxRect):FlxRect
    {
        clipRect = v;

        return v;
    }

    public function addAnimations():Void
    {
        var frames:Array<FlxFrame> = new Array<FlxFrame>();

        @:privateAccess
        animation.findByPrefix(frames, "leftHoldTail");

        var shortPrefix:Bool = frames.length == 0.0;

        for (i in 0 ... Note.DIRECTIONS.length)
        {
            var direction:String = Note.DIRECTIONS[i].toLowerCase();
            
            animation.addByPrefix('${direction}HoldTail', shortPrefix ? "holdTail0" : '${direction}HoldTail0', 24.0);
        }
    }
}