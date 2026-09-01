package game.notes.types;

import data.Chart.NoteData;
import interfaces.IBeatDispatcher;

class CautionNote extends Note
{
    override function revive():Void
    {
        super.revive();

        missHealth = 50.0;
    }
}