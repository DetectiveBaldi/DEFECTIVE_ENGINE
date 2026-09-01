package game.notes.types;

import data.Chart.NoteData;
import interfaces.IBeatDispatcher;

class HurtNote extends Note
{
    override function revive():Void
    {
        super.revive();

        hitHealth = -50.0;

        skipHit = true;
    }
}