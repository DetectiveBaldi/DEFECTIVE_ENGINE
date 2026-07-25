package game.notes.events;

import core.Options;

class NoteHitEvent
{
    public var note:Note;

    public var playHitSound:Bool;

    public var playSplash:Bool;

    public function new():Void
    {
        playSplash = true;

        playHitSound = true;
    }

    public function reset(note:Note):Void
    {
        this.note = note;

        var botplay:Bool = note.strumline.botplay;

        playHitSound = Options.hitSoundVolume != 0.0 && note.playHitSound && !botplay;

        playSplash = Options.noteSplashOpacity != 0.0 && note.playSplash && !botplay;
    }
}