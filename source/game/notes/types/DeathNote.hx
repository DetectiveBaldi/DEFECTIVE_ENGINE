package game.notes.types;

import data.Chart.NoteData;
import interfaces.IBeatDispatcher;

class DeathNote extends Note
{
    override function revive():Void
    {
        super.revive();

        hitHealth = -100.0;

        skipHit = true;
    }
}